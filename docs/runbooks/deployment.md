# Deployment Runbook (Podman Quadlets on Debian)

## Prerequisites

1. Root `.env` created from [.env.example](../../.env.example) with your Debian host IP, SSH user, and `PODMAN_MODE`.
2. SSH key authentication configured to the Debian host.
3. Host directories created (see [../../host/debian/setup-host.sh](../../host/debian/setup-host.sh)).

## Deploying Quadlet Files from Windows

Preview what will be synced (dry run):

```powershell
.\host\scripts\deploy-quadlets.ps1 -Services home-assistant -IncludeNetworks -DryRun
```

Sync to the Debian host and reload `systemd`:

```powershell
.\host\scripts\deploy-quadlets.ps1 -Services home-assistant -IncludeNetworks
```

## Managing Services on the Debian Host

### Rootful Podman (`/etc/containers/systemd` — Current Setup on `ContainerHost01`)

```bash
sudo systemctl daemon-reload
sudo systemctl restart homeassistant.service
sudo systemctl status homeassistant.service
sudo journalctl -u homeassistant.service -f
```

### Rootless Podman (`~/.config/containers/systemd`)

```bash
# Reload generated Quadlet units after editing/copying files
systemctl --user daemon-reload

# Start, restart, or inspect a service
systemctl --user start homeassistant.service
systemctl --user restart homeassistant.service
systemctl --user status homeassistant.service

# Follow logs
journalctl --user -u homeassistant.service -f
```

## Updating Container Images

For Quadlets with `AutoUpdate=registry`:

```bash
# Dry-run check for available image updates
podman auto-update --dry-run

# Pull updates and restart changed Quadlet services
podman auto-update
```

## Syncing Home Assistant YAML Configuration

Pull UI-edited YAML from `ContainerHost01` before making local edits:

```powershell
.\host\scripts\pull-ha-config.ps1
```

Push local YAML edits back to `ContainerHost01` (automatically creates a `/tmp/ha-yaml-prepush-*.tar.gz` backup on the host and optionally runs Home Assistant's config checker):

```powershell
.\host\scripts\push-ha-config.ps1 -DryRun
.\host\scripts\push-ha-config.ps1 -CheckConfig
```

## Syncing the Existing `homeassistant.service` Quadlet

Home Assistant is already managed by a rootful Quadlet (`homeassistant.service`) on `ContainerHost01`:

1. Check the live unit file on the host and compare it against [../../services/home-assistant/homeassistant.container](../../services/home-assistant/homeassistant.container):
   ```bash
   sudo cat /etc/containers/systemd/homeassistant.container
   ```
2. Copy any custom `[Unit]` or `[Service]` options from the host file into [../../services/home-assistant/homeassistant.container](../../services/home-assistant/homeassistant.container) so this workspace is the source of truth.
3. Deploy updates with `.\host\scripts\deploy-quadlets.ps1 -Services home-assistant`, then run `sudo systemctl restart homeassistant.service`.
