# Smart Home Workspace Rules

- **Host:** `ContainerHost01` (Debian `amd64`, **rootful** Podman with systemd Quadlets in `/etc/containers/systemd/`).
- **Host Data Root:** `/srv/containers/` (Home Assistant config is at `/srv/containers/homeassistant/config`).
- **Home Assistant Layout:** Hybrid — keep root `automations.yaml`, `scripts.yaml`, and `scenes.yaml` intact for the HA UI editor (unlabeled keys in `configuration.yaml`); place hand-written YAML in `packages/`, `automations/`, `scripts/`, or `templates/` using labeled includes.
- **Podman Quadlets:** Rootful services use `WantedBy=multi-user.target`. Keep `PodmanArgs=--interactive` in `mcp/podman-mcp/podman-mcp.container` so `manusa/podman-mcp-server` stays running in HTTP mode.
- **Secrets Hygiene:** Never commit `.env`, `secrets.yaml`, or `.agents/plugins/smart-home/mcp_config.json` (update `*.example` templates instead).
