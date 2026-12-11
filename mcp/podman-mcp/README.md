# Podman MCP Server (`manusa/podman-mcp-server`)

**Status:** Running on `ContainerHost01` (`podman-mcp.service`, rootful Quadlet, LAN port `8087`).

Provides MCP tools for inspecting and managing Podman containers, images, volumes, networks, and logs on `ContainerHost01` via the native Podman REST API (`/run/podman/podman.sock`).

## Files

- [Containerfile](Containerfile) — Builds a minimal `debian:bookworm-slim` image containing the standalone `manusa/podman-mcp-server` Linux binary.
- [podman-mcp.container](podman-mcp.container) — Rootful Podman Quadlet (`podman-mcp.service`) mounting `/run/podman/podman.sock` and exposing Streamable HTTP (`/mcp`) and SSE (`/sse`) on port `8087`.
- [deploy.ps1](deploy.ps1) — Builds the image on `ContainerHost01`, enables `podman.socket`, installs `smarthome.network` + `podman-mcp.container`, and starts `podman-mcp.service`.

## Deploy from Windows

```powershell
# Preview target, image, and endpoint
.\mcp\podman-mcp\deploy.ps1 -DryRun

# Build image and deploy Quadlet to ContainerHost01
.\mcp\podman-mcp\deploy.ps1
```

To upgrade `podman-mcp-server` later, rebuild without cache:

```powershell
.\mcp\podman-mcp\deploy.ps1 -NoCache
```

## Verify on `ContainerHost01`

```bash
sudo systemctl status podman.socket podman-mcp.service
sudo journalctl -u podman-mcp.service -n 50 --no-pager
```

## Connect Your MCP Client

Point your MCP client (Antigravity / IDE / Claude / etc.) to the Streamable HTTP endpoint (replace IP with `ContainerHost01`'s IP):

```json
{
  "mcpServers": {
    "podman": {
      "url": "http://<ContainerHost01-IP>:8087/mcp"
    }
  }
}
```

*(For older MCP clients that only support SSE, use `http://<ContainerHost01-IP>:8087/sse`.)*

## Notes

- **`PodmanArgs=--interactive`**: `manusa/podman-mcp-server` (`v0.0.15`) starts the HTTP server in a goroutine and blocks on `ServeStdio()` on the main goroutine. Keeping stdin open prevents immediate EOF exit (`exit=0`) in detached containers.

## Security Reminder

- `manusa/podman-mcp-server` does not enforce HTTP authentication on `--port`, and `/run/podman/podman.sock` has root-equivalent privileges on `ContainerHost01`.
- Ensure port `8087` is **never** port-forwarded on your router or exposed outside your trusted home LAN.
- If you want to restrict listening to a specific host IP (e.g., a management VLAN or Tailscale IP), update `PublishPort=` in [podman-mcp.container](podman-mcp.container).
