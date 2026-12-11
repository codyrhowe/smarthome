---
name: smart-home-change
description: >-
  Gated change-control procedure for modifying Home Assistant configuration,
  Podman Quadlets, MCP servers, or ContainerHost01 scripts. Use whenever the
  user wants to make a tracked infrastructure, container, automation, or
  dashboard change.
---

# Smart Home Gated Change-Control Procedure

Follow these six gates in order for every Smart Home change so production on `ContainerHost01` stays predictable and cleanly reversible.

## Gate 1: Branch First
1. Check current Git status and branch:
   ```powershell
   git status --short
   git branch --show-current
   ```
2. Never edit workspace files on `main`. Start from a clean `main` and create a descriptive branch:
   ```powershell
   git checkout -b feat/<short-slug>   # or fix/<slug> / change/<slug>
   ```

## Gate 2: Pre-Flight Snapshot & Sync
- **If touching Home Assistant YAML or automations:**
  1. Pull live YAML first so UI edits on `ContainerHost01` are not lost:
     ```powershell
     .\host\scripts\pull-ha-config.ps1
     ```
  2. For major HA changes (integrations, bulk automations, dashboards, upgrades), trigger a pre-change backup via `smart-home_home-assistant` (`ha_manage_backup`) or run `host/scripts/backup-host.sh` on `ContainerHost01`.
- **If touching containers / Quadlets:**
  1. Check current running state via `smart-home_podman` (`container_list`).

## Gate 3: Implement & Dry-Run Locally
1. Make edits cleanly on the branch.
2. Validate locally before touching `ContainerHost01`:
   - For Quadlet/MCP deploys: run `-DryRun` (e.g., `.\host\scripts\deploy-quadlets.ps1 -Services <svc> -DryRun` or `.\mcp\<svc>\deploy.ps1 -DryRun`).
   - For HA YAML pushes: run `.\host\scripts\push-ha-config.ps1 -DryRun`.
   - For JSON / PowerShell edits: validate syntax locally.
3. Commit work-in-progress changes to the branch (`git add ... && git commit -m "..."`) so the `.githooks/pre-commit` secret and syntax checks run before deployment.

## Gate 4: Approval Gate (Change Plan)
Before deploying to `ContainerHost01` or calling any **mutating** MCP tool, present a concise Change Plan to the user and wait for explicit approval:
- **Scope & Diff:** Summary of changes (`git diff --stat main...HEAD` or exact MCP actions).
- **Pre-flight Validation:** Results of `-DryRun` / syntax checks / backup status.
- **Verification Plan:** How health will be confirmed post-deploy.
- **Rollback Plan:** Exact command(s) or backup restore step to undo the change (see `smart-home-rollback`).

## Gate 5: Deploy & Verify on `ContainerHost01`
1. Execute the approved deployment script (`push-ha-config.ps1 -CheckConfig`, `deploy-quadlets.ps1`, `deploy.ps1`) or approved MCP calls.
2. If the change was applied via Home Assistant MCP/UI, pull updated YAML back into the branch and commit it:
   ```powershell
   .\host\scripts\pull-ha-config.ps1
   ```
3. Verify live health:
   - **Containers:** `smart-home_podman` → `container_list` (confirm expected containers are `running`).
   - **Home Assistant:** `smart-home_home-assistant` → `ha_get_overview`, `ha_get_logs` (check for new errors), and `ha_get_automation_traces` if testing automations.

## Gate 6: Promote to `main` & Tag Known-Good Release
Only after live verification passes and the user approves promotion:
1. Merge the branch into `main` (prefer `--no-ff` so change history stays grouped and easy to revert):
   ```powershell
   git checkout main
   git merge --no-ff <branch-name>
   ```
2. Tag the verified production state so rollback has an exact anchor:
   ```powershell
   git tag -a prod/YYYY-MM-DD-01 -m "Brief summary of verified change"
   ```
3. Delete the merged local branch (`git branch -d <branch-name>`) and push to remote if configured.
