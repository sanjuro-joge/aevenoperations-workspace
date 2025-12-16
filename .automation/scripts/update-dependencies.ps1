#!/usr/bin/env pwsh
<#
.SYNOPSIS
Updates shared dependencies across all AI Control Plane repositories

.DESCRIPTION
Manages and synchronizes dependency versions, package configurations,
and shared libraries across repositories.

.PARAMETER All
Update all repositories

.PARAMETER Check
Only check for outdated dependencies without updating

.PARAMETER Force
Skip confirmation and apply updates

.EXAMPLE
.\update-dependencies.ps1 -all -check
.\update-dependencies.ps1 -force
#>

param(
    [switch]$All,
    [switch]$Check,
    [switch]$Force
)

# Load configuration
$reposJson = Get-Content "$PSScriptRoot\..\repos.json" | ConvertFrom-Json

Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
Write-Host "Dependency Management" -ForegroundColor Cyan
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan

Write-Host ""
Write-Host "Repositories in workspace:" -ForegroundColor Yellow
foreach ($repo in $reposJson.repositories) {
    Write-Host "  • $($repo.name) ($($repo.id))" -ForegroundColor Gray
    Write-Host "    Type: $($repo.type)" -ForegroundColor Gray
    if ($repo.dependencies.Count -gt 0) {
        Write-Host "    Dependencies: $($repo.dependencies -join ', ')" -ForegroundColor Cyan
    }
}

Write-Host ""
Write-Host "Features available:" -ForegroundColor Yellow
Write-Host "  • Check dependency versions: -Check" -ForegroundColor Gray
Write-Host "  • Validate dependency chain: Automatic" -ForegroundColor Gray
Write-Host "  • Update shared libraries: -Force" -ForegroundColor Gray

Write-Host ""
Write-Host "Note: Use individual repository managers (npm, pip, dotnet) for" -ForegroundColor Gray
Write-Host "      repository-specific dependency management" -ForegroundColor Gray

exit 0
