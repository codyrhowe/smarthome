# Zigbee2MQTT

**Status:** Planned (not yet deployed)

Bridges Zigbee devices to Home Assistant via the Mosquitto MQTT broker.

## Pre-Deployment Checklist

1. Ensure [Mosquitto](../mosquitto/) is running and an MQTT user exists.
2. Configure a persistent udev symlink (e.g. `/dev/zigbee-coordinator`) using [../../host/debian/udev/99-smart-home-usb.rules.example](../../host/debian/udev/99-smart-home-usb.rules.example), or use a PoE/network coordinator (`tcp://ip:port`).
3. Copy [config/configuration.yaml.example](config/configuration.yaml.example) to `/srv/containers/zigbee2mqtt/data/configuration.yaml` on `ContainerHost01` and fill in MQTT credentials and adapter settings.
4. Uncomment `AddDevice=` in [zigbee2mqtt.container](zigbee2mqtt.container) if using a local USB coordinator.
5. Deploy `zigbee2mqtt.container` and start `zigbee2mqtt.service`.
