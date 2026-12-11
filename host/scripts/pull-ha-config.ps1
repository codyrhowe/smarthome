<#
.SYNOPSIS
    Pulls Home Assistant YAML configuration files from ContainerHost01 into home-assistant/.
    Excludes runtime state (.storage, SQLite DBs, logs, caches) and excludes secrets.yaml by default.

.EXAMPLE
    .\host\scripts\pull-ha-config.ps1 -DryRun
    .\host\scripts\pull-ha-config.ps1 -RemoteHost 192.168.1.50 -RemoteUser myuser
    .\host\scripts\pull-ha-config.ps1 -UseSudo
#>
[CmdletBinding()]
param(
    [string]$RemoteHost = $env:SMARTHOME_HOST,
    [string]$RemoteUser = $env:SMARTHOME_USER,
    [int]$SshPort = 22,
    [string]$RemoteConfigDir = "",
    [switch]$IncludeSecrets,
    [switch]$UseSudo,
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"
$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).ProviderPath
$LocalTarget = Join-Path $RepoRoot "home-assistant"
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

$TargetHost = "${RemoteUser}@${RemoteHost}"
$SudoPrefix = if ($UseSudo) { "sudo " } else { "" }

# Find YAML files while skipping HA runtime state, custom_components caches, and secrets.yaml (unless opted in)
$SecretsFilter = if ($IncludeSecrets) { "" } else { "-not -name 'secrets.yaml'" }
$FindBase = "${SudoPrefix}find '${RemoteConfigDir}' " +
    "-maxdepth 4 " +
    "\( -name '.storage' -o -name '.cloud' -o -name 'deps' -o -name 'tts' -o -name '__pycache__' -o -name 'custom_components' -o -name 'www' \) -prune -o " +
    "-type f \( -name '*.yaml' -o -name '*.yml' \) ${SecretsFilter}"
$FindListCmd = "${FindBase} -printf '%P\n'"
$FindNullCmd = "${FindBase} -printf '%P\0'"

Write-Host "Inspecting YAML files on ${TargetHost}:${RemoteConfigDir}..."
$FileList = ssh -p $SshPort $TargetHost $FindListCmd
if ($LASTEXITCODE -ne 0) {
    throw "Failed to list files on ${TargetHost}. If permission was denied, retry with -UseSudo."
}

$Files = @($FileList | Where-Object { $_ -and $_.Trim().Length -gt 0 })
if ($Files.Count -eq 0) {
    Write-Warning "No YAML files found in ${RemoteConfigDir}."
    exit 0
}

Write-Host "Found $($Files.Count) YAML file(s):"
$Files | Sort-Object | ForEach-Object { Write-Host "  - $_" }

if ($DryRun) {
    Write-Host "[DryRun] No files were downloaded."
    exit 0
}

$Stamp = Get-Date -Format "yyyyMMddHHmmss"
$RemoteArchive = "/tmp/ha-yaml-pull-${Stamp}.tar.gz"
$LocalArchive = Join-Path $env:TEMP "ha-yaml-pull-${Stamp}.tar.gz"

try {
    $TarCmd = "${FindNullCmd} | ${SudoPrefix}tar --null -czf '${RemoteArchive}' -C '${RemoteConfigDir}' -T - && ${SudoPrefix}chmod 644 '${RemoteArchive}'"
    Write-Host "Packaging YAML files on ${TargetHost}..."
    ssh -p $SshPort $TargetHost $TarCmd
    if ($LASTEXITCODE -ne 0) {
        throw "Failed to archive YAML files on ${TargetHost}."
    }

    Write-Host "Downloading archive to ${LocalTarget}..."
    scp -P $SshPort "${TargetHost}:${RemoteArchive}" $LocalArchive
    if ($LASTEXITCODE -ne 0) {
        throw "Failed to download archive via scp."
    }

    tar -xzf $LocalArchive -C $LocalTarget
    if ($LASTEXITCODE -ne 0) {
        throw "Failed to extract archive into ${LocalTarget}."
    }

    Write-Host "Successfully pulled $($Files.Count) YAML file(s) into ${LocalTarget}."
}
finally {
    if (Test-Path $LocalArchive) {
        Remove-Item $LocalArchive -Force -ErrorAction SilentlyContinue
    }
    ssh -p $SshPort $TargetHost "${SudoPrefix}rm -f '${RemoteArchive}'" 2>$null | Out-Null
}
