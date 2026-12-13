# Home Assistant apps

These are the apps I run on Home Assistant OS: Authentik, Dockhand, Forgejo, HomeBox, and OpenBao.

## Install

In Home Assistant, open **Settings → Apps → App store → ⋮ → Repositories** and add:

```text
https://github.com/Nick-Underwood/ha-custom-apps
```

Install only what you need. Check the app's settings before starting it. Dockhand needs access to the Docker socket; turn off Protection Mode for that app only if you need that access.

## Notes

- Keep a backup of app data before updating.
- OpenBao stores its data in `/data`. Keep recovery keys somewhere safe outside Home Assistant.
- See the [OpenBao docs](openbao/DOCS.md) for setup.
