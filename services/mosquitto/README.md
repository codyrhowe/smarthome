# Mosquitto MQTT Broker

**Status:** Planned (not yet deployed)

Provides a lightweight MQTT broker for Zigbee2MQTT, ESPHome, Tasmota, and custom IoT devices.

## Pre-Deployment Checklist

1. Copy [config/mosquitto.conf](config/mosquitto.conf) to `/srv/containers/mosquitto/config/mosquitto.conf` on `ContainerHost01`.
2. Create an MQTT password file inside the container or on the host (do not leave `allow_anonymous true` enabled beyond initial local testing):
   ```bash
   podman exec -it mosquitto mosquitto_passwd -c /mosquitto/config/passwd <mqtt_user>
   ```
3. Deploy `smarthome.network` and `mosquitto.container`, then start `mosquitto.service`.
4. Add the **MQTT** integration in Home Assistant pointing to the Debian host IP on port `1883`.
