<#
.SYNOPSIS
    Installs Tailscale on ContainerHost01 and configures Tailscale Serve HTTPS proxying
    to local Home Assistant (default port 8123).

.EXAMPLE
    .\host\scripts\setup-tailscale.ps1 -DryRun
    .\host\scripts\setup-tailscale.ps1
    .\host\scripts\setup-tailscale.ps1 -Reset
#>
[CmdletBinding()]
param(
    [string]$RemoteHost = $env:SMARTHOME_HOST,
    [string]$RemoteUser = $env:SMARTHOME_USER,
    [int]$SshPort = 22,
    [int]$Port = 8123,
    [switch]$Reset,
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"
$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).ProviderPath
$LocalScript = (Resolve-Path (Join-Path $PSScriptRoot "setup-tailscale.sh")).ProviderPath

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
        }
    }
}

if (-not $RemoteHost -or -not $RemoteUser) {
    throw "Set SMARTHOME_HOST and SMARTHOME_USER in .env or pass -RemoteHost and -RemoteUser."
}

$TargetHost = "${RemoteUser}@${RemoteHost}"
$ActionDesc = if ($Reset) { "tailscale serve reset" } else { "install tailscale, authenticate, and run 'tailscale serve --bg $Port'" }

Write-Host "Target: $TargetHost (SSH port $SshPort)"
Write-Host "Action: $ActionDesc"

if ($DryRun) {
    Write-Host "[DryRun] Would upload $LocalScript and execute with sudo on $TargetHost."
    exit 0
}

$Stamp = Get-Date -Format "yyyyMMddHHmmss"
$RemoteScript = "/tmp/setup-tailscale-${Stamp}.sh"
$Arg = if ($Reset) { "--reset" } else { "$Port" }

Write-Host "==> Uploading setup-tailscale.sh to ${TargetHost}..."
scp -P $SshPort $LocalScript "${TargetHost}:${RemoteScript}"
if ($LASTEXITCODE -ne 0) {
    throw "Failed to upload setup-tailscale.sh via scp."
}

Write-Host "==> Running Tailscale setup on ${TargetHost} (requires sudo)..."
$RemoteCmd = "sed -i 's/\r$//' '${RemoteScript}' && chmod +x '${RemoteScript}' && sudo '${RemoteScript}' '${Arg}'; rc=`$?; rm -f '${RemoteScript}'; exit `$rc"
ssh -t -p $SshPort $TargetHost $RemoteCmd
if ($LASTEXITCODE -ne 0) {
    throw "Tailscale setup failed on ${TargetHost} (exit code $LASTEXITCODE)."
}

if (-not $Reset) {
    Write-Host ""
    Write-Host "Tailscale Serve is configured! Remember to disable key expiry for ContainerHost01"
    Write-Host "in https://login.tailscale.com/admin/machines and push configuration.yaml + restart HA."
}
