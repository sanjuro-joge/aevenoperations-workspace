#!/usr/bin/env pwsh
<#
.SYNOPSIS
    Installs Git hooks to validate repository context
.DESCRIPTION
    Adds pre-commit and post-checkout hooks to all repositories
.EXAMPLE
    .\Install-GitHooks.ps1
#>

$repos = @("vmpatching", "ai-control-plane", "control-plane-docs-service")
$baseDir = Split-Path -Parent $PSScriptRoot

$preCommitHook = @'
#!/usr/bin/env pwsh
# Pre-commit hook: Show repository context before commit

$repoInfoPath = Join-Path (git rev-parse --show-toplevel) ".repo-info.json"

if (Test-Path $repoInfoPath) {
    $repoInfo = Get-Content $repoInfoPath | ConvertFrom-Json
    Write-Host "`n📦 Committing to: " -NoNewline
    Write-Host $repoInfo.repository.name -ForegroundColor Yellow
    Write-Host "Purpose: $($repoInfo.repository.purpose)" -ForegroundColor Gray
}

exit 0
'@

$postCheckoutHook = @'
#!/usr/bin/env pwsh
# Post-checkout hook: Display repository info after branch checkout

$repoInfoPath = Join-Path (git rev-parse --show-toplevel) ".repo-info.json"

if (Test-Path $repoInfoPath) {
    $repoInfo = Get-Content $repoInfoPath | ConvertFrom-Json
    $branch = git branch --show-current
    
    Write-Host "`n✅ Repository: " -NoNewline
    Write-Host $repoInfo.repository.name -ForegroundColor Green
    Write-Host "Branch: " -NoNewline
    Write-Host $branch -ForegroundColor Cyan
    Write-Host "Type: $($repoInfo.repository.type)" -ForegroundColor Gray
}

exit 0
'@

foreach ($repo in $repos) {
    $repoPath = Join-Path $baseDir $repo
    $hooksDir = Join-Path $repoPath ".git\hooks"
    
    if (-not (Test-Path $repoPath)) {
        Write-Warning "Repository not found: $repo"
        continue
    }
    
    if (-not (Test-Path $hooksDir)) {
        Write-Warning "Git hooks directory not found: $repo"
        continue
    }
    
    # Install pre-commit hook
    $preCommitPath = Join-Path $hooksDir "pre-commit"
    Set-Content -Path $preCommitPath -Value $preCommitHook -Force
    Write-Host "✅ Installed pre-commit hook for $repo" -ForegroundColor Green
    
    # Install post-checkout hook
    $postCheckoutPath = Join-Path $hooksDir "post-checkout"
    Set-Content -Path $postCheckoutPath -Value $postCheckoutHook -Force
    Write-Host "✅ Installed post-checkout hook for $repo" -ForegroundColor Green
}

Write-Host "`n✨ Git hooks installed successfully!" -ForegroundColor Cyan
Write-Host "Hooks will now display repository context during Git operations." -ForegroundColor Gray
