# Smart Home Workspace Rules

## Environment & Architecture
- **Host:** `ContainerHost01` (Debian `amd64`, **rootful** Podman with systemd Quadlets in `/etc/containers/systemd/`).
- **Host Data Root:** `/srv/containers/` (Home Assistant config is at `/srv/containers/homeassistant/config`).
- **Home Assistant Layout:** Hybrid — keep root `automations.yaml`, `scripts.yaml`, and `scenes.yaml` intact for the HA UI editor (unlabeled keys in `configuration.yaml`); place hand-written YAML in `packages/`, `automations/`, `scripts/`, or `templates/` using labeled includes.
- **Podman Quadlets:** Rootful services use `WantedBy=multi-user.target`. Keep `PodmanArgs=--interactive` in `mcp/podman-mcp/podman-mcp.container` so `manusa/podman-mcp-server` stays running in HTTP mode.
- **Secrets Hygiene:** Never commit `.env`, `secrets.yaml`, or `.agents/plugins/smart-home/mcp_config.json` (update `*.example` templates instead).

## Change Control & Rollback Policy
- **Branch-only edits:** Never edit workspace files or commit directly on `main`. Always create a descriptive branch first (`feat/<topic>`, `fix/<topic>`, or `change/<topic>`).
- **Gated production changes:** Before deploying Quadlets, pushing Home Assistant YAML, or invoking any **mutating** MCP tool (`ha_config_set_*`, `ha_call_service`, `ha_restart`, `container_stop`, etc.), present a concise **Change Plan** covering:
  1. Scope / `git diff` (and `-DryRun` output when applicable)
  2. Post-change verification checks
  3. Exact rollback procedure
  Wait for explicit user approval before applying to `ContainerHost01`.
- **Keep Git in sync with live state:** Whenever an approved change is made via Home Assistant UI or MCP, pull the resulting YAML (`.\host\scripts\pull-ha-config.ps1`) and commit it to the branch before merging to `main`.
- **Verify before merging:** Only merge a branch into `main` after the change is verified healthy on `ContainerHost01`, then tag verified production checkpoints (`prod/YYYY-MM-DD-NN`) for clean rollback.
- **Follow the bundled skills:** Use `smart-home-change` for any infrastructure or Home Assistant modification, and `smart-home-rollback` if a change must be reverted.
