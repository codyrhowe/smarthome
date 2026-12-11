#!/usr/bin/env bash
# Syncs selected Podman Quadlet unit files to the Debian host and reloads systemd.
# Usage: ./host/scripts/deploy-quadlets.sh home-assistant [other-service ...]
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"

if [[ -f "${REPO_ROOT}/.env" ]]; then
  # shellcheck disable=SC1091
  source "${REPO_ROOT}/.env"
fi

REMOTE_HOST="${SMARTHOME_HOST:?Set SMARTHOME_HOST in .env}"
REMOTE_USER="${SMARTHOME_USER:?Set SMARTHOME_USER in .env}"
SSH_PORT="${SMARTHOME_SSH_PORT:-22}"
PODMAN_MODE="${PODMAN_MODE:-rootful}"

if [[ $# -eq 0 ]]; then
  echo "Usage: $0 <service-name> [service-name ...]"
  exit 1
fi

if [[ "${PODMAN_MODE}" == "rootless" ]]; then
  TARGET_DIR="~/.config/containers/systemd"
else
  TARGET_DIR="/etc/containers/systemd"
fi

for svc in "$@"; do
  for base in "${REPO_ROOT}/services/${svc}" "${REPO_ROOT}/mcp/${svc}"; do
    if [[ -d "${base}" ]]; then
      for f in "${base}"/*.{container,network,volume,pod,kube}; do
        [[ -e "$f" ]] || continue
        fname="$(basename "$f")"
        echo "==> Deploying ${fname} to ${REMOTE_USER}@${REMOTE_HOST}:${TARGET_DIR}"
        if [[ "${PODMAN_MODE}" == "rootless" ]]; then
          scp -P "${SSH_PORT}" "$f" "${REMOTE_USER}@${REMOTE_HOST}:${TARGET_DIR}/${fname}"
        else
          scp -P "${SSH_PORT}" "$f" "${REMOTE_USER}@${REMOTE_HOST}:/tmp/${fname}"
          ssh -p "${SSH_PORT}" "${REMOTE_USER}@${REMOTE_HOST}" \
            "sudo mv /tmp/${fname} ${TARGET_DIR}/${fname} && sudo chown root:root ${TARGET_DIR}/${fname}"
        fi
      done
    fi
  done
done

echo "==> Reloading systemd daemon..."
if [[ "${PODMAN_MODE}" == "rootless" ]]; then
  ssh -p "${SSH_PORT}" "${REMOTE_USER}@${REMOTE_HOST}" "systemctl --user daemon-reload"
else
  ssh -p "${SSH_PORT}" "${REMOTE_USER}@${REMOTE_HOST}" "sudo systemctl daemon-reload"
fi
echo "==> Done."
