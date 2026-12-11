<#
.SYNOPSIS
    Builds the podman-mcp-server container image on ContainerHost01, enables podman.socket,
    deploys smarthome.network + podman-mcp.container Quadlets, and starts podman-mcp.service.

.EXAMPLE
    .\mcp\podman-mcp\deploy.ps1 -DryRun
    .\mcp\podman-mcp\deploy.ps1
    .\mcp\podman-mcp\deploy.ps1 -Version v0.0.51 -NoCache
#>
[CmdletBinding()]
param(
    [string]$RemoteHost = $env:SMARTHOME_HOST,
    [string]$RemoteUser = $env:SMARTHOME_USER,
    [int]$SshPort = 22,
    [string]$Version = "latest",
    [switch]$NoCache,
    [switch]$SkipBuild,
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"
$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).ProviderPath
$Containerfile = Join-Path $PSScriptRoot "Containerfile"
$QuadletFile = Join-Path $PSScriptRoot "podman-mcp.container"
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
        }
    }
}

if (-not $RemoteHost -or -not $RemoteUser) {
    throw "Set SMARTHOME_HOST and SMARTHOME_USER in .env or pass -RemoteHost and -RemoteUser."
}

$TargetHost = "${RemoteUser}@${RemoteHost}"
$NoCacheFlag = if ($NoCache) { "--no-cache" } else { "" }

Write-Host "Target:  $TargetHost (rootful -> /etc/containers/systemd)"
Write-Host "Image:   localhost/podman-mcp-server:latest (PODMAN_MCP_VERSION=$Version)"
Write-Host "Units:   smarthome.network, podman-mcp.container"
Write-Host "MCP URL: http://${RemoteHost}:8087/mcp"

if ($DryRun) {
    Write-Host "[DryRun] Skipping build and deployment."
    exit 0
}

$StageDir = "/tmp/podman-mcp-deploy"
Write-Host "==> Staging files on $TargetHost..."
ssh -p $SshPort $TargetHost "mkdir -p '${StageDir}'"
if ($LASTEXITCODE -ne 0) { throw "Failed to create staging directory on $TargetHost." }

scp -P $SshPort $Containerfile $QuadletFile $NetworkFile "${TargetHost}:${StageDir}/"
if ($LASTEXITCODE -ne 0) { throw "Failed to copy files to $TargetHost." }

if (-not $SkipBuild) {
    Write-Host "==> Building localhost/podman-mcp-server:latest on $TargetHost (requires sudo)..."
    $BuildCmd = "sudo podman build ${NoCacheFlag} --build-arg PODMAN_MCP_VERSION=${Version} -t localhost/podman-mcp-server:latest '${StageDir}'"
    ssh -t -p $SshPort $TargetHost $BuildCmd
    if ($LASTEXITCODE -ne 0) { throw "Container image build failed on $TargetHost." }
}

Write-Host "==> Enabling podman.socket, installing Quadlets, and starting podman-mcp.service..."
$DeployCmd = @(
    "sudo systemctl enable --now podman.socket",
    "sudo mkdir -p /etc/containers/systemd",
    "sudo install -m 0644 '${StageDir}/smarthome.network' /etc/containers/systemd/smarthome.network",
    "sudo install -m 0644 '${StageDir}/podman-mcp.container' /etc/containers/systemd/podman-mcp.container",
    "rm -rf '${StageDir}'",
    "sudo systemctl daemon-reload",
    "sudo systemctl restart podman-mcp.service",
    "sleep 2",
    "sudo systemctl --no-pager status podman-mcp.service",
    "sudo podman ps --filter name=podman-mcp"
) -join " && "

ssh -t -p $SshPort $TargetHost $DeployCmd
if ($LASTEXITCODE -ne 0) { throw "Failed to install or start podman-mcp.service on $TargetHost." }

Write-Host ""
Write-Host "Podman MCP deployed! Endpoints on home LAN:"
Write-Host "  Streamable HTTP: http://${RemoteHost}:8087/mcp"
Write-Host "  SSE (legacy):    http://${RemoteHost}:8087/sse"
