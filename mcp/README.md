# Model Context Protocol (MCP) Servers & Client Configs

**Status:** Both **Podman MCP** (`podman-mcp.service`, `:8087/mcp`) and **Home Assistant MCP** (`home-assistant-mcp.service`, `:8086/mcp`) are **Running** on `ContainerHost01`.

This workspace uses a **hybrid MCP layout**:
1. **Debian Host Containers (`mcp/<server>/`)**: Podman Quadlet definitions for running MCP servers alongside your Smart Home stack on the Debian host (exposed over Streamable HTTP / SSE on LAN, Tailscale, or SSH tunnel).
2. **Local Client Configs (`mcp/client-config/`)**: Sanitized configuration templates for wiring remote HTTP/SSE MCP servers (or locally-spawned `stdio` MCP servers) into your AI assistant / IDE on this workstation.

## Planned MCP Servers

| Server | Directory | Purpose | Transport Options |
| --- | --- | --- | --- |
| **Home Assistant MCP** | [home-assistant-mcp/](home-assistant-mcp/) | Query entities, call services, inspect logs, manage automations/helpers | Host container (Streamable HTTP/SSE), HA built-in MCP Server integration, or local `stdio` |
| **Podman MCP** | [podman-mcp/](podman-mcp/) | Inspect containers, logs, images, networks, and Quadlet service state | Host container mounting `podman.sock`, or local `stdio` over SSH (`CONTAINER_HOST`) |

## Security Guidelines

- **Never expose MCP endpoints to the public internet** without strong authentication/TLS. Bind containers to `127.0.0.1` (accessed via SSH tunnel) or restrict strictly to your trusted LAN / Tailscale interface.
- **Least privilege**: Use a dedicated Home Assistant Long-Lived Access Token per MCP client, and consider read-only modes or rootless Podman sockets where available.
- **Keep real configs out of Git**: Copy `mcp_servers.example.json` to `mcp_servers.json` (gitignored) or configure tokens via your client's secret/environment store.
