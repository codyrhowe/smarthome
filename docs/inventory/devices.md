# Hardware & Smart Home Device Inventory

Live inventory captured from `ContainerHost01` and Home Assistant (`2026.12.2`) via `smart-home_home-assistant` MCP.
*(Last synced: 2026-12-11 — 2 floors, 11 areas, 26 active integrations, 47 devices, 126 entities.)*

---

## Debian Host (`ContainerHost01`)

- **Hostname:** `ContainerHost01`
- **Architecture:** `amd64`
- **Podman Mode:** `rootful` (`/etc/containers/systemd`, `crun`, `journald`, AppArmor `containers-default-0.62.2`)
- **Storage / Data Path:** `/srv/containers`
- **Running Containers:**
  - `homeassistant.service` — `ghcr.io/home-assistant/home-assistant:stable` (`2026.12.2`, config at `/srv/containers/homeassistant/config`, `Network=host`)
  - `podman-mcp.service` — `localhost/podman-mcp-server:latest` (`v0.0.15`, `:8087/mcp`)
  - `home-assistant-mcp.service` — `ghcr.io/homeassistant-ai/ha-mcp:latest` (`v9.5.0`, `:8086/mcp`)

---

## Bridges, Hubs & Radio Adapters

| Protocol / Role | Hardware | Model / Interface | Area | Integration |
| --- | --- | --- | --- | --- |
| **Lutron Clear Connect** | Lutron Smart Bridge Pro 2 | `L-BDGPRO2-WH` | Unassigned | `lutron_caseta` |
| **Bluetooth (BLE)** | Broadcom USB Bluetooth Adapter (`hci0`) | `BCM20702A0` (`0a5c:21e8`, via `/run/dbus:ro`) | Office | `bluetooth` |
| **Blink Sync Module** | Blink Sync Module (`blink Morgan House`) | Blink Hub | Master Bedroom | `blink` |
| **Thread** | Border Router(s) discovered via Zeroconf | Google Nest Hub / Google TV Streamers | — | `thread` |
| **Video Streaming** | Built-in `go2rtc` | Home Assistant `go2rtc` | — | `go2rtc` |

---

## Floors & Areas

| Floor | Area Name | Area ID | Assigned Devices |
| --- | --- | --- | --- |
| **Main Floor** (`main_floor`, Level 1) | Master Bedroom | `master_bedroom` | 7 |
| **Main Floor** | Living Room | `living_room` | 3 |
| **Main Floor** | Front Entry | `entry` | 4 |
| **Main Floor** | Hallway | `hallway` | 1 |
| **Main Floor** | Garage | `garage` | 1 |
| **Main Floor** | Office | `office` | 2 |
| **Main Floor** | Kitchen | `kitchen` | 0 |
| **Exterior** (`exterior`) | Back Deck | `back_deck` | 6 |
| **Exterior** | Driveway | `driveway` | 1 |
| **Exterior** | Front Eaves | `front_eaves` | 1 |
| *Unassigned Floor* | Bedroom | `bedroom` | 0 |

---

## Devices by Area

### Main Floor

| Area | Device Name | Manufacturer | Model | Integration | Notes |
| --- | --- | --- | --- | --- | --- |
| **Master Bedroom** | Master Bedroom Main Lights | Lutron | `PD-6WCL-XX` (WallDimmer) | `lutron_caseta` | Via Smart Bridge |
| **Master Bedroom** | Master Bedroom Pico | Lutron | `PJ2-3BRL-GXX-X01` (3-Button Raise/Lower) | `lutron_caseta` | Via Smart Bridge |
| **Master Bedroom** | Master Fireplace | TP-Link | `HS103` | `tplink` | Smart plug powering heater/fireplace; backs `Master Thermostat` |
| **Master Bedroom** | Master Humidifier | VeSync | `LUH-O451S-WUS` (OasisMist 4.5L) | `vesync` | Backs `Master Hygrostat` & automation |
| **Master Bedroom** | Master Bedroom Thermometer | Govee | `GV5179` (`5179 6915`) | `govee_ble` | Local BLE sensor via `hci0` |
| **Master Bedroom** | Master Bedroom display | Google Inc. | Google Nest Hub | `cast` | Smart display / media player |
| **Master Bedroom** | blink Morgan House | Blink | Sync Module / Alarm Panel | `blink` | Alarm control panel |
| **Living Room** | Living Room TV | Samsung | 7 Series 65" (`UN65RU7100FXZA`) | `samsungtv` | TV & remote entity |
| **Living Room** | Living Room Chromecast | Google Inc. | Chromecast HD | `cast` | Media player |
| **Living Room** | Living Room Speaker | Google Inc. | Google Home Mini | `cast` | Smart speaker |
| **Front Entry** | Front Door | Google Nest | Nest Doorbell | `nest` | Camera, chime & motion events |
| **Front Entry** | Porch A | Tuya | Smart BR30 RGBCW NA | `tuya` | Smart bulb |
| **Front Entry** | Porch B | Tuya | Smart BR30 RGBCW NA | `tuya` | Smart bulb |
| **Front Entry** | Porch C | Tuya | Smart BR30 RGBCW NA | `tuya` | Smart bulb |
| **Hallway** | Hallway | Google Nest | Nest Thermostat | `nest` | Main HVAC climate control |
| **Garage** | Garage Side Door | Blink | Blink Camera | `blink` | Camera, motion & battery sensors |
| **Office** | Office Speaker | Google Inc. | Google Home Mini | `cast` | Smart speaker |
| **Office** | `hci0` Bluetooth Adapter | Broadcom Corp | `BCM20702A0` (`0a5c:21e8`) | `bluetooth` | Host USB Bluetooth radio |

### Exterior

| Area | Device Name | Manufacturer | Model | Integration | Notes |
| --- | --- | --- | --- | --- | --- |
| **Front Eaves** | Front Eaves Plugs (*Christmas Lights*) | Lutron | `PD-8ANS-XX` (WallSwitch) | `lutron_caseta` | Via Smart Bridge |
| **Driveway** | Driveway | Blink | Blink Camera | `blink` | Camera, motion & battery sensors |
| **Back Deck** | Back Door | Blink | Blink Camera | `blink` | Camera, motion & battery sensors |
| **Back Deck** | Deck A | Tuya | Smart BR30 RGBCW NA | `tuya` | Smart bulb |
| **Back Deck** | Deck B | Tuya | Smart BR30 RGBCW NA | `tuya` | Smart bulb |
| **Back Deck** | Deck C | Tuya | Smart BR30 RGBCW NA | `tuya` | Smart bulb |
| **Back Deck** | Deck D | Tuya | Smart BR30 RGBCW NA | `tuya` | Smart bulb |
| **Back Deck** | Deck E | Tuya | Smart BR30 RGBCW NA | `tuya` | Smart bulb |

### Unassigned Area — Media & Cast Devices

| Device Name | Manufacturer | Model | Integration | Notes |
| --- | --- | --- | --- | --- |
| Living Room TV *(onn)* | onn | onn. Full HD Streaming Device | `cast` | Candidate to assign to Living Room or rename |
| Living Room TV *(Streamer)* | Google | Google TV Streamer | `cast` | Duplicate friendly name with Samsung TV & onn |
| Garage TV | onn | onn. Streaming Device 4K Pro | `cast` | Candidate to assign to Garage |
| Google Streamer Office | Google Inc. | Chromecast HD | `cast` | Candidate to assign to Office |
| Google Streamer Upstairs | Google | Google TV Streamer | `cast` | Needs floor/area assignment |
| Basement Google Streamer | Google | Google TV Streamer | `cast` | Needs floor/area assignment |
| 43" Crystal UHD | Samsung (`U8000F_X22`) | 43" Crystal UHD | `cast` | Samsung TV integration ignored; Cast active |
| Chromecast7022 | Google Inc. | Chromecast HD | `cast` | Needs room name/area |
| GoogleTV1951 | Google | Google TV Streamer | `cast` | Needs room name/area |
| GoogleTV6078 | Google | Google TV Streamer | `cast` | Needs room name/area |
| GoogleTV7364 | Google | Google TV Streamer | `cast` | Needs room name/area |
| GoogleTV7545 | Google | Google TV Streamer | `cast` | Needs room name/area |

### Mobile Companion Devices (`mobile_app`)

| Device Name | Manufacturer | Model | Notes |
| --- | --- | --- | --- |
| Pixel 11 Pro | Google | Pixel 11 Pro | Active phone |
| Pixel 9 | Google | Pixel 9 | Referenced in current `automations.yaml` notifications |
| Cody’s iPad | Apple | `iPad5,3` | Companion app |
| Lenovo Tablet | Lenovo | `Lenovo TB125FU` | Companion app |

---

## Active Integrations, Helpers & Automations

### Integrations (26 Loaded, 3 Ignored)
- **Device / Hub Integrations:** `lutron_caseta`, `tplink`, `tuya`, `nest` (*Morgan House*), `blink`, `vesync`, `govee_ble`, `samsungtv`, `cast`, `bluetooth`, `thread`, `mobile_app` (×4).
- **Virtual Helpers (UI Config Entries):**
  - `generic_thermostat` — **Master Thermostat** (`climate.master_thermostat`)
  - `generic_hygrostat` — **Master Hygrostat** (`humidifier.master_hygrostat`)
- **Core / Built-in Services:** `sun`, `go2rtc`, `backup`, `shopping_list`, `met` (Weather), `radio_browser`, `google_translate`, `marketplace`, `analytics`.
- **Ignored Entries (`not_loaded`):** Old Raspberry Pi Bluetooth (`hci1`), `Nathan’s HomePod (HomePod Mini)` (`apple_tv`), `43" Crystal UHD` (`samsungtv`).

### Automations (2 in `home-assistant/automations.yaml`)
- **Heat Master Bedroom** — Nightly schedule (`20:30` turn on `climate.master_thermostat` @ 66°F, `23:00` turn off), currently `off`.
- **Humidify Master Bedroom** — Nightly schedule (`21:00` turn on `Master Humidifier` in `sleep` mode, `07:30` turn off), currently `off`.

---

## Inventory Audit Notes & Cleanup Candidates

1. **Notification target update:** Both Master Bedroom automations still send alerts to `notify.mobile_app_pixel_9` instead of `notify.mobile_app_pixel_11_pro` (or a notification group).
2. **Unavailable devices observed (2026-12-11):** All 8 Tuya BR30 bulbs (`Porch A–C`, `Deck A–E`) and the VeSync `Master Humidifier` reported `unavailable` (likely powered off at wall switches / unplugged).
3. **Unassigned Cast devices & duplicate names:** 12 Cast devices have no area assigned, and three different devices share the name `Living Room TV` (Samsung TV, onn streamer, Google TV Streamer).
4. **Unused areas:** Default `Bedroom` area (unassigned floor) and `Kitchen` have 0 assigned devices; `Basement` / `Upstairs` floors don't exist yet even though streamers exist for those locations.
5. **Container capabilities (optional):** Home Assistant logs note missing `NET_ADMIN` / `NET_RAW` capabilities for automatic Bluetooth adapter recovery (`habluetooth`) and DHCP discovery (`aiodhcpwatcher`). Can be evaluated in a separate Quadlet change branch.
