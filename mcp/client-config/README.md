# Local MCP Client Configuration Templates

Reference configurations for connecting your workstation (Antigravity, IDE, or CLI MCP clients) to your Smart Home MCP servers.

## Antigravity Workspace Plugin

For Antigravity, the active workspace-scoped MCP config lives at [../../.agents/plugins/smart-home/mcp_config.json](../../.agents/plugins/smart-home/mcp_config.json) (gitignored; sanitized template at `mcp_config.example.json`).
You can inspect active servers and discovered tools in Antigravity under **Additional Options (...) > MCP Servers**.

## Other MCP Clients

1. Copy [mcp_servers.example.json](mcp_servers.example.json) to `mcp_servers.json` (gitignored) for local reference, or copy the relevant server entries into your AI tool's MCP configuration file.
2. Choose between:
   - **Remote containerized MCP** (`url` pointing to the Debian host or an SSH-forwarded localhost port), **or**
   - **Local workstation `stdio` MCP** (running locally on Windows while connecting remotely to the Home Assistant API / Debian Podman SSH socket).
3. Replace all placeholder hostnames, ports, and bearer tokens before enabling.

> Note: Home Assistant also includes a built-in **Model Context Protocol Server** integration (typically served at `http://<ha-host>:8123/mcp_server/sse` once enabled in HA), which can be used directly or alongside a dedicated standalone Home Assistant MCP container.
