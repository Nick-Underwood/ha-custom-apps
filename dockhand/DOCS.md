# Dockhand for Home Assistant — Documentation

## First-time Setup

1. After installing, go to **Settings → Add-ons → Dockhand**
2. Disable **Protection Mode** if enabled
3. Click **Start**
4. Enable **Show in sidebar** in the add-on settings
5. Open Dockhand from the sidebar

## Configuration Options

All options are set in the add-on's configuration panel (Settings → Add-ons → Dockhand → Configuration).

| Option | Type | Default | Description |
|--------|------|---------|-------------|
| `data_dir` | string | `/data` | Where Dockhand stores its database, stacks, and git repos. Must be a persistent volume. |
| `auto_prune` | bool | `false` | Enable automatic image pruning on a schedule. |
| `auto_prune_keep_days` | int (1–90) | `7` | When auto-prune is on, keep images used within this many days. |
| `auth_enabled` | bool | `true` | Enable local username/password login. Set `false` to require OIDC/SSO only. |
| `encryption_key` | string | *(auto-generated)* | **Critical.** Base64-encoded 32-byte key for encrypting stored secrets (registry creds, tokens, TLS keys). If not set, Dockhand generates one and saves it to `data_dir/.encryption_key`. If that file is lost (e.g. data volume wiped), all encrypted data is unrecoverable. **Set this to a stable value** to survive add-on reinstalls and HAOS updates. Generate one with: `openssl rand -base64 32` |
| `tz` | string | *(UTC)* | Timezone for the container (e.g. `America/Chicago`, `Europe/London`). |
| `compose_timeout` | int (60–3600) | `600` | Timeout in seconds for Docker Compose operations. Increase for large stacks that take time to deploy. |
| `skip_df_collection` | bool | `false` | Skip disk-usage collection. Set `true` on slow Docker hosts where `/system/df` is expensive. |
| `cookie_secure` | bool | `false` | Force the Secure flag on session cookies. When `false` (default), Dockhand auto-detects from the `x-forwarded-proto` header. Set `true` to always force HTTPS-only cookies. |
| `database_url` | string | *(SQLite)* | PostgreSQL connection string (e.g. `postgres://dockhand:password@host:5432/dockhand`). If empty, Dockhand uses SQLite at `data_dir/db/dockhand.db`. PostgreSQL is recommended for multi-user setups. |

### Option Details

#### `encryption_key` — why you should set it

Dockhand encrypts sensitive data (registry passwords, Git credentials, OIDC secrets, TLS keys) at rest using AES-256-GCM. The key is stored in `data_dir/.encryption_key`.

If you don't set `encryption_key` in the add-on config, Dockhand auto-generates a key on first boot and saves it to that file. That's fine **until** the data volume is lost — for example, if the HAOS add-on is reinstalled, the container is recreated without a persistent bind mount, or HAOS itself is reinstalled. In that case the key is gone and all encrypted credentials become unreadable.

**Recommendation:** Generate a key once and store it in the add-on config:

```bash
openssl rand -base64 32
# Example output: K8fM7mR2pLQ3nW9xY4tV6uA0sD1fG5hJ7kC8bN3mO0=
```

Paste the output into the `encryption_key` field. Dockhand will use it on every start and will not regenerate the on-disk key file. **Back up this key** — without it, encrypted data cannot be recovered.

#### `database_url` — PostgreSQL

By default Dockhand uses SQLite, which is fine for single-user setups. For multi-user or high-traffic setups, use PostgreSQL:

1. Deploy a PostgreSQL container or external instance
2. Create a database and user for Dockhand
3. Set `database_url` to `postgres://user:password@host:5432/dockhand`

When using PostgreSQL, the SQLite database at `data_dir/db/dockhand.db` is not used.

#### `auth_enabled` — local login vs OIDC

- `true` (default): local username/password login is available
- `false`: local login is disabled; users must authenticate via OIDC/SSO

**Warning:** If you set `auth_enabled: false` without a working OIDC provider, you will be locked out. Always verify OIDC works before disabling local login.

## Adding Environments

### Local (HAOS Docker)

1. In Dockhand, go to **Settings → Environments**
2. Click **+ Add environment**
3. Name it "HAOS" and save
4. It auto-connects to the local Docker socket

### Remote Hosts (via Hawser)

1. Install Hawser on the remote Docker host:
   ```bash
   docker run -d \
     --name hawser \
     --restart unless-stopped \
     -p 2376:2376 \
     -v /var/run/docker.sock:/var/run/docker.sock \
     -e TOKEN=<your-secret> \
     ghcr.io/finsys/hawser:latest
   ```
2. In Dockhand → **Settings → Environments → + Add**
3. Set connection type to **Hawser**
4. Enter the remote host's IP:2376 and the TOKEN

## Auto-Prune

Enable in the add-on config to automatically clean up unused Docker images:

- `auto_prune: true`
- `auto_prune_keep_days: 7` (keep images used in last 7 days)

## Security Notes

- Dockhand has full Docker socket access — anyone with HA access can manage all containers
- For remote hosts, use Hawser with a strong TOKEN
- Dockhand's built-in auth can be disabled via `auth_enabled: false` (requires working OIDC)
- The `encryption_key` protects stored secrets but not the containers themselves
- Set `cookie_secure: true` if Dockhand is behind a reverse proxy that terminates TLS
