# u-acres Custom HA Apps

Single source of truth for Home Assistant OS custom add-ons on the u-acres estate. Forgejo is authoritative; GitHub is a sanitized public mirror under `Nick-Underwood/ha-custom-apps`. Publication requires a secret scan of the export tree; estate-specific credentials stay in OpenBao and never in this repository.

## Add-ons

| Add-on | Slug | Version | Upstream |
|---|---|---|---|
| Dockhand | `dockhand` | 1.0.43 | `fnsys/dockhand:v1.0.43` |
| HomeBox | `homebox` | 0.27.1-1 | `ghcr.io/sysadminsmedia/homebox:0.27.1` |
| OpenBao | `openbao` | 1.0.0-2 | `openbao/openbao:2.6.6` |
| Authentik | `authentik` | 2026.8.7-3 | `ghcr.io/goauthentik/server:2026.8.7` — full stack (server, worker, PostgreSQL, Redis) |
| Forgejo | `forgejo` | 1.0.10 | `codeberg.org/forgejo/forgejo` — with internal PostgreSQL |

## License

License pending owner confirmation. Do not publish until a license is selected.

## Install in Home Assistant

Settings → Add-ons → Add-on Store → ⋮ → Repositories → add:

```
https://git.u-acres.com/nicholas/ha-custom-apps
```

Then install the add-ons you need. Dockhand requires Protection Mode off for Docker socket access.

## Design notes

- These are **control-plane services** and live on the HAOS host (.50), not on `.51`/`.52`. The Docker hosts depend on them; placing them on those hosts would create a circular recovery gate.
- OpenBao is the central secret manager. Its data lives in the add-on's `/data` and is covered by Supervisor `cold` backups. Initialisation and unseal are owner-controlled; no keys or tokens are stored in this repo.
- Dockhand resolves Vault secrets at deploy time from KV v2 (bulk pull, token auth). See `openbao/DOCS.md` for the policy/token workflow.

## Mirroring to GitHub

This is a plain git repository with no Forgejo-specific content except CI in `.forgejo/`. Publish a sanitized single-branch snapshot, never `git push --mirror`:

```sh
git clone https://git.u-acres.com/nicholas/ha-custom-apps.git
cd ha-custom-apps
# export an allowlist: README.md, repository.yaml, add-on directories
# scan the export with a maintained secret scanner before publishing
git -C <export> init -b main
git -C <export> add README.md repository.yaml authentik dockhand forgejo homebox openbao
git -C <export> commit -m "Sanitized HA add-on export"
git -C <export> remote add github https://github.com/Nick-Underwood/ha-custom-apps.git
git -C <export> push github main
```

Do not put credentials in the remote URL or in CI logs. Use a token through the credential helper or a masked secret.
