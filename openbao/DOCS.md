# OpenBao add-on

Central secret manager for the u-acres estate. OpenBao is an MPL-2.0, self-hostable fork of Vault under the Linux Foundation's OpenSSF. Upstream image is pinned to `openbao/openbao:2.6.6`.

This add-on runs on the HAOS control-plane host (.50) on purpose: the Docker hosts and their stacks depend on it, so it must not live inside their failure domain.

## Access

HA ingress is disabled: OpenBao redirects `/` to the absolute path `/ui/`, which escapes HA's `/app/<slug>` proxy and reloads the HA UI. Use the dedicated hostname instead:

```
https://openbao.example.com/ui/
```

That hostname is an OPNsense Unbound override to 192.168.19.50 with a Traefik host rule to port 8200, the same pattern as Dockhand and HomeBox.

## Authentik OIDC

Auth mount: `oidc`. Role: `authentik`. Policy: `authentik-users` (secret management only, no root/sys config). Discovery URL: `https://authentik.example.com/application/o/openbao/`. Client ID: `openbao`. Client secret is stored only in OpenBao's encrypted config, never in this repo.

Allowed redirect URIs:

- `https://openbao.example.com/ui/vault/auth/oidc/oidc/callback` (UI)
- `https://openbao.example.com/v1/auth/oidc/oidc/callback` (CLI direct)

In the UI choose OIDC, enter role `authentik` and sign in through Authentik. No credentials belong in add-on options.

## Data and backups

- File storage: `/data/openbao/file` (mapped to Supervisor `data`).
- Config regenerated at start into `/data/openbao.hcl` from add-on options. No tokens or keys are stored in the repository or options.
- `backup: cold` — Supervisor stops the add-on before backing it up so the storage snapshot is consistent.

## First-time setup (owner-controlled, private terminal only)

1. Start the add-on. It will be sealed and uninitialised.
2. Open a shell in the add-on container and run `bao operator init`. Capture the unseal keys and root token into the owner's existing secure store. Never paste them into chat, a task card, a Compose file, or this repository.
3. Unseal with `bao operator unseal` using the owner-held keys. Repeat until unsealed.
4. Enable a KV v2 mount at `secret/` (default secret engine) if not already present.
5. Create a policy scoped to the stacks' secret paths, then a token for Dockhand with that policy. Enter the token only into Dockhand's secret-provider configuration through its UI, never here.

## Dockhand integration

Dockhand's `vault` provider is KV v2, bulk-only, token auth (`X-Vault-Token`):

- Test connection reads `GET /v1/secret/config`.
- Deploy reads `GET /v1/secret/data/<path>` and expects `data.data`.
- No inline `vault://` references; one flat KV v2 path per stack selector.

Verify with `test_secret_provider_config` before saving, then recreate (not just restart) one pilot container to prove interpolation.

## Rotation

Rotate the Dockhand token through OpenBao and update the provider config in Dockhand. Keep unseal keys and root token outside Dockhand entirely.
