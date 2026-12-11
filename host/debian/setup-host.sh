#!/usr/bin/env bash
# Skeleton Debian Host Bootstrap Script for Smart Home (Podman + Quadlets)
# Review and customize before running on the Debian host.
set -euo pipefail

DATA_DIR="${HOST_DATA_DIR:-/srv/containers}"
SERVICE_USER="${SMARTHOME_USER:-$USER}"
PODMAN_MODE="${PODMAN_MODE:-rootful}"

echo "==> Installing base packages and Podman (requires sudo)..."
sudo apt-get update
sudo apt-get install -y \
  podman \
  uidmap \
  slirp4netns \
  fuse-overlayfs \
  dbus-user-session \
  curl \
  jq \
  rsync

echo "==> Podman version:"
podman --version

echo "==> Creating persistent data directories under ${DATA_DIR}..."
sudo mkdir -p \
  "${DATA_DIR}/homeassistant/config" \
  "${DATA_DIR}/mosquitto/config" \
  "${DATA_DIR}/mosquitto/data" \
  "${DATA_DIR}/mosquitto/log" \
  "${DATA_DIR}/zigbee2mqtt/data" \
  "${DATA_DIR}/matter-server/data" \
  "${DATA_DIR}/esphome/config" \
  "${DATA_DIR}/mcp/home-assistant-mcp" \
  "${DATA_DIR}/mcp/podman-mcp" \
  "${DATA_DIR}/backups"

if [[ "${PODMAN_MODE}" == "rootless" ]]; then
  echo "==> Configuring rootless Podman for user ${SERVICE_USER}..."
  sudo chown -R "${SERVICE_USER}:${SERVICE_USER}" "${DATA_DIR}"
  mkdir -p "${HOME}/.config/containers/systemd"

  # Allow rootless user systemd services to start at boot and persist after logout
  sudo loginctl enable-linger "${SERVICE_USER}"

  # Enable Podman API socket (needed for Podman MCP / remote Podman CLI)
  systemctl --user enable --now podman.socket

  # Optional: Enable automatic container updates for Quadlets with AutoUpdate=registry
  # systemctl --user enable --now podman-auto-update.timer
else
  echo "==> Configuring rootful Podman..."
  sudo mkdir -p /etc/containers/systemd
  sudo systemctl enable --now podman.socket
  # sudo systemctl enable --now podman-auto-update.timer
fi

echo "==> Optional: Add ${SERVICE_USER} to dialout group for USB Zigbee/Z-Wave dongles:"
echo "    sudo usermod -aG dialout ${SERVICE_USER}"

echo "==> Host bootstrap complete."
