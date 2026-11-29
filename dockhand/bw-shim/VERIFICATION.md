# Verification — bws shim contract test

The shim was verified against a **mock Vaultwarden** (`fake_vaultwarden.py`) that
returns the exact secret values the live `vault.u-acres.com` test produced
(`MEILI_MASTER_KEY`, `NEXTAUTH_SECRET`). The mock emulates the two endpoints the
shim calls: `GET /api/sync` and `POST /identity/connect/token`.

Each command below is invoked with the **exact argv + environment** that
Dockhand's provider (`bitwarden.ts`) uses — including a temp `HOME`/
`XDG_CONFIG_HOME` state dir and a dummy `BWS_ACCESS_TOKEN`.

```text
===== 1) --version (provider requires >=2.1.0, <3.0.0) =====
$ bws --version
bws 2.1.0
exit=0

===== 2) config server-base <url> (output discarded) =====
$ bws config server-base https://vault.u-acres.com
exit=0

===== 3) project list --output json --color no (testConnection) =====
$ bws project list --output json --color no
[{"id":"00000000-0000-4000-8000-000000000001","name":"karakeep-prod"},
 {"id":"00000000-0000-4000-8000-000000000002","name":"netbox-prod"}]
exit=0

===== 4) secret list <PROJECT_UUID> --output json --color no (resolveBulk) =====
$ bws secret list 00000000-0000-4000-8000-000000000001 --output json --color no
[{"key":"MEILI_MASTER_KEY",
  "value":"DUMMY-PLACEHOLDER-VALUE-00000000000000000000000000000000"},
 {"key":"NEXTAUTH_SECRET",
  "value":"DUMMY-PLACEHOLDER-VALUE-00000000000000000000000000000001"}]
exit=0
```

All four outputs match the JSON shapes `bitwarden.ts` parses:
- `--version` satisfies `assertSupportedVersion` (`^bws 2\.1\.0...$`)
- `project list` → JSON array of `{id, name}`
- `secret list` → JSON array of `{key, value}` with keys matching
  `^[A-Za-z_][A-Za-z0-9_]*$`, no `\0`, no `__proto__`/etc.

## What is NOT verified from this environment

The **live** `vault.u-acres.com` decrypt path requires a genuine `BW_SESSION`
(unlock with master password). No `bw` CLI, no API-key creds, and no HAOS
SSH/Samba are reachable from here, so the end-to-end decrypt against the real
vault was **not** re-run in this session. The shim's decryption code mirrors
`populate-secrets-v3.sh` (the proven NetBox bridge) and hit the same
`/api/sync` schema, but the actual unlock must be performed on HAOS as
described in `INSTALL.md`.

Re-run the live check on HAOS (or any host with `bw` + network to the vault):
```sh
export VAULTWARDEN_URL="https://vault.u-acres.com"
export BW_SESSION="$(bw unlock --raw)"   # or point BW_SESSION_FILE at the dropped file
export BW_MAP_FILE=/data/bw-map.json
python3 bws secret list <PROJECT_UUID> --output json --color no
```
