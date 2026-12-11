# Containerized Services (Podman Quadlets)

Each subdirectory holds the **Podman Quadlet** unit definition (`*.container`), service-specific configuration templates, and environment templates (`*.env.example`).

## Directory Structure

- [networks/smarthome.network](networks/smarthome.network) — Shared bridge network (`smarthome`) for services that don't require host networking.
- [home-assistant/](home-assistant/) — **Running** (template for adopting existing container into Quadlet management).
- [mosquitto/](mosquitto/) — **Planned** MQTT broker.
- [zigbee2mqtt/](zigbee2mqtt/) — **Planned** Zigbee bridge.
- [matter-server/](matter-server/) — **Planned** Matter controller.
- [esphome/](esphome/) — **Planned** ESPHome dashboard & firmware builder.

## Debian & Podman Quadlet Notes

1. **Debian uses AppArmor (not SELinux)** by default, so volume mounts omit `:Z` / `:z` SELinux relabel flags.
2. **Host vs. Bridge Networking**:
   - Services needing mDNS, SSDP, DHCP, or IPv6 Matter discovery (`home-assistant`, `matter-server`, optionally `esphome`) use `Network=host`.
   - Services communicating strictly over TCP (`mosquitto`, `zigbee2mqtt`) can attach to `Network=smarthome.network` and publish only needed ports.
3. **Paths**: Quadlet unit files use `/srv/containers/...` to match the existing layout on `ContainerHost01`.
4. **Auto-updates**: Quadlets include `AutoUpdate=registry` so `podman auto-update` can manage image updates cleanly when enabled.
