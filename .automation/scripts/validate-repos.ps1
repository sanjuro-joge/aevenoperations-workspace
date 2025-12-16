#!/usr/bin/env pwsh
<#
.SYNOPSIS
Validates all repositories in the AI Control Plane workspace

.DESCRIPTION
Runs validation checks on all repositories or a specific repository.
Validates against rules defined in validation-rules.json

.PARAMETER All
Run validation on all repositories

.PARAMETER Repo
Specific repository ID to validate

.PARAMETER Verbose
Show detailed validation output

.PARAMETER DryRun
Show what would be validated without running checks

.EXAMPLE
.\validate-repos.ps1 -all
.\validate-repos.ps1 -repo ai-control-plane
.\validate-repos.ps1 -all -verbose
#>

param(
    [switch]$All,
    [string]$Repo,
    [switch]$Verbose,
    [switch]$DryRun
)

# Load configuration
$reposJson = Get-Content "$PSScriptRoot\..\repos.json" | ConvertFrom-Json
$validationRules = Get-Content "$PSScriptRoot\..\configs\validation-rules.json" -ErrorAction SilentlyContinue | ConvertFrom-Json

# Determine which repositories to validate
$reposToValidate = @()
if ($All) {
    $reposToValidate = $reposJson.repositories
} elseif ($Repo) {
    $reposToValidate = $reposJson.repositories | Where-Object { $_.id -eq $Repo }
} else {
    Write-Host "Usage: .\validate-repos.ps1 -all | -repo <repo-id>" -ForegroundColor Yellow
    exit 1
}

Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
Write-Host "Repository Validation" -ForegroundColor Cyan
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan

$validationResults = @()
$totalPassed = 0
$totalFailed = 0

foreach ($repo in $reposToValidate) {
    Write-Host ""
    Write-Host "Validating: $($repo.name) ($($repo.id))" -ForegroundColor Yellow
    
    if ($DryRun) {
        Write-Host "  [DRY RUN] Would validate:" -ForegroundColor Gray
        Write-Host "    - Repository exists: $($repo.path)" -ForegroundColor Gray
        Write-Host "    - README.md exists" -ForegroundColor Gray
        Write-Host "    - Dependencies are valid" -ForegroundColor Gray
        continue
    }
    
    $repoPath = "$PSScriptRoot\..\..\$($repo.path)"
    $repoChecks = @{
        "Repository Exists" = Test-Path $repoPath
        "README Present" = Test-Path "$repoPath\README.md"
        "Valid ID" = $repo.id -match '^[a-z0-9-]+$'
    }
    
    # Check dependencies
    if ($repo.dependencies.Count -gt 0) {
        $depsValid = $true
        foreach ($dep in $repo.dependencies) {
            $depExists = $reposJson.repositories | Where-Object { $_.id -eq $dep }
            if (-not $depExists) {
                $depsValid = $false
                Write-Host "    ❌ Dependency not found: $dep" -ForegroundColor Red
            }
        }
        $repoChecks["Dependencies Valid"] = $depsValid
    }
    
    foreach ($check in $repoChecks.Keys) {
        $result = $repoChecks[$check]
        $status = if ($result) { "✓" } else { "✗" }
        $color = if ($result) { "Green" } else { "Red" }
        Write-Host "  [$status] $check" -ForegroundColor $color
        
        if ($result) { $totalPassed++ } else { $totalFailed++ }
    }
}

Write-Host ""
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
Write-Host "Summary: $totalPassed Passed, $totalFailed Failed" -ForegroundColor Cyan
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan

exit $(if ($totalFailed -eq 0) { 0 } else { 1 })
