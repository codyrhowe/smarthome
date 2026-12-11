# Home Assistant MCP Server (`homeassistant-ai/ha-mcp`)

**Status:** Running on `ContainerHost01` (`home-assistant-mcp.service`, rootful Quadlet, LAN port `8086`, image `ghcr.io/homeassistant-ai/ha-mcp:latest`).

Provides ~80+ MCP tools for deep Home Assistant management—creating/editing automations, scripts, scenes, blueprints, Lovelace dashboards, helpers, areas/labels/registries, inspecting execution traces, reading history/logs, evaluating templates, and calling services.

## Files

- [home-assistant-mcp.container](home-assistant-mcp.container) — Rootful Podman Quadlet (`home-assistant-mcp.service`) running `ha-mcp-web` (Streamable HTTP) on port `8086` with `AutoUpdate=registry`.
- [ha-mcp-data.volume](ha-mcp-data.volume) — Named Podman volume mounted at `/home/mcpuser/.ha-mcp` (preserves non-root `mcpuser` permissions automatically).
- [.env.example](.env.example) — Reference host environment file (`/srv/containers/mcp/home-assistant-mcp/.env`).
- [deploy.ps1](deploy.ps1) — Reads `HA_URL` and `HA_TOKEN` from root `.env`, installs the host `.env` (`0600`) and Quadlets on `ContainerHost01`, and starts `home-assistant-mcp.service`.

## Deploy from Windows

Ensure `HA_URL` and `HA_TOKEN` (Home Assistant Long-Lived Access Token) are populated in root [.env](../../.env), then run:

```powershell
# Preview settings (token is never printed)
.\mcp\home-assistant-mcp\deploy.ps1 -DryRun

# Deploy Quadlets, upload host .env (0600), and start home-assistant-mcp.service
.\mcp\home-assistant-mcp\deploy.ps1
```

Optional: Set `HA_MCP_SECRET_PATH=/mcp_<random>` in root `.env` (or pass `-SecretPath`) to protect the endpoint behind a capability URL path.

## Endpoints

- **Streamable HTTP MCP:** `http://<ContainerHost01-IP>:8086/mcp` (or your custom `MCP_SECRET_PATH`)
- **Web Settings UI:** `http://<ContainerHost01-IP>:8086/mcp/settings`
