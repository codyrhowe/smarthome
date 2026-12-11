#!/usr/bin/env bash
# Skeleton Backup Script — run on the Debian host (manually or via systemd timer)
set -euo pipefail

DATA_DIR="${HOST_DATA_DIR:-/srv/containers}"
BACKUP_DIR="${DATA_DIR}/backups"
TIMESTAMP="$(date +%Y%m%d-%H%M%S)"
ARCHIVE="${BACKUP_DIR}/smarthome-backup-${TIMESTAMP}.tar.gz"
RETENTION_DAYS="${BACKUP_RETENTION_DAYS:-14}"

mkdir -p "${BACKUP_DIR}"

echo "==> Creating backup archive: ${ARCHIVE}"
tar -czf "${ARCHIVE}" \
  --exclude="${DATA_DIR}/backups" \
  --exclude="*/home-assistant_v2.db-wal" \
  --exclude="*/home-assistant_v2.db-shm" \
  --exclude="*/.esphome" \
  -C "${DATA_DIR}" .

echo "==> Pruning backups older than ${RETENTION_DAYS} days..."
find "${BACKUP_DIR}" -maxdepth 1 -name "smarthome-backup-*.tar.gz" -mtime +"${RETENTION_DAYS}" -delete

echo "==> Backup complete: ${ARCHIVE}"
# TODO: Add off-host sync (e.g. rsync to NAS, restic, or rclone)
