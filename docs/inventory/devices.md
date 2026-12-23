# Hardware & Smart Home Device Inventory

Live inventory captured from `ContainerHost01` and Home Assistant (`2026.12.2`) via `smart-home_home-assistant` MCP.
*(Last synced: 2026-12-23 — 4 floors, 13 areas, 31 active integrations/helpers, 52 devices, 142 entities, 4 labels, 9 automations.)*

---

## Debian Host (`ContainerHost01`)

- **Hostname:** `ContainerHost01`
- **Architecture:** `amd64`
- **Podman Mode:** `rootful` (`/etc/containers/systemd`, `crun`, `journald`, AppArmor `containers-default-0.62.2`)
- **Storage / Data Path:** `/srv/containers`
- **Running Services & Containers:**
  - `homeassistant.service` — `ghcr.io/home-assistant/home-assistant:stable` (`2026.12.2`, config at `/srv/containers/homeassistant/config`, `Network=host`)
  - `podman-mcp.service` — `localhost/podman-mcp-server:latest` (`v0.0.15`, `:8087/mcp`)
  - `home-assistant-mcp.service` — `ghcr.io/homeassistant-ai/ha-mcp:latest` (`v9.5.0`, `:8086/mcp`)
  - `tailscaled.service` — Native Debian Tailscale daemon (`--accept-dns=false`, `tailscale serve --bg 8123` private HTTPS proxy to Home Assistant)

---

## Bridges, Hubs & Radio Adapters

| Protocol / Role | Hardware | Model / Interface | Area | Integration |
| --- | --- | --- | --- | --- |
| **Lutron Clear Connect** | Lutron Smart Bridge Pro 2 | `L-BDGPRO2-WH` | Office | `lutron_caseta` |
| **Bluetooth (BLE)** | Broadcom USB Bluetooth Adapter (`hci0`) | `BCM20702A0` (`0a5c:21e8`, via `/run/dbus:ro`) | Office | `bluetooth` |
| **Blink Sync Module** | Blink Sync Module (`blink Morgan House`) | Blink Hub | Master Bedroom | `blink` |
| **Thread** | Border Router(s) discovered via Zeroconf | Google Nest Hub / Google TV Streamers | — | `thread` |
| **Video Streaming** | Built-in `go2rtc` | Home Assistant `go2rtc` | — | `go2rtc` |

---

## Floors & Areas

| Floor | Area Name | Area ID | Climate Sensors | Assigned Entities |
| --- | --- | --- | --- | --- |
| **Upstairs** (`upstairs`, Level 2) | Upstairs | `upstairs` | — | 4 |
| **Main Floor** (`main_floor`, Level 1) | Master Bedroom | `master_bedroom` | Govee Temp & Humidity | 30 |
| **Main Floor** | Living Room | `living_room` | — | 3 |
| **Main Floor** | Front Entry | `entry` | — | 7 |
| **Main Floor** | Hallway | `hallway` | Nest Temp & Humidity | 4 |
| **Main Floor** | Garage | `garage` | — | 6 |
| **Main Floor** | Office | `office` | — | 5 |
| **Main Floor** | Piano Room | `piano_room` | — | 2 |
| **Main Floor** | Kitchen | `kitchen` | — | 0 |
| **Basement** (`basement`, Level -1) | Basement Family Room | `basement_family_room` | — | 3 |
| **Exterior** (`exterior`) | Back Deck | `back_deck` | — | 12 |
| **Exterior** | Driveway | `driveway` | — | 6 |
| **Exterior** | Front Eaves | `front_eaves` | — | 1 |

---

## Devices by Area

### Main Floor

| Area | Device Name | Manufacturer | Model | Integration | Notes |
| --- | --- | --- | --- | --- | --- |
| **Master Bedroom** | Master Bedroom Main Lights | Lutron | `PD-6WCL-XX` (WallDimmer) | `lutron_caseta` | Via Smart Bridge |
| **Master Bedroom** | Master Bedroom Pico | Lutron | `PJ2-3BRL-GXX-X01` (3-Button Raise/Lower) | `lutron_caseta` | Via Smart Bridge |
| **Master Bedroom** | Master Fireplace | TP-Link | `HS103` | `tplink` | Smart plug powering heater/fireplace; backs `Master Thermostat` (hardened cycle/keep-alive limits) |
| **Master Bedroom** | Master Christmas Tree | TP-Link | `HS103` | `tplink` | Seasonal smart plug (`Seasonal` label; member of `switch.christmas_decor`) |
| **Master Bedroom** | Master Humidifier | VeSync | `LUH-O451S-WUS` (OasisMist 4.5L) | `vesync` | Controlled directly via native `humidifier.master_humidifier` & automation |
| **Master Bedroom** | Master Bedroom Thermometer | Govee | `GV5179` (`5179 6915`) | `govee_ble` | Local BLE sensor via `hci0` (RSSI diagnostic sensor enabled; bound to `master_bedroom` area) |
| **Master Bedroom** | Master Bedroom display | Google Inc. | Google Nest Hub | `cast` | Smart display / media player |
| **Master Bedroom** | blink Morgan House | Blink | Sync Module / Alarm Panel | `blink` | Alarm control panel |
| **Living Room** | Living Room TV | Samsung | 7 Series 65" (`UN65RU7100FXZA`) | `samsungtv` | TV & remote entity |
| **Living Room** | Living Room Speaker | Google Inc. | Google Home Mini | `cast` | Smart speaker |
| **Front Entry** | Front Door | Google Nest | Nest Doorbell | `nest` | Camera, chime & motion events |
| **Front Entry** | Porch A–C | Tuya | Smart BR30 RGBCW NA (×3) | `tuya` | Grouped under `light.front_porch` (`Exterior Lighting` label) |
| **Hallway** | Hallway | Google Nest | Nest Thermostat | `nest` | Main HVAC climate control; temp & humidity bound to `hallway` area |
| **Garage** | Garage Side Door | Blink | Blink Camera | `blink` | Camera, motion & battery sensors |
| **Office** | Smart Bridge (`Smart Bridge 2`) | Lutron | `L-BDGPRO2-WH` | `lutron_caseta` | Lutron Clear Connect hub |
| **Office** | Google Streamer Office | Google Inc. | Chromecast HD | `cast` | Media player |
| **Office** | Office Speaker | Google Inc. | Google Home Mini | `cast` | Smart speaker |
| **Office** | 3D Printer | Feit Electric (`tuya`) | Smart Indoor Plug | `tuya` | `switch.3d_printer_socket` (`Critical` label; excluded from `Christmas Decor`) |
| **Office** | `hci0` Bluetooth Adapter | Broadcom Corp | `BCM20702A0` (`0a5c:21e8`) | `bluetooth` | Host USB Bluetooth radio |
| **Piano Room** | Piano Room Christmas Tree | Feit Electric (`tuya`) | Smart Indoor Plug | `tuya` | `switch.piano_room_christmas_tree_socket` (`Seasonal` label; member of `switch.christmas_decor`) |

### Upstairs & Basement

| Area | Device Name | Manufacturer | Model | Integration | Notes |
| --- | --- | --- | --- | --- | --- |
| **Upstairs** | Google Streamer Upstairs | Google | Google TV Streamer | `cast` | Media player |
| **Upstairs** | Upstairs Christmas Tree | TP-Link | `HS103` | `tplink` | Seasonal smart plug (`Seasonal` label; member of `switch.christmas_decor`) |
| **Basement Family Room** | Basement Google Streamer | Google | Google TV Streamer | `cast` | Media player |
| **Basement Family Room** | Basement Tree | Feit Electric (`tuya`) | Smart Indoor Plug | `tuya` | `switch.basement_tree_socket` (`Seasonal` label; member of `switch.christmas_decor`) |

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
| 43" Crystal UHD | Samsung (`U8000F_X22`) | 43" Crystal UHD | `cast` | Samsung TV integration ignored; Cast kept (seen active recently) |

### Mobile Companion Devices (`mobile_app`)

| Device Name | Manufacturer | Model | Notes |
| --- | --- | --- | --- |
| Pixel 11 Pro | Google | Pixel 11 Pro | Active phone (receives Master Bedroom automation notifications) |
| Pixel 9 | Google | Pixel 9 | Companion app |
| Cody’s iPad | Apple | `iPad5,3` | Companion app |
| Lenovo Tablet | Lenovo | `Lenovo TB125FU` | Companion app |

---

## Active Integrations, Helpers & Automations

### Integrations, Helpers & Labels (31 Loaded, 6 Ignored)
- **Device / Hub Integrations:** `lutron_caseta`, `tplink` (×3), `tuya`, `nest` (*Morgan House*), `blink`, `vesync`, `govee_ble`, `samsungtv`, `cast`, `bluetooth`, `thread`, `mobile_app` (×4).
- **Virtual Helpers (UI Config Entries):**
  - `generic_thermostat` — **Master Thermostat** (`climate.master_thermostat`; `min_cycle_duration: 5m`, `max_cycle_duration: 45m`, `cycle_cooldown: 10m`, `keep_alive: 5m`)
  - `min_max` (`mean`) — **Indoor Temperature** (`sensor.indoor_temperature` → average of `sensor.hallway_temperature` & `sensor.master_bedroom_thermometer_temperature`)
  - `group` (`light`) — **Front Porch** (`light.front_porch` → `Porch A–C`)
  - `group` (`light`) — **Back Deck** (`light.back_deck` → `Deck A–E`)
  - `group` (`switch`) — **Christmas Decor** (`switch.christmas_decor` → `Eaves Plugs`, `Upstairs Christmas Tree`, `Master Christmas Tree`, `Basement Tree`, `Piano Room Christmas Tree`)
- **Labels (4):** `Seasonal`, `Exterior Lighting`, `Critical`, `Battery Monitored`.
- **Core / Built-in Services:** `sun`, `go2rtc`, `backup`, `shopping_list`, `met` (Weather), `radio_browser`, `google_translate`, `marketplace`, `analytics`.
- **Ignored Entries (`not_loaded`):** Old Raspberry Pi Bluetooth (`hci1`), `Nathan’s HomePod (HomePod Mini)` (`apple_tv`), `43" Crystal UHD` (`samsungtv`), `Smart Bridge Pro 2` (`homekit_controller`), `Bose LS Ultra Speaker` (`dlna_dmr`), `Bedroom` (`dlna_dmr`).

### Scripts (1 in `home-assistant/scripts.yaml`)
- **Notify Cody** (`script.notify_cody`) — Centralized notification wrapper targeting `notify.mobile_app_pixel_11_pro` (`mode: parallel`).

### Automations (9 in `home-assistant/automations.yaml`)
- **Heat Master Bedroom** — Nightly schedule (`20:30` start @ 66°F only when Cody is `home`, Hallway Nest is in `heat`/`heat_cool`, BLE thermometer is online & `< 67 °F`; `23:00` unconditional hard shutoff of thermostat + plug with quiet skip if inactive; via `script.notify_cody`), currently `on`.
- **Humidify Master Bedroom** — Nightly schedule (`21:00` turn on `humidifier.master_humidifier` in `sleep` mode, `07:30` turn off, via `script.notify_cody`), currently `off`.
- **Master Fireplace BLE-Dropout Failsafe** — Safety shutoff (`on`): if `sensor.master_bedroom_thermometer_temperature` is `unavailable`/`unknown` for 10 min while heating, turns off `climate.master_thermostat` + `switch.master_fireplace` and alerts via `script.notify_cody`.
- **Seasonal Christmas Decor Schedule** — Turns on `switch.christmas_decor` (all 5 seasonal switches) at `sunset`, turns off at `23:00` (`on`).
- **Front Door Courtesy Lighting** — Turns on `light.front_porch` at `100%` for `5 min` on Nest Doorbell motion/person/ring after dark if currently `off` (`on`).
- **Master Humidifier Tank Alert** — Alerts via `script.notify_cody` if `low_water` or `water_tank_lifted` stays `on` for `2 min` (`on`).
- **Master Bedroom Pico Fireplace Toggle** — Pressing middle Favorite (`Stop`) button on Lutron Pico toggles `switch.master_fireplace` (`on`).
- **Low Battery & Stale Backup Watchdog** — Alerts via `script.notify_cody` on `battery.became_low` (`label_id: battery_monitored`), Govee battery `< 20%`, or automatic backup stale `> 36h` at `09:00` daily (`on`).
- **Blink Away Arming Reminder** — Alerts via `script.notify_cody` if Cody is `not_home` for `5 min` while Blink is `disarmed` (`on`).

---

## Inventory Audit Notes & Remaining Follow-Ups

1. **Unavailable devices observed:** All 8 Tuya BR30 bulbs (`Porch A–C`, `Deck A–E`) and the VeSync `Master Humidifier` currently report `unavailable` (powered off at wall switches / unplugged).
2. **Pending interactive HA UI discovery flows:** `synology_dsm` (`NAS-02` `.113`, `NAS-Media` `.126`), `androidtv_remote` (3 Google Streamers), `xbox`, `matter`, and `motionblinds_ble` (`Motionblind D90A`).
3. **Completed hygiene (2026-12-14):** Purged 9 stale Cast ghost entities (`0` dead entities remaining), added `Upstairs`/`Basement` floors and areas, deleted unused `Bedroom` area, bound area climate sensors, and added foundational groups, labels, and `script.notify_cody`.
