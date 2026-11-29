# Changelog

## 1.0.37 — 2026-08-20

- Expose all upstream Dockhand environment variables from the add-on config
- New options: `encryption_key` (critical — prevents data loss on restart), `tz`, `compose_timeout`, `skip_df_collection`, `cookie_secure`, `database_url`
- Fix: `auth_enabled` now correctly maps to `DISABLE_LOCAL_LOGIN` env var (was using wrong var name)
- Fix: PUID/PGID set to 0 (root) — required for HAOS Docker socket access
- Bump version from 1.0.37 → 1.0.38
- Fix: mount Docker socket (`docker_api: true`, `devices: [/var/run/docker.sock]`) so HAOS Supervisor exposes the local socket — without this dockhand sees no local environment and can't persist its DB
- Fix: replace custom ENTRYPOINT/CMD with `ENV DATA_DIR=/data` at image level so the Supervisor injects run.sh as the real entrypoint and Dockhand writes config/DB/encryption-key into persistent `/data` instead of ephemeral `/app/data` (the root cause of repeated data wipe)

## 1.0.37 — 2026-08-20
- Add OCI labels to Dockerfile (`org.opencontainers.image.*`)
- Comprehensive documentation in DOCS.md covering every option, the encryption key rationale, and PostgreSQL setup
- run.sh now handles empty-string options correctly (only exports non-empty values)

## 1.0.36 — 2026-07-07

- Initial release
- Tracks upstream Dockhand v1.0.36 (fnsys/dockhand:latest)
- Features: sidebar update indicator, configurable scanner networking, project links, improved time/cron/grid controls
- HA ingress support, auto-prune option, Docker socket access
