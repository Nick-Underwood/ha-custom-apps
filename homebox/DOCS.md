# HomeBox

HomeBox is a home inventory app. This package keeps the Home Assistant side
small and defers the real application logic to upstream HomeBox.

## What this app does

- runs the upstream HomeBox container inside Home Assistant
- keeps data in the app's `/data` directory
- enables Home Assistant ingress by default
- exposes a small set of runtime options that map to HomeBox environment
  variables
- keeps a stable API-key pepper in `/data/auth_api_key_pepper` unless you supply
  one explicitly in app options

## Install

1. Add this repository to Home Assistant as a custom app repository.
2. Open the app store.
3. Install `HomeBox`.
4. Start the app.
5. Open the app from the sidebar or through ingress.

## Options

- `log_level`: HomeBox log level
- `log_format`: `text` or `json`
- `max_upload_size`: max upload size in MB
- `allow_local_login`: allow local username and password login when OIDC is used
- `allow_registration`: whether users can self-register
- `allow_analytics`: whether upstream anonymous analytics are enabled
- `github_release_check`: whether HomeBox checks upstream releases
- `trust_proxy`: trust reverse-proxy headers
- `auth_api_key_pepper`: optional explicit API-key pepper override
- `hostname`: optional external hostname override for generated URLs
- `web_host`: optional bind address override

## Notes

- The packaged app is pinned to a specific upstream HomeBox release and should be
  bumped intentionally.
- Port `7745/tcp` is available as an optional host port and is disabled by
  default.
- If you put HomeBox behind a reverse proxy, enable `trust_proxy`.
- If you need stable absolute URLs for OIDC or external links, set `hostname`.
- If you leave `auth_api_key_pepper` blank, the wrapper generates one on first
  start and stores it in `/data` so API keys stay valid across restarts.

## Data

HomeBox stores its SQLite database, uploaded files, and generated API-key
pepper in `/data`.

## Updating

Update the app from Home Assistant as you would any other custom app. For major
upstream HomeBox changes, read the upstream release notes first.

## Production notes

- Keep ingress enabled unless you have a specific reason to expose the port.
- Enable `trust_proxy` when HomeBox is behind a reverse proxy that forwards
  `X-Forwarded-*` headers.
- After the first admin account is created, consider disabling
  `allow_registration` if you do not need self-service signups.
