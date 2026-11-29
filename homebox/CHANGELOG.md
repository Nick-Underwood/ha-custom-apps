# Changelog

## 0.27.1-1

- pin upstream HomeBox to `0.27.1` (15 security fixes in 0.27.0 plus Node2Shell patch in 0.27.1)

- note: 0.27.0 blocks notifier traffic to RFC1918 addresses by default


## 0.25.0-2

- set default host port binding to 7745 so HA exposes the port for external reverse proxy use
- HA ingress is kept for navigation panel but the app must be accessed via direct port or subdomain due to Nuxt `baseURL: "/"` incompatibility with ingress path prefixes

## 0.25.0-1

- first production-ready Home Assistant app packaging pass
- pin upstream HomeBox to `0.25.0`
- keep a persistent API-key pepper in `/data` when one is not supplied in app options
- add operational options for local login and upstream release checks
- tighten docs for production use and maintenance
