#!/bin/sh
set -eu

OPTIONS_FILE="/data/options.json"

read_option() {
    key="$1"
    fallback="$2"

    if [ -f "$OPTIONS_FILE" ]; then
        value="$(jq -er --arg key "$key" '.[$key]' "$OPTIONS_FILE" 2>/dev/null || true)"
        if [ -n "$value" ] && [ "$value" != "null" ]; then
            printf '%s' "$value"
            return
        fi
    fi

    printf '%s' "$fallback"
}

# ---------------------------------------------------------------------------
# Core — always set
# ---------------------------------------------------------------------------
export DATA_DIR="$(read_option data_dir /data)"
export PORT=3000

# ---------------------------------------------------------------------------
# Encryption key — CRITICAL
# If you set this, Dockhand uses it and does NOT generate/save a key file.
# This survives data-dir loss (e.g. container recreate, HAOS update) because
# the key lives in the add-on config, not in /data.
#
# Generate:  openssl rand -base64 32
# ---------------------------------------------------------------------------
encryption_key="$(read_option encryption_key "")"
if [ -n "$encryption_key" ]; then
    export ENCRYPTION_KEY="$encryption_key"
fi

# ---------------------------------------------------------------------------
# Timezone
# ---------------------------------------------------------------------------
tz="$(read_option tz "")"
if [ -n "$tz" ]; then
    export TZ="$tz"
fi

# ---------------------------------------------------------------------------
# Database — PostgreSQL (optional).  Empty = SQLite (default).
# Format: postgres://user:password@host:5432/dbname
# ---------------------------------------------------------------------------
database_url="$(read_option database_url "")"
if [ -n "$database_url" ]; then
    export DATABASE_URL="$database_url"
fi

# ---------------------------------------------------------------------------
# Docker host — connect to a remote Docker daemon.
# Examples: tcp://192.168.1.100:2376  unix:///var/run/docker.sock
# When using TLS, configure certs in Dockhand's web UI (Settings → Environments).
# ---------------------------------------------------------------------------
docker_host="$(read_option docker_host "")"
if [ -n "$docker_host" ]; then
    export DOCKER_HOST="$docker_host"
fi

# ---------------------------------------------------------------------------
# Compose timeout (seconds) — increase for large stacks
# ---------------------------------------------------------------------------
compose_timeout="$(read_option compose_timeout 600)"
export COMPOSE_TIMEOUT="$compose_timeout"

# ---------------------------------------------------------------------------
# Skip disk-usage collection — set true on slow Docker hosts
# ---------------------------------------------------------------------------
if [ "$(read_option skip_df_collection false)" = "true" ]; then
    export SKIP_DF_COLLECTION="true"
fi

# ---------------------------------------------------------------------------
# Cookie security — when explicitly true, force Secure flag.
# When left at default (false / empty), do NOT set the env var — let
# upstream auto-detect from x-forwarded-proto (the HAOS ingress sets this).
# ---------------------------------------------------------------------------
cookie_secure="$(read_option cookie_secure false)"
if [ "$cookie_secure" = "true" ]; then
    export COOKIE_SECURE="true"
fi

# ---------------------------------------------------------------------------
# Authentication
#   auth_enabled: true  → local username/password login available
#   auth_enabled: false → disable local login, require OIDC/SSO only
#   Maps to upstream DISABLE_LOCAL_LOGIN (not AUTH_ENABLED).
# ---------------------------------------------------------------------------
if [ "$(read_option auth_enabled false)" = "true" ]; then
    # Local auth enabled — do NOT set DISABLE_LOCAL_LOGIN
    :
else
    export DISABLE_LOCAL_LOGIN="true"
fi

# ---------------------------------------------------------------------------
# HA add-ons run as root (needed for Docker socket access).
# PUID/PGID left at 0 so the socket stays accessible.
# ---------------------------------------------------------------------------
export PUID=0
export PGID=0

# ---------------------------------------------------------------------------
# Execute the original Dockhand entrypoint.
# ---------------------------------------------------------------------------

# ---------------------------------------------------------------------------
# Vaultwarden (Bitwarden Secrets Manager) connector — bw shim
#   bws_path: absolute path to the bws shim (dockhand/bw-shim/bws)
#   If set, Dockhand's BSM provider uses DOCKHAND_BWS_PATH to find it.
#   The companion env vars are forwarded so the shim can reach Vaultwarden.
# ---------------------------------------------------------------------------
bws_path="$(read_option bws_path "")"
if [ -n "$bws_path" ]; then
    export DOCKHAND_BWS_PATH="$bws_path"
    vw_url="$(read_option vaultwarden_url "")"
    [ -n "$vw_url" ]      && export VAULTWARDEN_URL="$vw_url"
    bw_cid="$(read_option bw_clientid "")"
    [ -n "$bw_cid" ]      && export BW_CLIENTID="$bw_cid"
    bw_csec="$(read_option bw_clientsecret "")"
    [ -n "$bw_csec" ]     && export BW_CLIENTSECRET="$bw_csec"
    bw_map="$(read_option bw_map_file "")"
    [ -n "$bw_map" ]      && export BW_MAP_FILE="$bw_map"
    bw_sess="$(read_option bw_session_file "")"
    [ -n "$bw_sess" ]     && export BW_SESSION_FILE="$bw_sess"
fi

exec /sbin/tini -- /usr/local/bin/docker-entrypoint.sh
