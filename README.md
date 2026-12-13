# Home Assistant apps

These are apps I package for Home Assistant OS. Here's what's in this repo today:

| App | Version |
| --- | --- |
| [Authentik](authentik/) | `2026.8.7-3` |
| [Dockhand](dockhand/) | `1.0.43` |
| [Forgejo](forgejo/) | `1.0.10` |
| [HomeBox](homebox/) | `0.27.1-1` |
| [OpenBao](openbao/) | `1.0.0-2` |

These are the versions in this repo, not the latest builds. Homelable isn't available from this repo yet.

## Install

In Home Assistant, go to **Settings → Apps → App store → ⋮ → Repositories** and add:

```text
https://github.com/Nick-Underwood/ha-custom-apps
```

Install the app you need and check its settings before starting it. Dockhand needs Docker socket access; if you enable that, change Protection Mode for Dockhand only.

Back up app data before updating. For OpenBao, keep recovery keys outside Home Assistant. See the [OpenBao notes](openbao/DOCS.md) for setup.
