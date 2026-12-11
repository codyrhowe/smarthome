# Smart Home Infrastructure & Management

Central workspace for provisioning, configuring, documenting, and operating the Smart Home stack running on a **Debian** host with **Podman Quadlets**.

## Service Inventory & Status

| Service | Directory | Status | Notes |
| --- | --- | --- | --- |
| **Home Assistant** | [services/home-assistant/](services/home-assistant/) | Running (`homeassistant.service`) | Core smart home hub on `ContainerHost01` |
| **Home Assistant MCP** | [mcp/home-assistant-mcp/](mcp/home-assistant-mcp/) | Running (`home-assistant-mcp.service`) | Full HA management via `homeassistant-ai/ha-mcp` (`:8086/mcp`) |
| **Podman MCP** | [mcp/podman-mcp/](mcp/podman-mcp/) | Running (`podman-mcp.service`) | Container lifecycle inspection & management (`:8087/mcp`) |
| **Mosquitto (MQTT)** | [services/mosquitto/](services/mosquitto/) | Planned | MQTT broker for Zigbee2MQTT & IoT devices |
| **Zigbee2MQTT** | [services/zigbee2mqtt/](services/zigbee2mqtt/) | Planned | Zigbee coordinator bridge |
| **Matter Server** | [services/matter-server/](services/matter-server/) | Planned | Matter controller for Home Assistant |
| **ESPHome** | [services/esphome/](services/esphome/) | Planned | Custom ESP32/ESP8266 device firmware & dashboard |

## Workspace Layout

```text
Smart Home/
├── docs/               # Architecture diagrams, network/device inventory, and ops runbooks
├── host/               # Debian host bootstrap, udev rules, Podman config, deploy & backup scripts
├── services/           # Podman Quadlet unit definitions (.container, .network) & service configs
├── home-assistant/     # Modular Home Assistant YAML (packages, automations, blueprints, dashboards)
├── mcp/                # Hybrid MCP setup: Debian container Quadlets + local workstation client configs
└── secrets/            # Local-only secrets storage (gitignored)
```

## Quick Start

1. **Configure local environment**: Copy [.env.example](.env.example) to `.env` and populate your Debian host IP, SSH username, timezone, and paths.
2. **Document your current setup**: Fill in [docs/inventory/network.md](docs/inventory/network.md) and [docs/inventory/devices.md](docs/inventory/devices.md) with your current Debian host and Home Assistant details.
3. **Verify Home Assistant Quadlet**: Compare [services/home-assistant/homeassistant.container](services/home-assistant/homeassistant.container) against `/etc/containers/systemd/homeassistant.container` on `ContainerHost01`, then follow [docs/runbooks/deployment.md](docs/runbooks/deployment.md).
4. **Deploy new services & MCP servers**: Populate `.env` files for services you are ready to deploy, sync Quadlets with [host/scripts/deploy-quadlets.ps1](host/scripts/deploy-quadlets.ps1), and wire up your local MCP client using [mcp/client-config/mcp_servers.example.json](mcp/client-config/mcp_servers.example.json).

## Conventions & Change Control

- **No secrets in Git**: Never commit `.env`, `secrets.yaml`, `.agents/plugins/smart-home/mcp_config.json`, API tokens, or keys. Always keep sanitized `*.example` templates committed instead.
- **Branch-only workflow**: Do not edit or commit directly on `main`. Work on a feature/change branch (`feat/<topic>`, `fix/<topic>`, `change/<topic>`), verify on `ContainerHost01`, then merge to `main` and tag known-good states (`prod/YYYY-MM-DD-NN`).
- **Automated guardrails**:
  - Antigravity `PreToolUse` hooks ([.agents/plugins/smart-home/hooks.json](.agents/plugins/smart-home/hooks.json)) block edits/commits on `main` and require explicit approval for deploys, merges, pushes, and mutating MCP calls.
  - Local Git hook ([.githooks/pre-commit](.githooks/pre-commit)) blocks direct commits on `main` and scans staged diffs for secrets/invalid JSON. On a fresh clone, enable it once with `git config core.hooksPath .githooks`.
- **Quadlet-first**: Container runtime definitions live as systemd Quadlets (`*.container`, `*.network`, `*.volume`) under `services/` or `mcp/`.
- **Status tracking**: Keep the Service Inventory table above updated as planned services are deployed.
