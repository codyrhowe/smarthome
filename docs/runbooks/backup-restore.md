# Backup & Restore Runbook

## What Must Be Backed Up

1. **Home Assistant `/config` directory** (including `.storage/`, YAML files, `secrets.yaml`, and database — or native Home Assistant backups).
2. **Companion service data** (Mosquitto password file, Zigbee2MQTT `coordinator_backup.json` & `database.db`, Matter Server credentials, ESPHome device configs).
3. **Host-only `.env` files & Podman secrets** (not stored in Git).
4. **This Git workspace** (Quadlets, modular configs, scripts, docs).

## Running a Manual Backup on Debian

Run [../../host/scripts/backup-host.sh](../../host/scripts/backup-host.sh) on the Debian host:

```bash
HOST_DATA_DIR=/srv/containers ./backup-host.sh
```

> Tip: Also configure Home Assistant's built-in **Settings -> System -> Backups** schedule with encryption and an off-host target (NAS / cloud / Samba share).

## Restore Checklist

1. Bootstrap a fresh Debian host using [../../host/debian/setup-host.sh](../../host/debian/setup-host.sh).
2. Restore the latest archive into `/srv/containers`.
3. Restore host-only `.env` files and recreate any Podman secrets (`podman secret create ...`).
4. Deploy Quadlet files from this workspace via [../../host/scripts/deploy-quadlets.ps1](../../host/scripts/deploy-quadlets.ps1).
5. Start services and verify logs via `journalctl`.
