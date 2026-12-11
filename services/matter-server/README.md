# Python Matter Server

**Status:** Planned (not yet deployed)

Official Matter controller backend used by Home Assistant's **Matter** integration.

## Pre-Deployment Checklist

1. Ensure IPv6 is enabled on your Debian host LAN interface (Matter requires IPv6 & mDNS).
2. Deploy [matter-server.container](matter-server.container) and start `matter-server.service`.
3. In Home Assistant, add the **Matter (BETA)** integration and point it to `ws://localhost:5580/ws` (or `ws://<debian-host-ip>:5580/ws`).
