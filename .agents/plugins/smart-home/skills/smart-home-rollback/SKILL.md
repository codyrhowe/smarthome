---
name: smart-home-rollback
description: >-
  Deterministic rollback procedures for reverting Home Assistant YAML, Podman
  Quadlet services, container images, or live Home Assistant state on
  ContainerHost01 to a last-known-good Git commit, prod/* tag, or backup.
---

# Smart Home Rollback Playbook

Use this skill whenever a deployed change causes errors, broken automations, or container instability on `ContainerHost01`.

## Step 1: Identify the Last-Known-Good Target
List recent commits and verified `prod/*` tags:
```powershell
git tag -l "prod/*" --sort=-creatordate | Select-Object -First 10
git log --oneline -n 10 main
```
Pick the target `<good-ref>` (a `prod/*` tag or commit hash) and confirm the rollback plan with the user before mutating `ContainerHost01`.

## Step 2: Roll Back by Layer

### A. Home Assistant YAML Rollback
1. **Fastest emergency restore (on `ContainerHost01`):**
   Every `push-ha-config.ps1` run saves a timestamped pre-push archive at `/tmp/ha-yaml-prepush-<timestamp>.tar.gz`:
   ```bash
   ls -lt /tmp/ha-yaml-prepush-*.tar.gz
   sudo tar -xzf /tmp/ha-yaml-prepush-<timestamp>.tar.gz -C /srv/containers/homeassistant/config
   sudo podman exec homeassistant python -m homeassistant --script check_config -c /config
   sudo systemctl restart homeassistant.service
   ```
2. **Git-backed restore (from Windows workspace):**
   Create a revert branch (`git checkout -b fix/rollback-<slug>`), restore `home-assistant/` from `<good-ref>`, and push with config validation:
   ```powershell
   git checkout <good-ref> -- home-assistant/
   .\host\scripts\push-ha-config.ps1 -CheckConfig
   ```
   Then reload YAML or restart `homeassistant.service`.

### B. Podman Quadlet Service Rollback
1. Create a rollback branch (`git checkout -b fix/rollback-<service>`).
2. Restore the service directory from `<good-ref>`:
   ```powershell
   git checkout <good-ref> -- services/<service>/   # or mcp/<service>/
   ```
3. Redeploy the Quadlet (`deploy-quadlets.ps1 -Services <service>` or `.\mcp\<service>\deploy.ps1 -SkipBuild`) and restart `<service>.service`.
4. If a container image update broke the service, pin the previous known-good image tag or digest in the `.container` file (or rebuild `podman-mcp` with `-Version <prev-tag>`).

### C. Home Assistant UI / `.storage` / Integration State Rollback
Changes stored in `.storage/` (UI dashboards, helpers, device/entity registry, integrations) are not in YAML:
1. List available Home Assistant backups via `smart-home_home-assistant` (`ha_manage_backup`) or check `/srv/containers/backups/` on `ContainerHost01`.
2. Restore the pre-change backup and verify Home Assistant starts cleanly.

## Step 3: Post-Rollback Verification & Git Alignment
1. Verify containers are `running` via `smart-home_podman` (`container_list`).
2. Verify Home Assistant health and logs via `smart-home_home-assistant` (`ha_get_overview`, `ha_get_logs`).
3. Commit the revert (`git revert <bad-commit>` or the rollback branch) and merge into `main` so `main` once again matches production on `ContainerHost01`.
