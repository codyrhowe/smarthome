# Home Assistant (Podman Quadlet)

**Status:** Running as rootful Quadlet `homeassistant.service` on `ContainerHost01`.

## Live Configuration Captured

[homeassistant.container](homeassistant.container) is a 1:1 copy of `/etc/containers/systemd/homeassistant.container` on `ContainerHost01`:

- **Systemd unit:** `/etc/containers/systemd/homeassistant.container` (`homeassistant.service`, `WantedBy=multi-user.target`)
- **Ordering:** `After=network-online.target bluetooth.service`
- **Image:** `ghcr.io/home-assistant/home-assistant:stable` (`AutoUpdate=registry`)
- **Network:** `host`
- **Volumes:** `/srv/containers/homeassistant/config:/config:Z` and `/run/dbus:/run/dbus:ro`
- **Security / Capabilities:** `SecurityLabelDisable=true`, `AddCapability=NET_ADMIN`, `AddCapability=NET_RAW` (required for `habluetooth` automatic adapter recovery and `aiodhcpwatcher` DHCP discovery)
- **Timezone:** `TZ=America/Denver`
- **Restart / Timeout:** `Restart=always`, `TimeoutStartSec=900`

## Configuration Files

Modular Home Assistant YAML files (packages, automations, blueprints, dashboards) live in [../../home-assistant/](../../home-assistant/).
