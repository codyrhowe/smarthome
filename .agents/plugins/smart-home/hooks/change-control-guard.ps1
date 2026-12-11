# Antigravity PreToolUse Change-Control Guard for Smart Home
# Enforces branch-only edits (blocks workspace edits/commits on main) and forces
# explicit user confirmation on production deploys, merges, pushes, and mutating MCP calls.
$ErrorActionPreference = "Stop"

function Emit-Decision {
    param(
        [string]$Decision,
        [string]$Reason
    )
    if (-not $Decision) {
        $Decision = "allow"
    }
    $obj = @{ decision = $Decision }
    if ($Reason) { $obj.reason = $Reason }
    [Console]::Out.WriteLine(($obj | ConvertTo-Json -Compress))
    exit 0
}

function Find-GitDir {
    param([string]$StartPath)
    if (-not $StartPath) { return $null }
    $cur = $StartPath
    while ($cur -and (Test-Path $cur)) {
        $candidate = Join-Path $cur ".git"
        if (Test-Path $candidate) { return $candidate }
        $parent = Split-Path -Parent $cur
        if (-not $parent -or $parent -eq $cur) { break }
        $cur = $parent
    }
    return $null
}

function Get-CurrentBranch {
    param([string]$GitDir)
    if (-not $GitDir) { return $null }
    $headFile = Join-Path $GitDir "HEAD"
    if (-not (Test-Path $headFile)) { return $null }
    $line = (Get-Content -Path $headFile -TotalCount 1 -ErrorAction SilentlyContinue)
    if ($line -match '^ref:\s*refs/heads/(.+)$') {
        return $matches[1].Trim()
    }
    return "DETACHED"
}

function Normalize-Path {
    param([string]$Path)
    if (-not $Path) { return "" }
    return $Path.Replace("/", "\").TrimEnd("\").ToLowerInvariant()
}

function Test-InWorkspace {
    param(
        [string]$TargetPath,
        [string[]]$Roots
    )
    if (-not $TargetPath) { return $false }
    $normTarget = Normalize-Path $TargetPath
    foreach ($root in $Roots) {
        if (-not $root) { continue }
        $normRoot = Normalize-Path $root
        if ($normTarget -eq $normRoot -or $normTarget.StartsWith($normRoot + "\")) {
            return $true
        }
        # Also resolve provider path in case mapped drive (S:\) vs UNC (\\server\share\)
        try {
            $provRoot = Normalize-Path ((Resolve-Path $root -ErrorAction Stop).ProviderPath)
            if ($normTarget -eq $provRoot -or $normTarget.StartsWith($provRoot + "\")) {
                return $true
            }
        } catch {}
    }
    return $false
}

try {
    $raw = [Console]::In.ReadToEnd()
    if (-not $raw -or -not $raw.Trim()) {
        Emit-Decision "" ""
    }

    $payload = $raw | ConvertFrom-Json
    $toolName = [string]$payload.toolCall.name
    $argsObj = $payload.toolCall.args

    # Build list of workspace roots
    $roots = @()
    if ($payload.cwd) { $roots += [string]$payload.cwd }
    if ($payload.workspacePaths) {
        foreach ($wp in $payload.workspacePaths) { $roots += [string]$wp }
    }
    if ($roots.Count -eq 0) {
        $roots += (Resolve-Path (Join-Path $PSScriptRoot "..\..\..\..")).ProviderPath
    }

    $gitDir = Find-GitDir $roots[0]
    $branch = Get-CurrentBranch $gitDir
    $isMain = ($branch -eq "main")

    # 1. File-editing tools: deny direct workspace edits on main
    if ($toolName -in @("write_file", "edit_file", "write_to_file", "replace_file_content", "multi_replace_file_content")) {
        $targetPath = ""
        if ($argsObj.Path) { $targetPath = [string]$argsObj.Path }
        elseif ($argsObj.TargetFile) { $targetPath = [string]$argsObj.TargetFile }

        if ($isMain -and (Test-InWorkspace -TargetPath $targetPath -Roots $roots)) {
            Emit-Decision "deny" "Protected branch 'main': create a change branch (e.g. git checkout -b feat/<topic>) before editing workspace files."
        }
        Emit-Decision "allow" ""
    }

    # 2. Shell command tool: deny commits/force-push on main; force_ask on deploys, merges, pushes, tags, remote mutations
    if ($toolName -eq "run_command") {
        $cmd = [string]$argsObj.CommandLine
        $isMergeInProgress = ($gitDir -and (Test-Path (Join-Path $gitDir "MERGE_HEAD")))

        if ($isMain) {
            if (($cmd -match '(?i)\bgit\s+commit\b') -and (-not $isMergeInProgress)) {
                Emit-Decision "deny" "Direct commits to 'main' are blocked. Create a branch first (git checkout -b feat/<topic>), or merge an approved branch."
            }
            if ($cmd -match '(?i)\bgit\s+reset\s+--hard\b') {
                Emit-Decision "deny" "Hard resets on 'main' are blocked by Smart Home change control."
            }
        }

        if ($cmd -match '(?i)\bgit\s+push\b.*(--force|-f\b)') {
            Emit-Decision "deny" "Force-pushing is blocked by Smart Home change control."
        }

        # Deploy/push scripts (allow -DryRun without forcing extra prompt)
        if (($cmd -match '(?i)(deploy\.ps1|deploy-quadlets\.(ps1|sh)|push-ha-config\.ps1)') -and ($cmd -notmatch '(?i)-DryRun\b')) {
            Emit-Decision "force_ask" "Production deployment to ContainerHost01 requires explicit approval of the Change Plan and rollback path."
        }

        # Branch promotion / release tagging / destructive git operations
        if ($cmd -match '(?i)\bgit\s+(merge|push|tag|rebase|cherry-pick|reset\s+--hard|branch\s+-D)\b') {
            Emit-Decision "force_ask" "Git promotion/history operation requires explicit change-control approval."
        }

        # Direct remote service/container mutations over SSH/SCP
        if ($cmd -match '(?i)\b(ssh|scp)\b.*\b(systemctl\s+(restart|stop|start|enable|disable|daemon-reload)|podman\s+(run|stop|rm|kill|restart|auto-update)|install\s+-m|tar\s+-xzf)\b') {
            Emit-Decision "force_ask" "Remote mutation on ContainerHost01 via SSH/SCP requires explicit approval."
        }

        # Safe local read-only / branch / dry-run / pull commands
        if ($cmd -match '(?i)^\s*(git\s+(status|diff|log|branch(\s+-[avd])?|show|rev-parse|checkout\s+-b|checkout\s+main|switch\s+-c|add|commit|config\s+--get)|Get-ChildItem|Get-Content|Test-Path|Select-String|where\.exe|\.\\host\\scripts\\pull-ha-config\.ps1|\.\\.*-DryRun\b)') {
            Emit-Decision "allow" ""
        }

        Emit-Decision "ask" ""
    }

    # 3. MCP tool calls: allow read-only inspection; force_ask on any live smart-home_* mutation
    if ($toolName -eq "call_mcp_tool") {
        $server = [string]$argsObj.ServerName
        $mcpTool = [string]$argsObj.ToolName

        if ($server -like "smart-home_*") {
            $readOnlyPattern = '^(container_list|container_inspect|container_logs|image_list|network_list|volume_list|ha_get_.*|ha_list_.*|ha_search|ha_eval_template|ha_config_get_.*|ha_config_list_.*|ha_report_issue)$'
            if ($mcpTool -notmatch $readOnlyPattern) {
                Emit-Decision "force_ask" "Live mutation on ContainerHost01 via MCP ($server / $mcpTool). Confirm Change Plan and rollback before proceeding."
            }
        }
        Emit-Decision "allow" ""
    }

    Emit-Decision "allow" ""
}
catch {
    # Fall back to normal prompt on unexpected parser errors
    Emit-Decision "ask" ""
}
