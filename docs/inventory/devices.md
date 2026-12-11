# Hardware & Smart Home Device Inventory

Track the Debian host hardware, radio coordinators, and physical IoT devices here.

## Debian Host Hardware

- **Hostname**: `ContainerHost01`
- **Machine / Model**: `TBD`
- **Architecture**: `amd64`
- **OS / Debian Version**: `TBD` (check with `cat /etc/os-release`)
- **Podman Version / Runtime**: `TBD` (`crun`, `journald`, AppArmor `containers-default-0.62.2`)
- **Podman Mode**: `rootful` (`/etc/containers/systemd`)
- **Storage / Data Path**: `/srv/containers`
- **Home Assistant Unit**: `homeassistant.service` (`ghcr.io/home-assistant/home-assistant:stable`, observed `2026.11.2`, config at `/srv/containers/homeassistant/config`)

## Radio Coordinators & Bridges

| Protocol | Hardware | Interface / Symlink | Firmware | Service |
| --- | --- | --- | --- | --- |
| Zigbee | `TBD` | `/dev/zigbee-coordinator` | `TBD` | Zigbee2MQTT |
| Thread / Matter | `TBD` | `/dev/thread-radio` | `TBD` | Matter Server / OTBR |
| Z-Wave | `TBD` | `/dev/zwave-controller` | `TBD` | Z-Wave JS UI (if added) |
| Bluetooth | Host Bluetooth (`bluetooth.service`) | Host D-Bus (`/run/dbus:ro`) | `TBD` | Home Assistant |

## Smart Home Devices

| Room / Area | Device / Entity | Model / Vendor | Protocol | Integration | Notes |
| --- | --- | --- | --- | --- | --- |
| Master Bedroom | `climate.master_thermostat` | `TBD` | `TBD` | Home Assistant | Scheduled nightly heating (20:30–23:00 @ 66°F) |
| Master Bedroom | Humidifier (`humidifier` domain) | `TBD` | `TBD` | Home Assistant | Scheduled nightly sleep mode (21:00–07:30) |
| Mobile | `notify.mobile_app_pixel_9` | Google Pixel 9 | Wi-Fi / Cellular | HA Companion App | Receives automation notifications |
