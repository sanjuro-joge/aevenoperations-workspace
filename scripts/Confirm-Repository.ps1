#!/usr/bin/env pwsh
<#
.SYNOPSIS
    Validates that you're in the correct repository
.DESCRIPTION
    Checks repository identity and warns if you might be in the wrong repo
.EXAMPLE
    .\Confirm-Repository.ps1 -ExpectedRepo "ai-control-plane"
#>

param(
    [Parameter(Mandatory=$false)]
    [ValidateSet("vmpatching", "ai-control-plane", "control-plane-docs-service")]
    [string]$ExpectedRepo
)

function Get-RepoInfo {
    $repoInfoPath = Join-Path (Get-Location) ".repo-info.json"
    
    if (-not (Test-Path $repoInfoPath)) {
        Write-Warning "⚠️  No .repo-info.json found. Are you in a repository root?"
        return $null
    }
    
    return Get-Content $repoInfoPath | ConvertFrom-Json
}

function Show-RepoInfo {
    param($RepoInfo)
    
    Write-Host "`n📦 Repository Information" -ForegroundColor Cyan
    Write-Host ("=" * 60) -ForegroundColor Gray
    Write-Host "Name:     " -NoNewline; Write-Host $RepoInfo.repository.name -ForegroundColor Green
    Write-Host "Purpose:  " -NoNewline; Write-Host $RepoInfo.repository.purpose -ForegroundColor Yellow
    Write-Host "Type:     " -NoNewline; Write-Host $RepoInfo.repository.type -ForegroundColor Magenta
    Write-Host "Version:  " -NoNewline; Write-Host $RepoInfo.version -ForegroundColor Blue
    Write-Host ("=" * 60) -ForegroundColor Gray
}

# Get current repository info
$currentRepo = Get-RepoInfo

if ($null -eq $currentRepo) {
    exit 1
}

# Show current repository
Show-RepoInfo $currentRepo

# Validate if expected repo was specified
if ($ExpectedRepo) {
    if ($currentRepo.repository.name -ne $ExpectedRepo) {
        Write-Host "`n❌ WRONG REPOSITORY!" -ForegroundColor Red
        Write-Host "Expected: $ExpectedRepo" -ForegroundColor Yellow
        Write-Host "Actual:   $($currentRepo.repository.name)" -ForegroundColor Red
        Write-Host "`nNavigate to correct repository:" -ForegroundColor Cyan
        Write-Host "  cd ..\$ExpectedRepo" -ForegroundColor White
        exit 1
    } else {
        Write-Host "`n✅ Correct repository!" -ForegroundColor Green
        exit 0
    }
}

# Show helpful navigation
Write-Host "`n🧭 Navigation:" -ForegroundColor Cyan
Write-Host "  cd ..\vmpatching                   # Operations & Infrastructure" -ForegroundColor Gray
Write-Host "  cd ..\ai-control-plane              # AI Control Plane" -ForegroundColor Gray
Write-Host "  cd ..\control-plane-docs-service    # Documentation Service" -ForegroundColor Gray

exit 0
