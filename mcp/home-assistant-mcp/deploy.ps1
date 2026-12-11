<#
.SYNOPSIS
    Deploys homeassistant-ai/ha-mcp as a rootful Podman Quadlet on ContainerHost01.
    Reads HA_URL and HA_TOKEN from root .env, installs /srv/containers/mcp/home-assistant-mcp/.env (0600),
    installs smarthome.network + ha-mcp-data.volume + home-assistant-mcp.container, and starts home-assistant-mcp.service.

.EXAMPLE
    .\mcp\home-assistant-mcp\deploy.ps1 -DryRun
    .\mcp\home-assistant-mcp\deploy.ps1
    .\mcp\home-assistant-mcp\deploy.ps1 -SkipEnvUpload
#>
[CmdletBinding()]
param(
    [string]$RemoteHost = $env:SMARTHOME_HOST,
    [string]$RemoteUser = $env:SMARTHOME_USER,
    [int]$SshPort = 22,
    [string]$HaUrl = $env:HA_URL,
    [string]$HaToken = $env:HA_TOKEN,
    [string]$SecretPath = "/mcp",
    [switch]$SkipEnvUpload,
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"
$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).ProviderPath
$QuadletFile = Join-Path $PSScriptRoot "home-assistant-mcp.container"
$VolumeFile = Join-Path $PSScriptRoot "ha-mcp-data.volume"
$NetworkFile = Join-Path $RepoRoot "services\networks\smarthome.network"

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
            if ($key -eq "HA_URL" -and -not $HaUrl) { $HaUrl = $val }
            if ($key -eq "HA_TOKEN" -and -not $HaToken) { $HaToken = $val }
            if ($key -eq "HA_MCP_SECRET_PATH" -and -not $PSBoundParameters.ContainsKey("SecretPath") -and $val) { $SecretPath = $val }
        }
    }
}

if (-not $RemoteHost -or -not $RemoteUser) {
    throw "Set SMARTHOME_HOST and SMARTHOME_USER in .env or pass -RemoteHost and -RemoteUser."
}

if (-not $SkipEnvUpload) {
    if (-not $HaUrl -or $HaUrl -match 'xxx') {
        throw "Set a valid HA_URL in .env (e.g. http://192.168.1.xxx:8123) or pass -HaUrl."
    }
    if (-not $HaToken -or $HaToken -match 'replace-') {
        throw "Set a valid Home Assistant Long-Lived Access Token as HA_TOKEN in .env or pass -HaToken."
    }
}

if (-not $SecretPath.StartsWith("/")) {
    $SecretPath = "/" + $SecretPath
}

$TargetHost = "${RemoteUser}@${RemoteHost}"
$EndpointUrl = "http://${RemoteHost}:8086${SecretPath}"

Write-Host "Target:      $TargetHost (rootful -> /etc/containers/systemd)"
Write-Host "Image:       ghcr.io/homeassistant-ai/ha-mcp:latest"
Write-Host "Units:       smarthome.network, ha-mcp-data.volume, home-assistant-mcp.container"
Write-Host "HA URL:      $HaUrl"
Write-Host "MCP URL:     $EndpointUrl"
Write-Host "Settings UI: ${EndpointUrl}/settings"

if ($DryRun) {
    Write-Host "[DryRun] Skipping upload and deployment."
    exit 0
}

$StageDir = "/tmp/ha-mcp-deploy"
$LocalTempEnv = Join-Path $env:TEMP ("ha-mcp-" + [Guid]::NewGuid().ToString("N") + ".env")

try {
    Write-Host "==> Staging Quadlets on $TargetHost..."
    ssh -p $SshPort $TargetHost "mkdir -p '${StageDir}'"
    if ($LASTEXITCODE -ne 0) { throw "Failed to create staging directory on $TargetHost." }

    scp -P $SshPort $QuadletFile $VolumeFile $NetworkFile "${TargetHost}:${StageDir}/"
    if ($LASTEXITCODE -ne 0) { throw "Failed to copy Quadlet files to $TargetHost." }

    $EnvInstallCmd = "true"
    if (-not $SkipEnvUpload) {
        $EnvContent = @(
            "HOMEASSISTANT_URL=${HaUrl}",
            "HOMEASSISTANT_TOKEN=${HaToken}",
            "MCP_HOST=0.0.0.0",
            "MCP_PORT=8086",
            "MCP_SECRET_PATH=${SecretPath}"
        ) -join "`n"
        [System.IO.File]::WriteAllText($LocalTempEnv, $EnvContent + "`n", [System.Text.UTF8Encoding]::new($false))

        Write-Host "==> Uploading host-only .env (token redacted)..."
        scp -P $SshPort $LocalTempEnv "${TargetHost}:${StageDir}/ha-mcp.env"
        if ($LASTEXITCODE -ne 0) { throw "Failed to copy .env to $TargetHost." }

        $EnvInstallCmd = "sudo mkdir -p /srv/containers/mcp/home-assistant-mcp && sudo install -m 0600 '${StageDir}/ha-mcp.env' /srv/containers/mcp/home-assistant-mcp/.env"
    }

    Write-Host "==> Installing Quadlets and starting home-assistant-mcp.service (requires sudo)..."
    $DeployCmd = @(
        $EnvInstallCmd,
        "sudo mkdir -p /etc/containers/systemd",
        "sudo install -m 0644 '${StageDir}/smarthome.network' /etc/containers/systemd/smarthome.network",
        "sudo install -m 0644 '${StageDir}/ha-mcp-data.volume' /etc/containers/systemd/ha-mcp-data.volume",
        "sudo install -m 0644 '${StageDir}/home-assistant-mcp.container' /etc/containers/systemd/home-assistant-mcp.container",
        "rm -rf '${StageDir}'",
        "sudo systemctl daemon-reload",
        "sudo systemctl restart home-assistant-mcp.service",
        "sleep 3",
        "sudo systemctl --no-pager status home-assistant-mcp.service",
        "sudo podman ps --filter name=home-assistant-mcp"
    ) -join " && "

    ssh -t -p $SshPort $TargetHost $DeployCmd
    if ($LASTEXITCODE -ne 0) { throw "Failed to install or start home-assistant-mcp.service on $TargetHost." }

    Write-Host ""
    Write-Host "Home Assistant MCP deployed!"
    Write-Host "  Streamable HTTP: $EndpointUrl"
    Write-Host "  Settings UI:     ${EndpointUrl}/settings"
}
finally {
    if (Test-Path $LocalTempEnv) {
        Remove-Item $LocalTempEnv -Force -ErrorAction SilentlyContinue
    }
}
