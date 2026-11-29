#!/bin/bash
set -e

# One-container HA add-on: PostgreSQL plus Forgejo.
OPTIONS=/data/options.json
domain=$(jq -r '.domain // "git.u-acres.com"' "${OPTIONS}")
ssh_port=$(jq -r '.ssh_port // 22' "${OPTIONS}")
ssl=$(jq -r '.ssl // false' "${OPTIONS}")
certfile=$(jq -r '.certfile // "/ssl/fullchain.crt"' "${OPTIONS}")
keyfile=$(jq -r '.keyfile // "/ssl/privkey.pem"' "${OPTIONS}")

FORGEJO_DATA=/share/forgejo
PGDATA=/data/postgresql
PGBIN=$(ls -d /usr/lib/postgresql/*/bin 2>/dev/null | sort -V | tail -n 1)
if [ -z "${PGBIN}" ] && command -v initdb >/dev/null 2>&1; then
    PGBIN=$(dirname "$(command -v initdb)")
fi

mkdir -p "${FORGEJO_DATA}/conf" "${FORGEJO_DATA}/git/repositories" \
         "${FORGEJO_DATA}/gitea" "${FORGEJO_DATA}/gitea/log" "${FORGEJO_DATA}/ssh" \
         "${PGDATA}" /run/postgresql
chown -R git:git "${FORGEJO_DATA}"
chown -R postgres:postgres "${PGDATA}" /run/postgresql

# PostgreSQL password is seeded from OpenBao into /data/postgres_password by the operator.
if [ ! -s "${PGDATA}/PG_VERSION" ]; then
    echo "[INFO] Initializing PostgreSQL cluster"
    su-exec postgres "${PGBIN}/initdb" -D "${PGDATA}" --auth-local=trust --auth-host=trust >/dev/null
fi
if [ -s /data/postgres_password ]; then
    PGPASS=$(cat /data/postgres_password)
else
    PGPASS=$(openssl rand -hex 32 | tr -d '\n')
    printf '%s' "${PGPASS}" > /data/postgres_password
fi
chmod 600 /data/postgres_password

su-exec postgres "${PGBIN}/pg_ctl" -D "${PGDATA}" -w -t 60 \
    -l "${PGDATA}/pg_ctl.log" \
    -o "-c listen_addresses=127.0.0.1 -c unix_socket_directories=/run/postgresql" start || {
        tail -n 50 "${PGDATA}/pg_ctl.log" 2>/dev/null || true
        exit 1
    }

psql_su() { su-exec postgres "${PGBIN}/psql" -h /run/postgresql -v ON_ERROR_STOP=1 -tAc "$1"; }
if [ "$(psql_su "SELECT 1 FROM pg_roles WHERE rolname='git'")" != "1" ]; then
    psql_su "CREATE ROLE git LOGIN PASSWORD '${PGPASS}'" >/dev/null
else
    psql_su "ALTER ROLE git WITH LOGIN PASSWORD '${PGPASS}'" >/dev/null
fi
if [ "$(psql_su "SELECT 1 FROM pg_database WHERE datname='git'")" != "1" ] || [ -s "${FORGEJO_DATA}/restore/forgejo.sql" ]; then
    if [ -s "${FORGEJO_DATA}/restore/forgejo.sql" ]; then
        echo "[INFO] RESTORE: replacing Forgejo database from /share/forgejo/restore/forgejo.sql"
        psql_su "DROP DATABASE IF EXISTS git WITH (FORCE)" >/dev/null
    fi
    psql_su "CREATE DATABASE git OWNER git" >/dev/null
fi
if [ -s "${FORGEJO_DATA}/restore/forgejo.sql" ]; then
    su-exec postgres "${PGBIN}/psql" -h /run/postgresql -d git -q -v ON_ERROR_STOP=1 \
        < "${FORGEJO_DATA}/restore/forgejo.sql" || exit 1
fi

# Preserve SSH host keys across add-on restarts.
if [ ! -f "${FORGEJO_DATA}/ssh/forgejo.ed25519" ]; then
    ssh-keygen -t ed25519 -f "${FORGEJO_DATA}/ssh/forgejo.ed25519" -N "" -q
    ssh-keygen -t rsa -b 4096 -f "${FORGEJO_DATA}/ssh/forgejo.rsa" -N "" -q
    chown git:git "${FORGEJO_DATA}/ssh/"*
fi

export FORGEJO__server__HTTP_PORT=3002
export FORGEJO__server__SSH_PORT="${ssh_port}"
export FORGEJO__server__START_SSH_SERVER=true
export FORGEJO__server__SSH_LISTEN_HOST=0.0.0.0
export FORGEJO__server__SSH_LISTEN_PORT="${ssh_port}"
export FORGEJO__server__SSH_SERVER_HOST_KEYS="${FORGEJO_DATA}/ssh/forgejo.ed25519,${FORGEJO_DATA}/ssh/forgejo.rsa"
export FORGEJO__server__DOMAIN="${domain}"
export FORGEJO__server__ROOT_URL="https://${domain}/"
export FORGEJO__server__PROTOCOL=https
export FORGEJO__server__CERT_FILE="${certfile}"
export FORGEJO__server__KEY_FILE="${keyfile}"
export FORGEJO__repository__ROOT="${FORGEJO_DATA}/git/repositories"
export FORGEJO__server__APP_DATA_PATH="${FORGEJO_DATA}/gitea"
export FORGEJO__log__ROOT_PATH="${FORGEJO_DATA}/gitea/log"
export FORGEJO__database__DB_TYPE=postgres
export FORGEJO__database__HOST=127.0.0.1:5432
export FORGEJO__database__NAME=git
export FORGEJO__database__USER=git
export FORGEJO__database__PASSWD="${PGPASS}"

sed -i "s#/data/#/share/forgejo/#g" "${FORGEJO_DATA}/conf/app.ini" 2>/dev/null || true
sed -i "s#HOST = git-db#HOST = 127.0.0.1#g" "${FORGEJO_DATA}/conf/app.ini" 2>/dev/null || true
sed -i "s#HTTP_PORT = 3000#HTTP_PORT = 3002#g" "${FORGEJO_DATA}/conf/app.ini" 2>/dev/null || true
echo "[INFO] Starting Forgejo..."
exec su-exec git /usr/local/bin/forgejo web \
    --config "${FORGEJO_DATA}/conf/app.ini" \
    --work-path "${FORGEJO_DATA}"
