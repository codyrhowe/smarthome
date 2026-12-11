# ESPHome

**Status:** Planned (not yet deployed)

Provides the ESPHome web dashboard for compiling and OTA-updating ESP32/ESP8266 smart home devices.

## Directory Layout

- [esphome.container](esphome.container) — Podman Quadlet for the ESPHome dashboard (`:6052`).
- [devices/](devices/) — Store device YAML configs here (keep `secrets.yaml` untracked).
