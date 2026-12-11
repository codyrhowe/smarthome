# Network & Service Port Inventory

Fill in your actual LAN/VLAN details below (avoid committing public IPs or secrets).

## Hosts & Subnets

| Role | Hostname | IP Address | VLAN / Subnet | Notes |
| --- | --- | --- | --- | --- |
| Debian Smart Home Host | `ContainerHost01` | `192.168.1.xxx` | Main / IoT | Runs rootful Podman + `homeassistant.service` |
| Router / Gateway | `tbd-router` | `192.168.1.1` | Main | DHCP / DNS |
| NAS / Backup Target | `tbd-nas` | `192.168.1.xxx` | Main | Off-host backup destination |

## Service Port Map (Debian Host)

| Service | Port(s) | Protocol | Binding | Status |
| --- | --- | --- | --- | --- |
| Home Assistant | `8123` | HTTP/WS | Host (`0.0.0.0`) | Running |
| Mosquitto (MQTT) | `1883`, `9001` | TCP / WS | `0.0.0.0` (LAN) | Planned |
| Zigbee2MQTT UI | `8080` | HTTP | `0.0.0.0` (LAN) | Planned |
| Matter Server | `5580` | WS | Host (`localhost`/LAN) | Planned |
| ESPHome Dashboard | `6052` | HTTP | Host (`0.0.0.0`) | Planned |
| Home Assistant MCP | `8086` | Streamable HTTP (`/mcp`) | `0.0.0.0` (LAN only) | Running |
| Podman MCP | `8087` | HTTP/SSE (`/mcp`, `/sse`) | `0.0.0.0` (LAN only) | Running |

## Remote Access & DNS

- **Local DNS / mDNS**: `TBD`
- **VPN / Overlay (e.g., Tailscale / WireGuard)**: `TBD`
- **Reverse Proxy / TLS (e.g., Caddy / Traefik / Cloudflare Tunnel)**: `TBD`
