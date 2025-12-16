#!/usr/bin/env pwsh
<#
.SYNOPSIS
    Configures PowerShell prompt to show repository context
.DESCRIPTION
    Adds repository name and Git branch to PowerShell prompt for better context awareness
.NOTES
    Add to your PowerShell profile: . C:\Users\joge\source\repos\aevenoperation\scripts\Set-RepoPrompt.ps1
#>

function Get-CurrentRepoName {
    $repoInfoPath = Join-Path (Get-Location) ".repo-info.json"
    
    if (Test-Path $repoInfoPath) {
        $repoInfo = Get-Content $repoInfoPath | ConvertFrom-Json
        return $repoInfo.repository.name
    }
    
    # Fallback to directory name
    $gitRoot = git rev-parse --show-toplevel 2>$null
    if ($gitRoot) {
        return Split-Path $gitRoot -Leaf
    }
    
    return $null
}

function Get-GitBranch {
    $branch = git branch --show-current 2>$null
    if ($branch) {
        return $branch
    }
    return $null
}

function prompt {
    $repoName = Get-CurrentRepoName
    $branch = Get-GitBranch
    
    # Base prompt
    $promptText = "PS $($executionContext.SessionState.Path.CurrentLocation)"
    
    # Add repository context if in a repo
    if ($repoName) {
        $repoColor = switch ($repoName) {
            "vmpatching" { "Blue" }
            "ai-control-plane" { "Yellow" }
            "control-plane-docs-service" { "Green" }
            default { "Cyan" }
        }
        
        Write-Host "[" -NoNewline
        Write-Host $repoName -ForegroundColor $repoColor -NoNewline
        
        if ($branch) {
            Write-Host " @ " -NoNewline
            Write-Host $branch -ForegroundColor Magenta -NoNewline
        }
        
        Write-Host "]" -NoNewline
        Write-Host " " -NoNewline
    }
    
    Write-Host $promptText -NoNewline
    return "> "
}

Write-Host "✅ Repository-aware prompt activated!" -ForegroundColor Green
Write-Host "Repository names will be color-coded:" -ForegroundColor Cyan
Write-Host "  vmpatching = " -NoNewline; Write-Host "Blue" -ForegroundColor Blue
Write-Host "  ai-control-plane = " -NoNewline; Write-Host "Yellow" -ForegroundColor Yellow
Write-Host "  control-plane-docs-service = " -NoNewline; Write-Host "Green" -ForegroundColor Green
