<#
.SYNOPSIS
    Pushes tracked Home Assistant YAML files from home-assistant/ to ContainerHost01.
    Skips secrets.yaml, *.example, README.md, and .gitkeep. Takes a pre-push backup on the host.

.EXAMPLE
    .\host\scripts\push-ha-config.ps1 -DryRun
    .\host\scripts\push-ha-config.ps1 -CheckConfig
    .\host\scripts\push-ha-config.ps1 -SkipUiFiles -CheckConfig
#>
[CmdletBinding()]
param(
    [string]$RemoteHost = $env:SMARTHOME_HOST,
    [string]$RemoteUser = $env:SMARTHOME_USER,
    [int]$SshPort = 22,
    [string]$RemoteConfigDir = "",
    [switch]$SkipUiFiles,
    [switch]$CheckConfig,
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"
$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).ProviderPath
$LocalSource = (Resolve-Path (Join-Path $RepoRoot "home-assistant")).ProviderPath
$HostDataDir = "/srv/containers"

# Load .env from workspace root if values were not supplied
$EnvFile = Join-Path $RepoRoot ".env"
if (Test-Path $EnvFile) {
    Get-Content $EnvFile | ForEach-Object {
        if ($_ -match '^\s*([^#][^=]+?)\s*=\s*(.*)\s*$') {
            $key = $matches[1].Trim()
            $val = $matches[2].Trim().Trim('"', "'")
            if ($key -eq "SMARTHOME_HOST" -and -not $RemoteHost) { $RemoteHost = $val }
            if ($key -eq "SMARTHOME_USER" -and -not $RemoteUser) { $RemoteUser = $val }
            if ($key -eq "SMARTHOME_SSH_PORT" -and -not $PSBoundParameters.ContainsKey("SshPort")) { $SshPort = [int]$val }
            if ($key -eq "HOST_DATA_DIR" -and $val) { $HostDataDir = $val }
        }
    }
}

if (-not $RemoteConfigDir) {
    $RemoteConfigDir = "${HostDataDir}/homeassistant/config"
}

if (-not $RemoteHost -or -not $RemoteUser) {
    throw "Set SMARTHOME_HOST and SMARTHOME_USER in .env or pass -RemoteHost and -RemoteUser."
}

$UiManaged = @("automations.yaml", "scripts.yaml", "scenes.yaml")
$Prefix = $LocalSource.TrimEnd("\") + "\"

$RelativeFiles = Get-ChildItem -Path $LocalSource -Recurse -File |
    Where-Object {
        ($_.Extension -in ".yaml", ".yml") -and
        ($_.Name -ne "secrets.yaml") -and
        (-not $_.Name.EndsWith(".example"))
    } |
    ForEach-Object {
        $_.FullName.Substring($Prefix.Length).Replace("\", "/")
    } |
    Where-Object {
        if ($SkipUiFiles -and ($_ -in $UiManaged)) { $false } else { $true }
    } |
    Sort-Object

if (-not $RelativeFiles -or $RelativeFiles.Count -eq 0) {
    Write-Warning "No Home Assistant YAML files found to push."
    exit 0
}

$TargetHost = "${RemoteUser}@${RemoteHost}"
Write-Host "Target: ${TargetHost}:${RemoteConfigDir}"
Write-Host "YAML files to push ($($RelativeFiles.Count)):"
$RelativeFiles | ForEach-Object { Write-Host "  - $_" }

if ($DryRun) {
    Write-Host "[DryRun] No files were uploaded."
    exit 0
}

$Stamp = Get-Date -Format "yyyyMMddHHmmss"
$LocalArchive = Join-Path $env:TEMP "ha-yaml-push-${Stamp}.tar.gz"
$RemoteArchive = "/tmp/ha-yaml-push-${Stamp}.tar.gz"
$RemoteBackup = "/tmp/ha-yaml-prepush-${Stamp}.tar.gz"

try {
    Write-Host "Creating local archive..."
    Push-Location $LocalSource
    try {
        & tar -czf $LocalArchive -- @RelativeFiles
        if ($LASTEXITCODE -ne 0) {
            throw "Failed to create local tar archive."
        }
    }
    finally {
        Pop-Location
    }

    Write-Host "Uploading archive to ${TargetHost}..."
    scp -P $SshPort $LocalArchive "${TargetHost}:${RemoteArchive}"
    if ($LASTEXITCODE -ne 0) {
        throw "Failed to upload archive via scp."
    }

    Write-Host "Backing up existing remote YAML and extracting new files (requires sudo)..."
    $RemoteCmd = "sudo tar -czf '${RemoteBackup}' -C '${RemoteConfigDir}' --ignore-failed-read configuration.yaml automations.yaml scripts.yaml scenes.yaml blueprints packages themes 2>/dev/null || true; " +
        "sudo tar -xzf '${RemoteArchive}' -C '${RemoteConfigDir}' && sudo rm -f '${RemoteArchive}'"
    ssh -t -p $SshPort $TargetHost $RemoteCmd
    if ($LASTEXITCODE -ne 0) {
        throw "Failed to extract YAML archive on ${TargetHost}."
    }

    Write-Host "Pushed $($RelativeFiles.Count) YAML file(s). Pre-push backup saved at ${RemoteBackup} on ${RemoteHost}."

    if ($CheckConfig) {
        Write-Host "Running Home Assistant configuration check inside container..."
        ssh -t -p $SshPort $TargetHost "sudo podman exec homeassistant python -m homeassistant --script check_config -c /config"
    } else {
        Write-Host "Next: validate config in Home Assistant (Developer Tools -> Check configuration) and reload YAML or restart homeassistant.service."
    }
}
finally {
    if (Test-Path $LocalArchive) {
        Remove-Item $LocalArchive -Force -ErrorAction SilentlyContinue
    }
}
