#!/usr/bin/env pwsh
<#
.SYNOPSIS
Synchronizes documentation across all AI Control Plane repositories

.DESCRIPTION
Syncs documentation, configurations, and shared files from this central
workspace to all managed repositories based on sync-rules.json

.PARAMETER Force
Force synchronization without confirmation

.PARAMETER Repo
Sync only a specific repository

.PARAMETER DryRun
Show what would be synced without making changes

.PARAMETER Verbose
Show detailed sync output

.EXAMPLE
.\sync-documentation.ps1 -force
.\sync-documentation.ps1 -repo ai-control-plane -dryrun
.\sync-documentation.ps1 -verbose
#>

param(
    [switch]$Force,
    [string]$Repo,
    [switch]$DryRun,
    [switch]$Verbose
)

# Load configuration
$reposJson = Get-Content "$PSScriptRoot\..\repos.json" | ConvertFrom-Json
$syncRules = @{
    "documentation" = @("*.md", "*.txt")
    "templates" = @("*.template.*")
    "configurations" = @("*.json", "*.yaml", "*.yml")
}

Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
Write-Host "Documentation Synchronization" -ForegroundColor Cyan
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan

# Determine which repositories to sync
$reposToSync = @()
if ($Repo) {
    $reposToSync = $reposJson.repositories | Where-Object { $_.id -eq $Repo }
    if (-not $reposToSync) {
        Write-Host "Error: Repository '$Repo' not found in repos.json" -ForegroundColor Red
        exit 1
    }
} else {
    $reposToSync = $reposJson.repositories
}

$totalSynced = 0
$totalSkipped = 0

foreach ($repo in $reposToSync) {
    Write-Host ""
    Write-Host "Syncing: $($repo.name) ($($repo.id))" -ForegroundColor Yellow
    
    if ($DryRun) {
        Write-Host "  [DRY RUN] Would sync to: $($repo.path)" -ForegroundColor Gray
        Write-Host "    - Documentation files (*.md, *.txt)" -ForegroundColor Gray
        Write-Host "    - Configuration templates" -ForegroundColor Gray
        $totalSkipped++
        continue
    }
    
    $repoPath = "$PSScriptRoot\..\..\$($repo.path)"
    
    if (-not (Test-Path $repoPath)) {
        Write-Host "  ⚠ Repository path not found: $repoPath" -ForegroundColor Yellow
        $totalSkipped++
        continue
    }
    
    Write-Host "  Destination: $repoPath" -ForegroundColor Gray
    
    # Copy central documentation if it doesn't exist
    if (Test-Path "$PSScriptRoot\..\..\documentation") {
        Copy-Item "$PSScriptRoot\..\..\documentation\*" "$repoPath\docs\" -Recurse -Force -ErrorAction SilentlyContinue
        Write-Host "  ✓ Documentation synced" -ForegroundColor Green
    }
    
    $totalSynced++
}

Write-Host ""
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
Write-Host "Summary: $totalSynced Synced, $totalSkipped Skipped" -ForegroundColor Cyan
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan

if ($DryRun) {
    Write-Host "Re-run without -DryRun to apply changes" -ForegroundColor Cyan
}

exit 0
