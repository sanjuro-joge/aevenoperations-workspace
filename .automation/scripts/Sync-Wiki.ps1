#!/usr/bin/env pwsh
<#
.SYNOPSIS
Synchronizes documentation from repository to GitHub Wiki

.DESCRIPTION
Syncs documentation files from the repository to the GitHub Wiki based on
mappings defined in wiki-sync.json. Supports dry-run mode to preview changes
without writing files, and optional metadata injection for tracking sync status.

.PARAMETER ConfigPath
Path to wiki-sync.json configuration file
Default: .automation/configs/wiki-sync.json

.PARAMETER WikiPath
Path to cloned wiki repository
Default: wiki/

.PARAMETER DryRun
Preview changes without writing files

.PARAMETER Verbose
Show detailed sync output

.PARAMETER Mapping
Sync only a specific mapping by ID

.EXAMPLE
.\Sync-Wiki.ps1 -DryRun
Preview what would be synced without making changes

.EXAMPLE
.\Sync-Wiki.ps1 -WikiPath ../ai-control-plane-workspace.wiki
Sync to wiki repository at specified path

.EXAMPLE
.\Sync-Wiki.ps1 -Mapping getting-started -Verbose
Sync only the getting-started mapping with detailed output

.EXAMPLE
.\Sync-Wiki.ps1 -ConfigPath custom-config.json -DryRun
Use custom configuration file in dry-run mode

.NOTES
Version: 1.0
Author: Platform Team
Related: Issue #11 (TA-AUTO-001, TA-AUTO-002)
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [string]$ConfigPath = "$PSScriptRoot\..\configs\wiki-sync.json",
    
    [Parameter(Mandatory = $false)]
    [string]$WikiPath = "$PSScriptRoot\..\..\wiki",
    
    [Parameter(Mandatory = $false)]
    [switch]$DryRun,
    
    [Parameter(Mandatory = $false)]
    [string]$Mapping
)

# Enable strict mode for better error handling
Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

#region Helper Functions

function Write-Header {
    param([string]$Text)
    Write-Host ""
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
    Write-Host $Text -ForegroundColor Cyan
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
    Write-Host ""
}

function Write-Step {
    param([string]$Text)
    Write-Host "  $Text" -ForegroundColor Gray
}

function Write-Success {
    param([string]$Text)
    Write-Host "  ✓ $Text" -ForegroundColor Green
}

function Write-SyncWarning {
    param([string]$Text)
    Write-Host "  ⚠ $Text" -ForegroundColor Yellow
}

function Write-SyncError {
    param([string]$Text)
    Write-Host "  ✗ $Text" -ForegroundColor Red
}

function Get-SyncDate {
    return Get-Date -Format "yyyy-MM-dd"
}

function Remove-SourceMetadata {
    param([string]$Content)
    
    # Remove metadata blocks after the heading (lines starting with > at the top of file)
    # Pattern: After first heading, remove all consecutive blockquote lines
    $lines = $Content -split "`n"
    $result = @()
    $inMetadataBlock = $false
    $foundHeading = $false
    
    foreach ($line in $lines) {
        # Check if this is a heading line
        if ($line -match '^#\s+') {
            $foundHeading = $true
            $result += $line
            $inMetadataBlock = $true  # Next blockquotes after heading are metadata
            continue
        }
        
        # If we found a heading and this is a blockquote or empty line, skip it (metadata)
        if ($foundHeading -and $inMetadataBlock) {
            if ($line -match '^\s*>\s*' -or $line -match '^\s*$') {
                continue  # Skip metadata and empty lines
            }
            else {
                # Non-blockquote line found, metadata block ended
                $inMetadataBlock = $false
                $result += $line
            }
        }
        else {
            $result += $line
        }
    }
    
    return ($result -join "`n").Trim() + "`n"
}

function Inject-Metadata {
    param(
        [string]$Content,
        [string]$SourceFile,
        [string]$SourcePath,
        [string]$Template
    )
    
    $syncDate = Get-SyncDate
    
    # Replace template variables
    $metadata = $Template -replace '\{source_file\}', $SourceFile
    $metadata = $metadata -replace '\{source_path\}', $SourcePath
    $metadata = $metadata -replace '\{sync_date\}', $syncDate
    
    # Append metadata at the bottom with separator
    $separator = "`n`n---`n`n"
    $Content = $Content.TrimEnd() + $separator + $metadata
    
    return $Content
}

#endregion

#region Main Script

try {
    Write-Header "Wiki Sync Automation - Phase 2"
    
    # Validate configuration file exists
    if (-not (Test-Path $ConfigPath)) {
        Write-SyncError "Configuration file not found: $ConfigPath"
        exit 1
    }
    
    Write-Step "Configuration: $ConfigPath"
    Write-Step "Wiki Path: $WikiPath"
    
    if ($DryRun) {
        Write-SyncWarning "DRY RUN MODE - No files will be modified"
    }
    
    # Load configuration
    Write-Host ""
    Write-Host "Loading configuration..." -ForegroundColor Yellow
    
    try {
        $config = Get-Content $ConfigPath -Raw | ConvertFrom-Json
    }
    catch {
        Write-SyncError "Invalid JSON in configuration file: $ConfigPath"
        Write-Host $_ -ForegroundColor Red
        exit 1
    }
    
    Write-Success "Configuration loaded (version $($config.version))"
    Write-Step "Description: $($config.description)"
    
    # Validate wiki path
    if (-not $DryRun -and -not (Test-Path $WikiPath)) {
        Write-SyncError "Wiki path not found: $WikiPath"
        Write-Host ""
        Write-Host "To clone the wiki repository, run:" -ForegroundColor Yellow
        Write-Host "  git clone https://github.com/aevenoperation/ai-control-plane-workspace.wiki.git wiki" -ForegroundColor Gray
        exit 1
    }
    
    # Get repository root (two levels up from scripts directory)
    $repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
    
    # Filter mappings
    $mappingsToSync = $config.mappings | Where-Object { $_.enabled -eq $true }
    
    if ($Mapping) {
        $mappingsToSync = $mappingsToSync | Where-Object { $_.id -eq $Mapping }
        if (-not $mappingsToSync) {
            Write-SyncError "Mapping '$Mapping' not found or not enabled"
            exit 1
        }
    }
    
    $enabledCount = ($config.mappings | Where-Object { $_.enabled -eq $true }).Count
    $totalCount = $config.mappings.Count
    
    Write-Host ""
    Write-Host "Mappings: $enabledCount enabled, $totalCount total" -ForegroundColor Yellow
    
    if ($mappingsToSync.Count -eq 0) {
        Write-SyncWarning "No enabled mappings found"
        exit 0
    }
    
    # Process each mapping
    Write-Header "Processing Mappings"
    
    $stats = @{
        Total = $mappingsToSync.Count
        Synced = 0
        Skipped = 0
        Failed = 0
    }
    
    foreach ($map in $mappingsToSync) {
        Write-Host ""
        Write-Host "[$($map.id)] $($map.description)" -ForegroundColor Yellow
        Write-Step "Type: $($map.type)"
        Write-Step "Source: $($map.source)"
        Write-Step "Destination: $($map.destination)"
        
        $sourcePath = Join-Path $repoRoot $map.source
        $destPath = Join-Path $WikiPath $map.destination
        
        # Check if source file exists
        if (-not (Test-Path $sourcePath)) {
            Write-SyncWarning "Source file not found: $sourcePath"
            $stats.Skipped++
            continue
        }
        
        Write-Success "Source file found"
        
        # Read source content
        try {
            $content = Get-Content $sourcePath -Raw -Encoding UTF8
            Write-Step "Read $($content.Length) characters from source"
        }
        catch {
            Write-SyncError "Failed to read source file: $_"
            $stats.Failed++
            continue
        }
        
        # Remove source metadata (review dates, template notes, etc.)
        Write-Step "Removing source metadata..."
        $originalLength = $content.Length
        $content = Remove-SourceMetadata -Content $content
        $removedChars = $originalLength - $content.Length
        if ($removedChars -gt 0) {
            Write-Success "Source metadata removed (-$removedChars characters)"
        }
        
        # Inject metadata if enabled
        if ($config.sync_metadata.inject_metadata -and $map.metadata_injection.enabled) {
            Write-Step "Injecting sync metadata..."
            
            $originalLength = $content.Length
            $content = Inject-Metadata -Content $content `
                -SourceFile $map.source `
                -SourcePath $map.source `
                -Template $config.sync_metadata.metadata_template
            
            $addedChars = $content.Length - $originalLength
            Write-Success "Sync metadata injected (+$addedChars characters)"
        }
        
        # Dry run mode
        if ($DryRun) {
            Write-Host ""
            Write-Host "  [DRY RUN] Would write to: $destPath" -ForegroundColor Cyan
            Write-Host "  [DRY RUN] Content size: $($content.Length) characters" -ForegroundColor Cyan
            
            if ($config.sync_metadata.inject_metadata -and $map.metadata_injection.enabled) {
                Write-Host "  [DRY RUN] Metadata injection: enabled" -ForegroundColor Cyan
            }
            
            # Show first few lines of content
            $previewLines = ($content -split "`n")[0..4]
            Write-Host ""
            Write-Host "  Content preview:" -ForegroundColor Gray
            foreach ($line in $previewLines) {
                Write-Host "    $line" -ForegroundColor DarkGray
            }
            if (($content -split "`n").Count -gt 5) {
                Write-Host "    ..." -ForegroundColor DarkGray
            }
            
            $stats.Synced++
            continue
        }
        
        # Ensure destination directory exists
        $destDir = Split-Path $destPath -Parent
        if (-not (Test-Path $destDir)) {
            try {
                New-Item -ItemType Directory -Path $destDir -Force | Out-Null
                Write-Step "Created directory: $destDir"
            }
            catch {
                Write-SyncError "Failed to create directory: $_"
                $stats.Failed++
                continue
            }
        }
        
        # Write content to destination
        try {
            Set-Content -Path $destPath -Value $content -Encoding UTF8 -NoNewline
            Write-Success "Synced successfully"
            $stats.Synced++
        }
        catch {
            Write-SyncError "Failed to write file: $_"
            $stats.Failed++
        }
    }
    
    # Summary
    Write-Header "Summary"
    
    Write-Host "  Total mappings processed: $($stats.Total)" -ForegroundColor White
    Write-Host "  Successfully synced: $($stats.Synced)" -ForegroundColor Green
    
    if ($stats.Skipped -gt 0) {
        Write-Host "  Skipped: $($stats.Skipped)" -ForegroundColor Yellow
    }
    
    if ($stats.Failed -gt 0) {
        Write-Host "  Failed: $($stats.Failed)" -ForegroundColor Red
    }
    
    Write-Host ""
    
    if ($DryRun) {
        Write-Host "This was a dry run. Re-run without -DryRun to apply changes." -ForegroundColor Cyan
    }
    elseif ($stats.Synced -gt 0) {
        Write-Host "Don't forget to commit and push the wiki repository!" -ForegroundColor Yellow
        Write-Host ""
        Write-Host "  cd $WikiPath" -ForegroundColor Gray
        Write-Host "  git add ." -ForegroundColor Gray
        Write-Host "  git commit -m 'docs: sync from main repository'" -ForegroundColor Gray
        Write-Host "  git push origin main" -ForegroundColor Gray
    }
    
    Write-Host ""
    
    # Exit with appropriate code
    if ($stats.Failed -gt 0) {
        exit 1
    }
    else {
        exit 0
    }
}
catch {
    Write-Host ""
    Write-Host "Fatal error: $_" -ForegroundColor Red
    Write-Host $_.ScriptStackTrace -ForegroundColor Red
    exit 1
}

#endregion
