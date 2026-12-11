# Home Assistant Configuration

Source-controlled configuration assets for the Home Assistant container (`/srv/containers/homeassistant/config` on `ContainerHost01`).

## Current Tracked Layout

- [configuration.yaml](configuration.yaml) — Live entry point (`default_config`, `frontend.themes`, `automations.yaml`, `scripts.yaml`, `scenes.yaml`).
- [automations.yaml](automations.yaml) — UI-managed automations (currently: *Heat Master Bedroom* and *Humidify Master Bedroom*).
- [scripts.yaml](scripts.yaml) & [scenes.yaml](scenes.yaml) — UI-managed scripts and scenes.
- [blueprints/](blueprints/) — Automation and script blueprints (currently contains HA built-in blueprints).
- [themes/](themes/) — Frontend themes directory (`!include_dir_merge_named themes`).
- [secrets.yaml.example](secrets.yaml.example) — Template for sensitive values (real `secrets.yaml` is gitignored and excluded from pull/push scripts by default).

## Optional Modular Folders (Ready When Needed)

Keep `automations.yaml`, `scripts.yaml`, and `scenes.yaml` intact for the Home Assistant UI editor. When you want to add Git-managed YAML alongside UI-managed items, add labeled includes to [configuration.yaml](configuration.yaml):

```yaml
homeassistant:
  packages: !include_dir_named packages

# Keep the unlabeled keys pointing to root files so the Home Assistant UI editor keeps working
automation: !include automations.yaml
script: !include scripts.yaml
scene: !include scenes.yaml

# Labeled keys load additional YAML-managed files from subdirectories (read-only in HA UI)
automation yaml: !include_dir_merge_list automations
script yaml: !include_dir_named scripts
template: !include_dir_merge_list templates
```

Prepared folders: `packages/`, `automations/`, `scripts/`, `templates/`, and `dashboards/`.

## Syncing with `ContainerHost01`

Runtime state (`.storage/`, `home-assistant_v2.db`, logs) is excluded via `.gitignore`.

```powershell
# Pull latest YAML changes (including UI edits made in Home Assistant)
.\host\scripts\pull-ha-config.ps1 -DryRun
.\host\scripts\pull-ha-config.ps1

# Push local YAML edits back to ContainerHost01 and run HA's config checker
.\host\scripts\push-ha-config.ps1 -DryRun
.\host\scripts\push-ha-config.ps1 -CheckConfig

# Push without overwriting UI-managed automations.yaml / scripts.yaml / scenes.yaml
.\host\scripts\push-ha-config.ps1 -SkipUiFiles -CheckConfig
```
