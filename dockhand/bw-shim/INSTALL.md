# Dockhand Vaultwarden (Bitwarden Secrets Manager) Connector — INSTALL

This add-on bundles `bws`, a drop-in shim that makes Dockhand's **Bitwarden
Secrets Manager** provider pull secret values from your self-hosted
**Vaultwarden** instead of Bitwarden's cloud BSM. No `.env` files anywhere —
Dockhand resolves `${MEILI_MASTER_KEY}` / `${NEXTAUTH_SECRET}` directly from
Vaultwarden at deploy time.

The shim is reverse-engineered from Dockhand's own provider
(`src/lib/server/secretproviders/bitwarden.ts`) and satisfies its exact `bws`
CLI contract. It has been verified against a mock Vaultwarden returning the
real secret values (see `VERIFICATION.md`).

---

## How Dockhand calls it

The provider spawns `bws` (or `$DOCKHAND_BWS_PATH`) with no shell and a temp
`HOME`/`XDG_CONFIG_HOME` dir. It issues, in order:

1. `bws --version` → must print `bws 2.1.0` (provider requires ≥2.1.0, <3.0.0)
2. `bws config server-base <url>` → output discarded
3. `bws project list --output json --color no` → `[{id, name}, ...]`
4. `bws secret list <PROJECT_UUID> --output json --color no` → `[{key, value}, ...]`

The shim maps a **PROJECT_UUID** (Dockhand's selector) to one or more
Vaultwarden item names via `bw-map.json`, then decrypts those items from
Vaultwarden using a `BW_SESSION`.

---

## Placement (HAOS)

The add-on mounts its persistent storage at `/data` (HAOS
`/addons/dockhand/data`). Put the shim there:

```text
/addons/dockhand/data/bws            (this file, chmod +x)
/addons/dockhand/data/bw-map.json    (PROJECT_UUID -> items)
/addons/dockhand/data/bw_session.txt (optional, 0600, set when home)
```

Copy via Samba (`\\haos\addons\dockhand\`) or the add-on File Editor.

Make executable:

```sh
chmod +x /addons/dockhand/data/bws
```

---

## Add-on Configuration

Add these to the Dockhand add-on **Configuration** (Options):

```yaml
bws_path: /data/bws
vaultwarden_url: "https://vault.example.com"
bw_clientid: "user.xxxx"          # from Bitwarden Web UI -> Account Settings -> API Key
bw_clientsecret: "xxxxxxxxxxxx"
bw_map_file: /data/bw-map.json
bw_session_file: /data/bw_session.txt
```

> `bws_path` must point at the shim. The provider reads `DOCKHAND_BWS_PATH`
> from the environment; `run.sh` translates the `bws_path` option into that
> env var (see the patch in `dockhand/run.sh`).

---

## The unlock problem (read this)

Vaultwarden (like Bitwarden) requires **one unlock** with the master password
to decrypt ciphers. An API key (`BW_CLIENTID`/`BW_CLIENTSECRET`) authenticates
but cannot decrypt on its own — `bw` still needs a `BW_SESSION`.

**SHTF-safe pattern:** when you're home, unlock Vaultwarden once and drop the
session into `/data/bw_session.txt` (mode `0600`):

```sh
# on a machine with the bw CLI + network to vault.example.com
export BW_SERVER="https://vault.example.com"
BW_SESSION="$(bw unlock --raw)"      # prompts for master password
# copy BW_SESSION into the add-on's /data/bw_session.txt (0600)
```

The shim reads `BW_SESSION_FILE` first, then the `BW_SESSION` env, then tries
an API-key login (which still needs a session to decrypt — so set the file).

Alternatively, store the master password as a Vaultwarden item and have an HA
automation unlock + rewrite `bw_session.txt` on a schedule. Documented but NOT
implemented here — wire it once the shim is live on HAOS.

---

## Mapping your secrets

Edit `bw-map.json`. Each top-level key is a **Project UUID** (any UUID you
invent — Dockhand's selector). `items[].item` is the Vaultwarden item name
(the shim does a case-insensitive substring match, same as
`populate-secrets-v3.sh`).

```json
{
  "00000000-0000-4000-8000-000000000001": {
    "name": "karakeep-prod",
    "items": [
      { "key": "MEILI_MASTER_KEY", "item": "karakeep meili master key" },
      { "key": "NEXTAUTH_SECRET",  "item": "karakeep nextauth secret" }
    ]
  }
}
```

In Dockhand UI → Settings → Secrets → Add provider: **Bitwarden Secrets
Manager**, token = any string (shim ignores it), Server URL =
`https://vault.example.com`, Test connection. Then bind your stack (e.g.
karakeep) to that provider; the compose's `${MEILI_MASTER_KEY}` /
`${NEXTAUTH_SECRET}` resolve from Vaultwarden at deploy.

---

## Verifying locally (no HAOS needed)

```sh
python3 fake_vaultwarden.py &          # mock on :8200
export VAULTWARDEN_URL=http://127.0.0.1:8200
export BW_SESSION=fake-session-token
export BW_MAP_FILE=$(pwd)/bw-map.json
python3 bws --version
python3 bws project list --output json --color no
python3 bws secret list 00000000-0000-4000-8000-000000000001 --output json --color no
```
