#!/usr/bin/env pwsh
<#
.SYNOPSIS
    Clone all repositories for the 3RDNODE Control Plane ecosystem
.DESCRIPTION
    This script clones all related repositories into the correct structure
#>

param(
    [string]$Organization = "aevenoperation",
    [string]$BaseDir = (Split-Path -Parent $PSScriptRoot)
)

$repos = @(
    "vmpatching",
    "ai-control-plane",
    "control-plane-docs-service"
)

Write-Host "Cloning repositories into: $BaseDir" -ForegroundColor Cyan

foreach ($repo in $repos) {
    $targetPath = Join-Path $BaseDir $repo
    
    if (Test-Path $targetPath) {
        Write-Host "✓ $repo already exists, pulling latest..." -ForegroundColor Yellow
        Push-Location $targetPath
        git pull
        Pop-Location
    } else {
        Write-Host "Cloning $repo..." -ForegroundColor Green
        gh repo clone "$Organization/$repo" $targetPath
    }
}

Write-Host "`n✓ All repositories ready!" -ForegroundColor Green
Write-Host "Open workspace: code ai-control-plane.code-workspace" -ForegroundColor Cyan
