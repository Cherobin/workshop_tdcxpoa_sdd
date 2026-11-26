# Usage: .\scan-neighbors.ps1 <phase> <current-ticket-id> [branch-pattern] [-o|--output-file <output-file>]
# phase: spec | plan | tasks | implement
# branch-pattern: optional, regex pattern to filter branches (e.g., "feature/", "PROJ-")
#                 if not provided, auto-detects branches with a ticket ID
# -o|--output-file: optional, if provided writes full output to file and prints summary to stdout
#                   if not provided, prints full output to stdout (may be truncated by tool)

param(
    [Parameter(Mandatory=$false, Position=0, HelpMessage="Phase: spec, plan, tasks, or implement")]
    [ValidateSet("spec", "plan", "tasks", "implement")]
    [string]$Phase = "",

    [Parameter(Mandatory=$false, Position=1, HelpMessage="Current ticket ID (e.g., PROJ-123)")]
    [string]$CurrentId = "",

    [Parameter(Mandatory=$false)]
    [string]$BranchPattern = "",

    [Parameter(Mandatory=$false)]
    [Alias("o")]
    [string]$OutputFile = ""
)

# Show help if parameters are missing
if ($Phase -eq "" -or $CurrentId -eq "") {
    Write-Host "ERROR: Missing required parameters" -ForegroundColor Red
    Write-Host ""
    Write-Host "Usage: .\scan-neighbors.ps1 <phase> <current-ticket-id> [branch-pattern] [-o|--output-file <output-file>]"
    Write-Host ""
    Write-Host "Parameters:"
    Write-Host "  phase           : Required. One of: spec, plan, tasks, implement"
    Write-Host "  current-ticket-id : Required. Current ticket ID (e.g., PROJ-123)"
    Write-Host "  branch-pattern  : Optional. Regex pattern to filter branches (e.g., 'feature/', 'PROJ-')"
    Write-Host "  -o, --output-file: Optional. Write full output to file instead of stdout"
    Write-Host ""
    Write-Host "Examples:"
    Write-Host "  .\scan-neighbors.ps1 spec PROJ-123"
    Write-Host "  .\scan-neighbors.ps1 plan PROJ-123 PROJ-"
    Write-Host "  .\scan-neighbors.ps1 spec PROJ-123 -o neighbors.txt"
    exit 1
}

# Try remote fetch first, but always scan local branches
$useRemote = $false
try {
    $ErrorActionPreference = "Stop"
    git fetch --prune --quiet origin 2>&1 | Out-Null
    $useRemote = $true
    $ErrorActionPreference = "Continue"
} catch {
    $ErrorActionPreference = "Continue"
    Write-Host "Warning: Could not access remote repository. Using local branches only."
}

# Detect active branches - ALWAYS include local branches, also include remote if available
$localBranches = git for-each-ref --format='%(refname:short)' refs/heads/ 2>&1 | 
    Where-Object { $_ -ne "main" -and $_ -ne $CurrentId -and $_ -ne "origin" -and $_ -ne "" -and $_ -notmatch "^fatal:" }

$remoteBranches = @()
if ($useRemote) {
    $remoteBranches = git for-each-ref --format='%(refname:short)' refs/remotes/origin/ 2>&1 | 
        Where-Object { $_ -ne "origin/main" -and $_ -ne $CurrentId -and $_ -ne "" -and $_ -notmatch "^fatal:" } | 
        ForEach-Object { $_ -replace "^origin/", "" }
}

# Combine local and remote, deduplicate
# Local branches without remote tracking are preserved (they won't be in remoteBranches)
$activeBranches = @($localBranches + $remoteBranches) | Sort-Object -Unique

# Apply branch pattern filter if provided
if ($BranchPattern -ne "") {
    $activeBranches = $activeBranches | Where-Object { $_ -match $BranchPattern }
}

if ($activeBranches.Count -eq 0) {
    Write-Host "NEIGHBORS_COUNT=0"
    if ($BranchPattern -ne "") {
        Write-Host "No active branches with pattern '$BranchPattern' other than current."
    } else {
        Write-Host "No active branches with ticket-ID other than current."
    }
    exit 0
}

# Initialize output handling
$output = @()
$specsFound = @()
$conflicts = @()  # Track conflicts detected

$count = 0
foreach ($branch in $activeBranches) {
    # Extract ticket-ID from branch name
    if ($branch -match '[A-Z]+-\d+') {
        $ticketId = $matches[0]
    } else {
        $ticketId = "UNKNOWN"
    }
    
    # Determine branch ref: prefer remote if available, otherwise use local
    $branchRef = $branch
    if ($useRemote) {
        $ErrorActionPreference = "SilentlyContinue"
        $null = git show-ref --verify --quiet "refs/remotes/origin/$branch" 2>&1
        $ErrorActionPreference = "Continue"
        if ($LASTEXITCODE -eq 0) {
            $branchRef = "origin/$branch"
        } else {
            $branchRef = $branch
        }
    }
    
    $ErrorActionPreference = "SilentlyContinue"
    $author = git log -1 --format='%an' "$branchRef" 2>&1
    $ErrorActionPreference = "Continue"
    if ([string]::IsNullOrEmpty($author) -or $author -match "fatal:") { $author = "?" }
    
    $ErrorActionPreference = "SilentlyContinue"
    $lastCommit = git log -1 --format='%ar' "$branchRef" 2>&1
    $ErrorActionPreference = "Continue"
    if ([string]::IsNullOrEmpty($lastCommit) -or $lastCommit -match "fatal:") { $lastCommit = "?" }
    
    $count++
    
    $branchOutput = "=== BRANCH: $branch | ticket: $ticketId | author: $author | last commit: $lastCommit ==="
    
    $content = $null
    $modifiedFiles = @()  # Track files modified by this spec
    switch ($Phase) {
        "spec" {
            # Conceptual overlap → read spec.md from neighbor
            $ErrorActionPreference = "SilentlyContinue"
            $content = git show "$branchRef`:docs/sdd/specs/$ticketId/spec.md" 2>&1
            $ErrorActionPreference = "Continue"
            if ($content -and $content -notmatch "fatal:") {
                $specsFound += "$ticketId ($branch)"
                # Extract modified files from Delta Analysis section
                if ($content -match "### MODIFIED") {
                    # Find the MODIFIED section and extract file paths
                    $lines = $content -split "`r`n"
                    $inModifiedSection = $false
                    foreach ($line in $lines) {
                        $line = $line.Trim()
                        if ($line -match "### MODIFIED") {
                            $inModifiedSection = $true
                            continue
                        }
                        if ($inModifiedSection) {
                            if ($line -match "```") {
                                break
                            }
                            # Look for table rows with pipe characters - use simple string check
                            if ($line.StartsWith("|") -and $line.Contains("history-builder-service")) {
                                # Split by pipe character
                                $parts = $line.Split("|")
                                if ($parts.Length -ge 3) {
                                    $filePath = $parts[1].Trim()
                                    # Skip header rows and empty paths
                                    if ($filePath.Length -gt 10 -and $filePath.Contains(".java")) {
                                        $modifiedFiles += $filePath
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
        "plan" {
            # File overlap → read plan.md
            $ErrorActionPreference = "SilentlyContinue"
            $content = git show "$branchRef`:docs/sdd/specs/$ticketId/plan.md" 2>&1
            $ErrorActionPreference = "Continue"
            if ($content -and $content -notmatch "fatal:") {
                $specsFound += "$ticketId ($branch)"
            }
        }
        "tasks" {
            $ErrorActionPreference = "SilentlyContinue"
            $content = git show "$branchRef`:docs/sdd/specs/$ticketId/tasks.md" 2>&1
            $ErrorActionPreference = "Continue"
            if ($content -and $content -notmatch "fatal:") {
                $specsFound += "$ticketId ($branch)"
            }
        }
        "implement" {
            # Here concrete files matter: list what neighbor has already changed
            $ErrorActionPreference = "SilentlyContinue"
            if ($useRemote) {
                $content = git diff --name-only "origin/main...origin/$branch" 2>&1
            } else {
                $content = git diff --name-only "main...$branch" 2>&1
            }
            $ErrorActionPreference = "Continue"
            if ($content -and $content -notmatch "fatal:") {
                $specsFound += "$ticketId ($branch)"
            }
        }
    }
    
    if ($content -and $content -notmatch "fatal:") {
        $output += $branchOutput
        $output += $content
        $output += ""
        # Track modified files for conflict detection
        if ($modifiedFiles.Count -gt 0) {
            $conflicts += [PSCustomObject]@{
                Branch = $branch
                ticketId = $ticketId
                Files = $modifiedFiles
            }
        }
    } else {
        $output += $branchOutput
        $output += "(No $Phase.md found in this branch)"
        $output += ""
    }
}

# Conflict detection - compare modified files across specs
$conflictReport = @()
if ($conflicts.Count -gt 1) {
    # Build a map of file -> list of branches that modify it
    $fileToBranches = @{}
    foreach ($conflict in $conflicts) {
        foreach ($file in $conflict.Files) {
            if (-not $fileToBranches.ContainsKey($file)) {
                $fileToBranches[$file] = @()
            }
            $fileToBranches[$file] += "$($conflict.ticketId) ($($conflict.Branch))"
        }
    }

    # Find files modified by multiple branches
    foreach ($file in $fileToBranches.Keys) {
        if ($fileToBranches[$file].Count -gt 1) {
            $conflictReport += "CONFLICT: File '$file' modified by multiple branches: $($fileToBranches[$file] -join ', ')"
        }
    }
}

# Output handling
if ($OutputFile -ne "") {
    # Write full output to file
    $output | Out-File -FilePath $OutputFile -Encoding UTF8
    Write-Host "Full output written to: $OutputFile"
    Write-Host "NEIGHBORS_COUNT=$count"
    if ($specsFound.Count -gt 0) {
        Write-Host "Specs found: $($specsFound.Count)"
        $specsFound | ForEach-Object { Write-Host "  - $_" }
    } else {
        Write-Host "Specs found: 0"
    }
    if ($conflictReport.Count -gt 0) {
        Write-Host "CONFLICTS DETECTED: $($conflictReport.Count)"
        $conflictReport | ForEach-Object { Write-Host "  - $_" }
    }
} else {
    # Print to stdout (may be truncated by tool)
    $output | ForEach-Object { Write-Host $_ }
    Write-Host "NEIGHBORS_COUNT=$count"
    if ($conflictReport.Count -gt 0) {
        Write-Host ""
        Write-Host "=== CONFLICTS DETECTED ==="
        $conflictReport | ForEach-Object { Write-Host $_ }
    }
}
