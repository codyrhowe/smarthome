# Smart Home Architecture

## High-Level Topology

```mermaid
flowchart LR
    subgraph Workstation["Windows Workstation (This Workspace)"]
        IDE["IDE / AI Assistant"]
        LocalMCP["Local MCP Client Configs\n(mcp/client-config)"]
        Scripts["Deploy Scripts\n(host/scripts)"]
        IDE --> LocalMCP
    end

    subgraph Debian["ContainerHost01 — Debian Host (Rootful Podman + Quadlets)"]
        subgraph HostNet["Host Network (mDNS / IPv6 / Discovery)"]
            HA["Home Assistant\n(:8123) [Running]"]
            Matter["Matter Server\n(:5580) [Planned]"]
            ESPHome["ESPHome\n(:6052) [Planned]"]
        end

        subgraph BridgeNet["smarthome.network (Bridge)"]
            MQTT["Mosquitto MQTT\n(:1883) [Planned]"]
            Z2M["Zigbee2MQTT\n(:8080) [Planned]"]
            HAMCP["Home Assistant MCP\n(:8086) [Running]"]
            PodMCP["Podman MCP\n(:8087) [Running]"]
        end

        PodSock[("podman.sock")]
        Storage[("/srv/containers/*")]
        USB["USB Coordinators\n(/dev/zigbee-coordinator, etc.)"]

        Z2M --> MQTT
        HA --> MQTT
        HA --> Matter
        HAMCP --> HA
        PodMCP --> PodSock
        Z2M -.-> USB
        HA --> Storage
        MQTT --> Storage
        Z2M --> Storage
    end

    Scripts -- "SCP / SSH" --> Debian
    LocalMCP -- "HTTP/SSE (LAN / Tailscale / SSH Tunnel)" --> HAMCP
    LocalMCP -- "HTTP/SSE or SSH" --> PodMCP
```

## Design Principles

1. **Declarative Container Lifecycle**: Every service is defined as a version-controlled Podman Quadlet (`*.container`, `*.network`) managed by `systemd`.
2. **Separation of Config vs. Runtime State**: Declarative YAML, scripts, and templates live in this workspace; databases, runtime caches, and secrets live strictly on the Debian host (or gitignored locally).
3. **Hybrid MCP Access**: MCP servers can run containerized on the Debian host close to Home Assistant and `podman.sock`, while local client configs here keep AI tooling easy to connect and update.
4. **Least-Privilege Networking**: Only services requiring mDNS/SSDP/IPv6 discovery use `Network=host`. Internal services and MCP servers attach to `smarthome.network` and bind cautiously.
