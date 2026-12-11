# Debian Host Provisioning & Operations

Everything required to bootstrap, configure, deploy to, and back up the Debian server running Podman.

## Contents

- [debian/setup-host.sh](debian/setup-host.sh) — Idempotent host bootstrap skeleton (Podman packages, user lingering, data directories, Podman socket & auto-update timers).
- [debian/udev/99-smart-home-usb.rules.example](debian/udev/99-smart-home-usb.rules.example) — Persistent `/dev/` symlinks for Zigbee, Z-Wave, or Thread USB coordinators.
- [podman/containers.conf.example](podman/containers.conf.example) — Reference Podman runtime configuration (`~/.config/containers/containers.conf` or `/etc/containers/containers.conf`).
- [podman/registries.conf.example](podman/registries.conf.example) — Default search registries (`docker.io`, `ghcr.io`, `quay.io`).
- [scripts/deploy-quadlets.ps1](scripts/deploy-quadlets.ps1) — PowerShell helper to sync Quadlet files from Windows to Debian and reload systemd.
- [scripts/deploy-quadlets.sh](scripts/deploy-quadlets.sh) — Bash equivalent for Linux/macOS/WSL.
- [scripts/pull-ha-config.ps1](scripts/pull-ha-config.ps1) — PowerShell helper to pull Home Assistant YAML configs from `ContainerHost01` into `home-assistant/` without runtime state or secrets.
- [scripts/push-ha-config.ps1](scripts/push-ha-config.ps1) — PowerShell helper to push Home Assistant YAML configs to `ContainerHost01` with a pre-push backup and optional config validation (`-CheckConfig`).
- [scripts/backup-host.sh](scripts/backup-host.sh) — Skeleton backup script to run on the Debian host via systemd timer or cron.

## Rootless vs. Rootful Podman

| Aspect | Rootless (`~/.config/containers/systemd`) | Rootful (`/etc/containers/systemd`) |
| --- | --- | --- |
| Security | Stronger host isolation (recommended default) | Full root privileges on host |
| Systemd scope | `systemctl --user ...` (requires `loginctl enable-linger`) | `sudo systemctl ...` |
| Host networking / mDNS / BLE | Works with `Network=host`; USB/BLE requires group permissions (`dialout`, `bluetooth`) | Direct hardware & privileged port access |
| Podman socket | `/run/user/<uid>/podman/podman.sock` | `/run/podman/podman.sock` |

> Adjust `PODMAN_MODE` in your root `.env` file to match how Home Assistant is currently deployed on your Debian host.
