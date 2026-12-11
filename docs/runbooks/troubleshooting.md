# Troubleshooting Runbook

## Validating Podman Quadlets

If a `.container` or `.network` file doesn't show up after `daemon-reload`, run the Quadlet generator in dry-run mode to see syntax errors immediately:

```bash
# Rootless
/usr/libexec/podman/quadlet -dryrun -user

# Rootful
sudo /usr/libexec/podman/quadlet -dryrun
```

*(On some Debian releases the binary is located at `/usr/lib/systemd/system-generators/podman-system-generator`.)*

## Inspecting Logs & Container State

```bash
# List running and stopped containers
sudo podman ps -a

# Inspect systemd unit status & logs
sudo systemctl status homeassistant.service
sudo journalctl -u homeassistant.service -n 100 --no-pager

# Check container logs directly
sudo podman logs --tail 100 homeassistant
```

## Rootless Podman Common Issues

- **Containers stop when you log out of SSH**: Enable lingering for your user:
  ```bash
  sudo loginctl enable-linger "$USER"
  ```
- **USB dongle permission denied (`/dev/ttyUSB0` or `/dev/zigbee-coordinator`)**:
  - Ensure your user is in the `dialout` group (`sudo usermod -aG dialout "$USER"`), then re-login.
  - Verify udev rule permissions (`ls -l /dev/zigbee-coordinator`).
- **Bind mount permission errors**:
  - Remember rootless Podman maps container root (`UID 0`) to your host user UID, while non-root container UIDs map to subordinate UIDs (`/etc/subuid`). Check with `podman unshare ls -ln /srv/containers/...`.

## Podman Socket & MCP Connectivity

Verify `podman.socket` is active before starting Podman MCP:

```bash
# Rootless
systemctl --user status podman.socket
curl --unix-socket "/run/user/$(id -u)/podman/podman.sock" http://d/v4.0.0/libpod/_ping

# Rootful
sudo systemctl status podman.socket
sudo curl --unix-socket /run/podman/podman.sock http://d/v4.0.0/libpod/_ping
```

Test an SSH tunnel from Windows to a localhost-bound MCP server on Debian:

```powershell
ssh -N -L 8086:127.0.0.1:8086 -L 8087:127.0.0.1:8087 <user>@<debian-host>
```
