<#
.SYNOPSIS
    Syncs selected Podman Quadlet unit files from this workspace to the Debian host and reloads systemd.

.EXAMPLE
    .\host\scripts\deploy-quadlets.ps1 -Services home-assistant -DryRun
    .\host\scripts\deploy-quadlets.ps1 -Services home-assistant,home-assistant-mcp
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string[]]$Services,

    [string]$RemoteHost = $env:SMARTHOME_HOST,
    [string]$RemoteUser = $env:SMARTHOME_USER,
    [int]$SshPort = 22,

    [ValidateSet("rootless", "rootful")]
    [string]$PodmanMode = "rootful",

    [switch]$IncludeNetworks,
    [switch]$Restart,
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"
$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).ProviderPath

# Load .env from workspace root if RemoteHost/RemoteUser were not supplied
$EnvFile = Join-Path $RepoRoot ".env"
if (Test-Path $EnvFile) {
    Get-Content $EnvFile | ForEach-Object {
        if ($_ -match '^\s*([^#][^=]+?)\s*=\s*(.*)\s*$') {
            $key = $matches[1].Trim()
            $val = $matches[2].Trim().Trim('"', "'")
            if ($key -eq "SMARTHOME_HOST" -and -not $RemoteHost) { $RemoteHost = $val }
            if ($key -eq "SMARTHOME_USER" -and -not $RemoteUser) { $RemoteUser = $val }
            if ($key -eq "SMARTHOME_SSH_PORT" -and $SshPort -eq 22) { $SshPort = [int]$val }
            if ($key -eq "PODMAN_MODE" -and -not $PSBoundParameters.ContainsKey("PodmanMode")) { $PodmanMode = $val }
        }
    }
}

if (-not $RemoteHost -or -not $RemoteUser) {
    throw "Set SMARTHOME_HOST and SMARTHOME_USER in .env or pass -RemoteHost and -RemoteUser."
}

$TargetDir = if ($PodmanMode -eq "rootless") { "~/.config/containers/systemd" } else { "/etc/containers/systemd" }
$TargetHost = "${RemoteUser}@${RemoteHost}"

$UnitFiles = @()

if ($IncludeNetworks) {
    $NetDir = Join-Path $RepoRoot "services\networks"
    if (Test-Path $NetDir) {
        $UnitFiles += Get-ChildItem -Path $NetDir -Filter "*.network"
    }
}

foreach ($svc in $Services) {
    $candidates = @(
        (Join-Path $RepoRoot "services\$svc"),
        (Join-Path $RepoRoot "mcp\$svc")
    )
    $found = $false
    foreach ($dir in $candidates) {
        if (Test-Path $dir) {
            $files = Get-ChildItem -Path $dir -File | Where-Object { $_.Extension -in ".container", ".network", ".volume", ".pod", ".kube" }
            $UnitFiles += $files
            $found = $true
            break
        }
    }
    if (-not $found) {
        Write-Warning "Service directory not found for '$svc' under services/ or mcp/"
    }
}

if ($UnitFiles.Count -eq 0) {
    throw "No Quadlet unit files found to deploy."
}

Write-Host "Target: $TargetHost ($PodmanMode -> $TargetDir)"
Write-Host "Files to sync:"
$UnitFiles | ForEach-Object { Write-Host "  - $($_.FullName)" }

if ($DryRun) {
    Write-Host "[DryRun] Skipping upload and systemd reload."
    exit 0
}

$ContainerServices = @($UnitFiles | Where-Object { $_.Extension -eq ".container" } | ForEach-Object { [System.IO.Path]::GetFileNameWithoutExtension($_.Name) + ".service" })

if ($PodmanMode -eq "rootless") {
    foreach ($file in $UnitFiles) {
        scp -P $SshPort $file.FullName "${TargetHost}:${TargetDir}/$($file.Name)"
        if ($LASTEXITCODE -ne 0) { throw "Failed to upload $($file.Name)." }
    }
    $RemoteCmd = "systemctl --user daemon-reload"
    if ($Restart -and $ContainerServices.Count -gt 0) {
        $RemoteCmd += " && systemctl --user restart $($ContainerServices -join ' ')"
    }
    Write-Host "Reloading systemd daemon on $TargetHost..."
    ssh -p $SshPort $TargetHost $RemoteCmd
    if ($LASTEXITCODE -ne 0) { throw "Failed to reload/restart rootless services on $TargetHost." }
} else {
    $InstallSteps = @("sudo mkdir -p ${TargetDir}")
    foreach ($file in $UnitFiles) {
        scp -P $SshPort $file.FullName "${TargetHost}:/tmp/$($file.Name)"
        if ($LASTEXITCODE -ne 0) { throw "Failed to upload $($file.Name)." }
        $InstallSteps += "sudo install -m 0644 '/tmp/$($file.Name)' '${TargetDir}/$($file.Name)' && rm -f '/tmp/$($file.Name)'"
    }
    $InstallSteps += "sudo systemctl daemon-reload"
    if ($Restart -and $ContainerServices.Count -gt 0) {
        $InstallSteps += "sudo systemctl restart $($ContainerServices -join ' ')"
        $InstallSteps += "sudo systemctl --no-pager status $($ContainerServices -join ' ')"
    }
    Write-Host "Installing Quadlets and reloading systemd on $TargetHost (requires sudo)..."
    ssh -t -p $SshPort $TargetHost ($InstallSteps -join " && ")
    if ($LASTEXITCODE -ne 0) { throw "Failed to install/reload rootful Quadlets on $TargetHost." }
}

if (-not $Restart -and $ContainerServices.Count -gt 0) {
    Write-Host "Done. Restart services on the host with:"
    foreach ($svcUnit in $ContainerServices) {
        if ($PodmanMode -eq "rootless") {
            Write-Host "  ssh -p $SshPort $TargetHost `"systemctl --user restart $svcUnit`""
        } else {
            Write-Host "  ssh -t -p $SshPort $TargetHost `"sudo systemctl restart $svcUnit`""
        }
    }
}
