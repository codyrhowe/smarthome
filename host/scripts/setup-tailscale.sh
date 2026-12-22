#!/usr/bin/env bash
set -euo pipefail

# Idempotent Tailscale installation and Tailscale Serve configuration for Home Assistant
# on ContainerHost01 (Debian amd64, rootful Podman with Home Assistant on Network=host).
#
# Usage:
#   sudo ./setup-tailscale.sh [port]       # Default port: 8123
#   sudo ./setup-tailscale.sh --reset      # Remove Tailscale Serve proxy config

PORT="${1:-8123}"

if [[ "${PORT}" == "--reset" ]]; then
  echo "==> Resetting Tailscale Serve configuration..."
  tailscale serve reset
  tailscale serve status || true
  exit 0
fi

if ! command -v tailscale >/dev/null 2>&1; then
  echo "==> Installing prerequisites (curl, ca-certificates, gnupg)..."
  apt-get update
  apt-get install -y --no-install-recommends curl ca-certificates gnupg

  echo "==> Installing Tailscale via official Debian repository..."
  curl -fsSL https://tailscale.com/install.sh | sh
else
  echo "==> Tailscale is already installed ($(tailscale version | head -n 1))."
fi

echo "==> Ensuring tailscaled.service is enabled and running..."
systemctl enable --now tailscaled

if ! tailscale status >/dev/null 2>&1; then
  echo "==> Authenticating ContainerHost01 with your Tailnet..."
  echo "    Open the login link below in your browser to authorize this host."
  tailscale up --accept-dns=false
else
  echo "==> Tailscale is already connected."
fi

echo "==> Keeping host /etc/resolv.conf intact for Podman containers (--accept-dns=false)..."
tailscale set --accept-dns=false

echo "==> Configuring Tailscale Serve HTTPS proxy -> http://127.0.0.1:${PORT}..."
tailscale serve --bg "${PORT}"

echo ""
echo "=== Tailscale Serve Status ==="
tailscale serve status
