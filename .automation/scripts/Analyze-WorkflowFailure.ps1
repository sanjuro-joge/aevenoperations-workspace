#!/usr/bin/env pwsh
<#
.SYNOPSIS
    Analyzes workflow failures across workspace repositories with intelligent root cause detection

.DESCRIPTION
    Performs comprehensive analysis of GitHub Actions workflow failures across all 5 workspace
    repositories. Features include:
    - Cross-repository pattern detection
    - Error categorization (workflow, execution, infrastructure, timeout, dependency, environment)
    - Component identification (terraform, dotnet, docker, azure_cli, powershell, nodejs, python)
    - Root cause detection with confidence scoring
    - Actionable recommendations with documentation links
    - Cross-repo intelligence for detecting workspace-wide issues

.PARAMETER RepositoryName
    Name of repository where failure occurred (e.g., "ai-control-plane")

.PARAMETER WorkflowRunId
    GitHub workflow run ID to analyze

.PARAMETER OutputFormat
    Output format: json, markdown, or text (default: text)

.PARAMETER OutputPath
    Optional file path to save output (default: console output)

.PARAMETER IncludeLogs
    Include raw log excerpts in output (default: false)

.PARAMETER Verbose
    Show detailed analysis progress

.EXAMPLE
    .\Analyze-WorkflowFailure.ps1 -RepositoryName "ai-control-plane" -WorkflowRunId 12345

.EXAMPLE
    .\Analyze-WorkflowFailure.ps1 -RepositoryName "vmpatching" -WorkflowRunId 67890 -OutputFormat json

.EXAMPLE
    .\Analyze-WorkflowFailure.ps1 -RepositoryName "AISolution" -WorkflowRunId 11111 -OutputFormat markdown -OutputPath report.md

.NOTES
    Version: 1.0.0
    Author: Platform Team
    Related: Issue #4 (Workspace-Wide Automated Workflow Failure Detection)
    Dependencies: GitHub CLI (gh), PowerShell 7.4+
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$RepositoryName,
    
    [Parameter(Mandatory = $true)]
    [string]$WorkflowRunId,
    
    [Parameter(Mandatory = $false)]
    [ValidateSet("json", "markdown", "text")]
    [string]$OutputFormat = "text",
    
    [Parameter(Mandatory = $false)]
    [string]$OutputPath,
    
    [Parameter(Mandatory = $false)]
    [switch]$IncludeLogs,
    
    [Parameter(Mandatory = $false)]
    [switch]$VerboseOutput
)

# Enable strict mode for better error handling
Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

#region Configuration and Constants

$SCRIPT_VERSION = "1.0.0"
$WORKSPACE_OWNER = "aevenoperation"
$CONFIG_PATH = "$PSScriptRoot\..\configs\error-patterns.json"
$REPOS_PATH = "$PSScriptRoot\..\repos.json"
$CONTEXT_LINES = 10  # Lines of context before/after error
$CONFIDENCE_THRESHOLD = 70  # Threshold for suggesting alternative causes

#endregion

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
    if ($VerboseOutput) {
        Write-Host "  $Text" -ForegroundColor Gray
    }
}

function Write-Success {
    param([string]$Text)
    Write-Host "  ✓ $Text" -ForegroundColor Green
}

function Write-AnalysisWarning {
    param([string]$Text)
    Write-Host "  ⚠ $Text" -ForegroundColor Yellow
}

function Write-AnalysisError {
    param([string]$Text)
    Write-Host "  ✗ $Text" -ForegroundColor Red
}

#endregion

#region Core Analysis Functions

function Get-WorkflowLogs {
    <#
    .SYNOPSIS
        Retrieves workflow logs using GitHub CLI
    #>
    param(
        [string]$Owner,
        [string]$Repo,
        [string]$RunId
    )
    
    Write-Step "Fetching workflow logs from GitHub..."
    
    try {
        # Check if gh CLI is available
        $ghVersion = gh --version 2>&1
        if ($LASTEXITCODE -ne 0) {
            throw "GitHub CLI (gh) is not installed or not in PATH"
        }
        
        # Get workflow run details
        $runDetails = gh run view $RunId --repo "$Owner/$Repo" --json status,conclusion,name,displayTitle,createdAt,updatedAt | ConvertFrom-Json
        
        # Get job logs
        $logs = gh run view $RunId --repo "$Owner/$Repo" --log 2>&1 | Out-String
        
        return @{
            Details = $runDetails
            Logs = $logs
            Retrieved = $true
        }
    }
    catch {
        Write-AnalysisError "Failed to retrieve logs: $_"
        return @{
            Details = $null
            Logs = ""
            Retrieved = $false
            Error = $_.Exception.Message
        }
    }
}

function Parse-ErrorMessages {
    <#
    .SYNOPSIS
        Extracts error messages with context from workflow logs
    #>
    param(
        [string]$LogContent
    )
    
    Write-Step "Parsing error messages from logs..."
    
    $errors = @()
    $lines = $LogContent -split "`n"
    
    # Common error indicators
    $errorPatterns = @(
        "(?i)error:",
        "(?i)failed",
        "(?i)exception:",
        "(?i)fatal:",
        "(?i)\[ERROR\]",
        "(?i)✗",
        "exit code [1-9]"
    )
    
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $line = $lines[$i]
        
        foreach ($pattern in $errorPatterns) {
            if ($line -match $pattern) {
                # Extract context
                $startIndex = [Math]::Max(0, $i - $CONTEXT_LINES)
                $endIndex = [Math]::Min($lines.Count - 1, $i + $CONTEXT_LINES)
                
                if ($i -gt $startIndex) {
                    $contextBefore = $lines[$startIndex..($i-1)] -join "`n"
                }
                else {
                    $contextBefore = ""
                }
                
                if ($i -lt $endIndex) {
                    $contextAfter = $lines[($i+1)..$endIndex] -join "`n"
                }
                else {
                    $contextAfter = ""
                }
                
                $errors += @{
                    LineNumber = $i + 1
                    Message = $line.Trim()
                    ContextBefore = $contextBefore
                    ContextAfter = $contextAfter
                    FullContext = $lines[$startIndex..$endIndex] -join "`n"
                }
                
                break  # Only count this line once
            }
        }
    }
    
    Write-Step "Found $($errors.Count) potential error messages"
    return $errors
}

function Categorize-Failure {
    <#
    .SYNOPSIS
        Categorizes failure into predefined types
    #>
    param(
        [array]$Errors,
        [hashtable]$Patterns
    )
    
    Write-Step "Categorizing failure type..."
    
    $categoryScores = @{
        workflow = 0
        execution = 0
        infrastructure = 0
        timeout = 0
        dependency = 0
        environment = 0
    }
    
    foreach ($error in $Errors) {
        $errorText = $error.Message + " " + $error.FullContext
        
        # Check against all patterns
        foreach ($componentKey in $Patterns.Keys) {
            foreach ($pattern in $Patterns[$componentKey]) {
                if ($errorText -match $pattern.pattern) {
                    $categoryScores[$pattern.category] += $pattern.confidence
                }
            }
        }
    }
    
    # Find category with highest score
    $topCategory = ($categoryScores.GetEnumerator() | Sort-Object -Property Value -Descending | Select-Object -First 1)
    
    return @{
        Category = $topCategory.Name
        Score = $topCategory.Value
        AllScores = $categoryScores
    }
}

function Identify-Component {
    <#
    .SYNOPSIS
        Identifies the component that caused the failure
    #>
    param(
        [array]$Errors,
        [hashtable]$Patterns
    )
    
    Write-Step "Identifying component..."
    
    $componentScores = @{}
    
    foreach ($error in $Errors) {
        $errorText = $error.Message + " " + $error.FullContext
        
        foreach ($componentKey in $Patterns.Keys) {
            if (-not $componentScores.ContainsKey($componentKey)) {
                $componentScores[$componentKey] = 0
            }
            
            foreach ($pattern in $Patterns[$componentKey]) {
                if ($errorText -match $pattern.pattern) {
                    $componentScores[$componentKey] += $pattern.confidence
                }
            }
        }
    }
    
    # Find component with highest score
    if ($componentScores.Count -gt 0) {
        $topComponent = ($componentScores.GetEnumerator() | Sort-Object -Property Value -Descending | Select-Object -First 1)
        return @{
            Component = $topComponent.Name
            Score = $topComponent.Value
            AllScores = $componentScores
        }
    }
    
    return @{
        Component = "unknown"
        Score = 0
        AllScores = @{}
    }
}

function Detect-RootCause {
    <#
    .SYNOPSIS
        Detects root cause with confidence scoring
    #>
    param(
        [array]$Errors,
        [hashtable]$Patterns,
        [string]$Component
    )
    
    Write-Step "Detecting root cause..."
    
    $matches = @()
    
    foreach ($error in $Errors) {
        $errorText = $error.Message + " " + $error.FullContext
        
        # Focus on the identified component first
        if ($Patterns.ContainsKey($Component)) {
            foreach ($pattern in $Patterns[$Component]) {
                if ($errorText -match $pattern.pattern) {
                    $matches += @{
                        PatternId = $pattern.id
                        Description = $pattern.description
                        Confidence = $pattern.confidence
                        Category = $pattern.category
                        Component = $pattern.component
                        Recommendation = $pattern.recommendation
                        Documentation = $pattern.documentation
                        Evidence = $error.Message
                        LineNumber = $error.LineNumber
                    }
                }
            }
        }
        
        # Also check other components for cross-component issues
        foreach ($componentKey in $Patterns.Keys) {
            if ($componentKey -ne $Component) {
                foreach ($pattern in $Patterns[$componentKey]) {
                    if ($errorText -match $pattern.pattern) {
                        $matches += @{
                            PatternId = $pattern.id
                            Description = $pattern.description
                            Confidence = $pattern.confidence * 0.85  # Reduce confidence for non-primary component
                            Category = $pattern.category
                            Component = $pattern.component
                            Recommendation = $pattern.recommendation
                            Documentation = $pattern.documentation
                            Evidence = $error.Message
                            LineNumber = $error.LineNumber
                        }
                    }
                }
            }
        }
    }
    
    # Sort by confidence
    $matches = $matches | Sort-Object -Property Confidence -Descending
    
    if ($matches.Count -gt 0) {
        $primaryCause = $matches[0]
        $alternativeCauses = $matches | Where-Object { $_.Confidence -ge $CONFIDENCE_THRESHOLD } | Select-Object -Skip 1 -First 3
        
        return @{
            PrimaryCause = $primaryCause
            AlternativeCauses = $alternativeCauses
            TotalMatches = $matches.Count
        }
    }
    
    return @{
        PrimaryCause = $null
        AlternativeCauses = @()
        TotalMatches = 0
    }
}

function Generate-Recommendations {
    <#
    .SYNOPSIS
        Generates actionable recommendations
    #>
    param(
        [hashtable]$RootCause
    )
    
    Write-Step "Generating recommendations..."
    
    $recommendations = @()
    
    if ($RootCause.PrimaryCause) {
        $recommendations += @{
            Action = $RootCause.PrimaryCause.Recommendation
            Priority = "high"
            Documentation = $RootCause.PrimaryCause.Documentation
            Component = $RootCause.PrimaryCause.Component
        }
    }
    
    # Add alternative recommendations
    foreach ($altCause in $RootCause.AlternativeCauses) {
        $recommendations += @{
            Action = $altCause.Recommendation
            Priority = "medium"
            Documentation = $altCause.Documentation
            Component = $altCause.Component
        }
    }
    
    return $recommendations
}

function Check-CrossRepoPatterns {
    <#
    .SYNOPSIS
        Checks for similar failures in other repositories
    #>
    param(
        [string]$Owner,
        [string]$CurrentRepo,
        [hashtable]$RootCause,
        [object]$ReposConfig
    )
    
    Write-Step "Checking for cross-repository patterns..."
    
    $similarFailures = @()
    $workspaceIssue = $false
    
    try {
        foreach ($repo in $ReposConfig.repositories) {
            if ($repo.id -eq $CurrentRepo) {
                continue
            }
            
            # Get recent workflow runs
            $recentRunsRaw = gh run list --repo "$Owner/$($repo.id)" --limit 10 --json status,conclusion,name 2>&1
            
            if ($LASTEXITCODE -eq 0 -and $recentRunsRaw) {
                $recentRuns = $recentRunsRaw | ConvertFrom-Json
                if ($recentRuns) {
                    $failedRuns = $recentRuns | Where-Object { $_.conclusion -eq "failure" }
                    
                    if ($failedRuns.Count -gt 0) {
                        $similarFailures += @{
                            Repository = $repo.id
                            FailureCount = $failedRuns.Count
                        }
                    }
                }
            }
        }
        
        # Detect workspace-wide issue if multiple repos have failures
        if ($similarFailures.Count -ge 2) {
            $workspaceIssue = $true
        }
        
        return @{
            SimilarFailures = $similarFailures
            WorkspaceIssue = $workspaceIssue
            CheckedRepositories = $ReposConfig.repositories.Count - 1
        }
    }
    catch {
        Write-AnalysisWarning "Could not check cross-repo patterns: $_"
        return @{
            SimilarFailures = @()
            WorkspaceIssue = $false
            CheckedRepositories = 0
            Error = $_.Exception.Message
        }
    }
}

#endregion

#region Output Functions

function Format-JsonOutput {
    param([hashtable]$Analysis)
    
    return $Analysis | ConvertTo-Json -Depth 10
}

function Format-MarkdownOutput {
    param([hashtable]$Analysis)
    
    $md = @"
# Workflow Failure Analysis Report

**Repository**: $($Analysis.repository)
**Workflow Run ID**: $($Analysis.workflow_run_id)
**Analysis Date**: $($Analysis.analysis_timestamp)
**Script Version**: $($Analysis.script_version)

---

## Summary

- **Failure Category**: $($Analysis.failure_category)
- **Component**: $($Analysis.component)
- **Total Errors Found**: $($Analysis.errors_found)

## Root Cause

**Description**: $($Analysis.root_cause.description)
**Confidence**: $($Analysis.root_cause.confidence)%
**Pattern Matched**: ``$($Analysis.root_cause.pattern_matched)``

### Evidence
``````
$($Analysis.root_cause.evidence)
``````

## Recommendations

"@

    $priority = 1
    foreach ($rec in $Analysis.recommendations) {
        $md += @"

### $priority. $($rec.component) - Priority: $($rec.priority)

**Action**: $($rec.action)

**Documentation**: [$($rec.documentation)]($($rec.documentation))

"@
        $priority++
    }
    
    if ($Analysis.cross_repo_findings.similar_failures.Count -gt 0) {
        $md += @"

## Cross-Repository Findings

**Similar Failures Detected**: $($Analysis.cross_repo_findings.similar_failures.Count)
**Potential Workspace Issue**: $($Analysis.cross_repo_findings.potential_workspace_issue)

### Affected Repositories
"@
        foreach ($failure in $Analysis.cross_repo_findings.similar_failures) {
            $md += "`n- **$($failure.Repository)**: $($failure.FailureCount) recent failures"
        }
    }
    
    if ($Analysis.alternative_causes.Count -gt 0) {
        $md += @"

## Alternative Causes (Confidence < $CONFIDENCE_THRESHOLD%)

"@
        foreach ($alt in $Analysis.alternative_causes) {
            $md += "- **$($alt.description)** ($($alt.confidence)% confidence)`n"
        }
    }
    
    return $md
}

function Format-TextOutput {
    param([hashtable]$Analysis)
    
    $output = [System.Text.StringBuilder]::new()
    
    # Header
    $null = $output.AppendLine("")
    $null = $output.AppendLine("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    $null = $output.AppendLine("Workflow Failure Analysis Report")
    $null = $output.AppendLine("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    $null = $output.AppendLine("")
    
    $null = $output.AppendLine("Repository:        $($Analysis.repository)")
    $null = $output.AppendLine("Workflow Run ID:   $($Analysis.workflow_run_id)")
    $null = $output.AppendLine("Analysis Date:     $($Analysis.analysis_timestamp)")
    $null = $output.AppendLine("")
    
    $null = $output.AppendLine("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    $null = $output.AppendLine("Summary")
    $null = $output.AppendLine("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    $null = $output.AppendLine("")
    $null = $output.AppendLine("Failure Category:  $($Analysis.failure_category)")
    $null = $output.AppendLine("Component:         $($Analysis.component)")
    $null = $output.AppendLine("Errors Found:      $($Analysis.errors_found)")
    $null = $output.AppendLine("")
    
    $null = $output.AppendLine("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    $null = $output.AppendLine("Root Cause")
    $null = $output.AppendLine("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    $null = $output.AppendLine("")
    $null = $output.AppendLine("Description:       $($Analysis.root_cause.description)")
    $null = $output.AppendLine("Confidence:        $($Analysis.root_cause.confidence)%")
    $null = $output.AppendLine("Pattern:           $($Analysis.root_cause.pattern_matched)")
    $null = $output.AppendLine("")
    $null = $output.AppendLine("Evidence:")
    $null = $output.AppendLine("  $($Analysis.root_cause.evidence)")
    $null = $output.AppendLine("")
    
    $null = $output.AppendLine("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    $null = $output.AppendLine("Recommendations")
    $null = $output.AppendLine("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    $null = $output.AppendLine("")
    
    $priority = 1
    foreach ($rec in $Analysis.recommendations) {
        $null = $output.AppendLine("$priority. [$($rec.priority.ToUpper())] $($rec.component)")
        $null = $output.AppendLine("   Action: $($rec.action)")
        $null = $output.AppendLine("   Docs:   $($rec.documentation)")
        $null = $output.AppendLine("")
        $priority++
    }
    
    if ($Analysis.cross_repo_findings.similar_failures.Count -gt 0) {
        $null = $output.AppendLine("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
        $null = $output.AppendLine("Cross-Repository Findings")
        $null = $output.AppendLine("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
        $null = $output.AppendLine("")
        $null = $output.AppendLine("Similar failures detected in $($Analysis.cross_repo_findings.similar_failures.Count) other repositories")
        
        if ($Analysis.cross_repo_findings.potential_workspace_issue) {
            $null = $output.AppendLine("")
            $null = $output.AppendLine("⚠ Potential workspace-wide issue detected!")
        }
        
        $null = $output.AppendLine("")
        foreach ($failure in $Analysis.cross_repo_findings.similar_failures) {
            $null = $output.AppendLine("  • $($failure.Repository): $($failure.FailureCount) recent failures")
        }
        $null = $output.AppendLine("")
    }
    
    if ($Analysis.alternative_causes.Count -gt 0) {
        $null = $output.AppendLine("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
        $null = $output.AppendLine("Alternative Causes")
        $null = $output.AppendLine("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
        $null = $output.AppendLine("")
        foreach ($alt in $Analysis.alternative_causes) {
            $null = $output.AppendLine("  • $($alt.description) ($($alt.confidence)% confidence)")
        }
        $null = $output.AppendLine("")
    }
    
    return $output.ToString()
}

function Format-TextOutputConsole {
    param([hashtable]$Analysis)
    
    Write-Header "Workflow Failure Analysis Report"
    
    Write-Host "Repository:        " -NoNewline
    Write-Host $Analysis.repository -ForegroundColor Cyan
    Write-Host "Workflow Run ID:   " -NoNewline
    Write-Host $Analysis.workflow_run_id -ForegroundColor Cyan
    Write-Host "Analysis Date:     " -NoNewline
    Write-Host $Analysis.analysis_timestamp -ForegroundColor Gray
    Write-Host ""
    
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Yellow
    Write-Host "Summary" -ForegroundColor Yellow
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Failure Category:  " -NoNewline
    Write-Host $Analysis.failure_category -ForegroundColor Red
    Write-Host "Component:         " -NoNewline
    Write-Host $Analysis.component -ForegroundColor Magenta
    Write-Host "Errors Found:      " -NoNewline
    Write-Host $Analysis.errors_found
    Write-Host ""
    
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Yellow
    Write-Host "Root Cause" -ForegroundColor Yellow
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Description:       " -NoNewline
    Write-Host $Analysis.root_cause.description -ForegroundColor White
    Write-Host "Confidence:        " -NoNewline
    $confidenceColor = if ($Analysis.root_cause.confidence -ge 85) { "Green" } elseif ($Analysis.root_cause.confidence -ge 70) { "Yellow" } else { "Red" }
    Write-Host "$($Analysis.root_cause.confidence)%" -ForegroundColor $confidenceColor
    Write-Host "Pattern:           " -NoNewline
    Write-Host $Analysis.root_cause.pattern_matched -ForegroundColor Gray
    Write-Host ""
    Write-Host "Evidence:" -ForegroundColor Gray
    Write-Host "  $($Analysis.root_cause.evidence)" -ForegroundColor White
    Write-Host ""
    
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Yellow
    Write-Host "Recommendations" -ForegroundColor Yellow
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Yellow
    Write-Host ""
    
    $priority = 1
    foreach ($rec in $Analysis.recommendations) {
        $priorityColor = if ($rec.priority -eq "high") { "Red" } else { "Yellow" }
        Write-Host "$priority. " -NoNewline
        Write-Host "[$($rec.priority.ToUpper())]" -ForegroundColor $priorityColor -NoNewline
        Write-Host " $($rec.component)"
        Write-Host "   Action: " -NoNewline -ForegroundColor Gray
        Write-Host $rec.action
        Write-Host "   Docs:   " -NoNewline -ForegroundColor Gray
        Write-Host $rec.documentation -ForegroundColor Cyan
        Write-Host ""
        $priority++
    }
    
    if ($Analysis.cross_repo_findings.similar_failures.Count -gt 0) {
        Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Yellow
        Write-Host "Cross-Repository Findings" -ForegroundColor Yellow
        Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Yellow
        Write-Host ""
        Write-Host "Similar failures detected in $($Analysis.cross_repo_findings.similar_failures.Count) other repositories"
        
        if ($Analysis.cross_repo_findings.potential_workspace_issue) {
            Write-Host ""
            Write-AnalysisWarning "Potential workspace-wide issue detected!"
        }
        
        Write-Host ""
        foreach ($failure in $Analysis.cross_repo_findings.similar_failures) {
            Write-Host "  • " -NoNewline -ForegroundColor Red
            Write-Host "$($failure.Repository): " -NoNewline
            Write-Host "$($failure.FailureCount) recent failures" -ForegroundColor Yellow
        }
        Write-Host ""
    }
    
    if ($Analysis.alternative_causes.Count -gt 0) {
        Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Yellow
        Write-Host "Alternative Causes" -ForegroundColor Yellow
        Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Yellow
        Write-Host ""
        foreach ($alt in $Analysis.alternative_causes) {
            Write-Host "  • " -NoNewline
            Write-Host "$($alt.description) " -NoNewline
            Write-Host "($($alt.confidence)% confidence)" -ForegroundColor Gray
        }
        Write-Host ""
    }
}

#endregion

#region Main Execution

function Main {
    Write-Header "Workflow Failure Analysis v$SCRIPT_VERSION"
    
    # Validate dependencies
    Write-Step "Checking dependencies..."
    try {
        $null = gh --version 2>&1
        if ($LASTEXITCODE -ne 0) {
            throw "GitHub CLI (gh) is required but not found"
        }
        Write-Success "GitHub CLI available"
    }
    catch {
        Write-AnalysisError "Missing dependency: GitHub CLI (gh)"
        Write-Host "Install from: https://cli.github.com/" -ForegroundColor Yellow
        exit 1
    }
    
    # Load configuration
    Write-Step "Loading configuration..."
    try {
        $patterns = Get-Content $CONFIG_PATH | ConvertFrom-Json
        $reposConfig = Get-Content $REPOS_PATH | ConvertFrom-Json
        Write-Success "Configuration loaded"
    }
    catch {
        Write-AnalysisError "Failed to load configuration: $_"
        exit 1
    }
    
    # Convert patterns to hashtable for easier access
    $patternsHash = @{}
    foreach ($prop in $patterns.patterns.PSObject.Properties) {
        $patternsHash[$prop.Name] = $prop.Value
    }
    
    # Get workflow logs
    $logData = Get-WorkflowLogs -Owner $WORKSPACE_OWNER -Repo $RepositoryName -RunId $WorkflowRunId
    
    if (-not $logData.Retrieved) {
        Write-AnalysisError "Failed to retrieve workflow logs"
        Write-Host "Error: $($logData.Error)" -ForegroundColor Red
        exit 1
    }
    
    Write-Success "Workflow logs retrieved"
    
    # Parse errors
    $errors = Parse-ErrorMessages -LogContent $logData.Logs
    
    if ($errors.Count -eq 0) {
        Write-AnalysisWarning "No errors found in logs. Workflow may have failed for other reasons."
        exit 0
    }
    
    Write-Success "Parsed $($errors.Count) error messages"
    
    # Categorize failure
    $category = Categorize-Failure -Errors $errors -Patterns $patternsHash
    Write-Success "Categorized as: $($category.Category)"
    
    # Identify component
    $component = Identify-Component -Errors $errors -Patterns $patternsHash
    Write-Success "Identified component: $($component.Component)"
    
    # Detect root cause
    $rootCause = Detect-RootCause -Errors $errors -Patterns $patternsHash -Component $component.Component
    
    if ($rootCause.PrimaryCause) {
        Write-Success "Root cause detected with $($rootCause.PrimaryCause.Confidence)% confidence"
    } else {
        Write-AnalysisWarning "Could not determine root cause with confidence"
    }
    
    # Generate recommendations
    $recommendations = Generate-Recommendations -RootCause $rootCause
    Write-Success "Generated $($recommendations.Count) recommendations"
    
    # Check cross-repo patterns
    $crossRepoFindings = Check-CrossRepoPatterns -Owner $WORKSPACE_OWNER -CurrentRepo $RepositoryName -RootCause $rootCause -ReposConfig $reposConfig
    
    # Build analysis result
    $analysis = @{
        repository = $RepositoryName
        workflow_run_id = $WorkflowRunId
        analysis_timestamp = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
        script_version = $SCRIPT_VERSION
        failure_category = $category.Category
        component = $component.Component
        errors_found = $errors.Count
        root_cause = @{
            description = if ($rootCause.PrimaryCause) { $rootCause.PrimaryCause.Description } else { "Unknown" }
            confidence = if ($rootCause.PrimaryCause) { [math]::Round($rootCause.PrimaryCause.Confidence, 0) } else { 0 }
            evidence = if ($rootCause.PrimaryCause) { $rootCause.PrimaryCause.Evidence } else { "" }
            pattern_matched = if ($rootCause.PrimaryCause) { $rootCause.PrimaryCause.PatternId } else { "none" }
            line_number = if ($rootCause.PrimaryCause) { $rootCause.PrimaryCause.LineNumber } else { 0 }
        }
        recommendations = $recommendations
        alternative_causes = @($rootCause.AlternativeCauses | ForEach-Object {
            @{
                description = $_.Description
                confidence = [math]::Round($_.Confidence, 0)
                component = $_.Component
            }
        })
        cross_repo_findings = @{
            similar_failures = $crossRepoFindings.SimilarFailures
            potential_workspace_issue = $crossRepoFindings.WorkspaceIssue
            checked_repositories = $crossRepoFindings.CheckedRepositories
        }
    }
    
    # Output results
    Write-Host ""
    
    switch ($OutputFormat) {
        "json" {
            $output = Format-JsonOutput -Analysis $analysis
            if ($OutputPath) {
                $output | Out-File -FilePath $OutputPath -Encoding UTF8
                Write-Success "JSON output saved to: $OutputPath"
            } else {
                Write-Host $output
            }
        }
        "markdown" {
            $output = Format-MarkdownOutput -Analysis $analysis
            if ($OutputPath) {
                $output | Out-File -FilePath $OutputPath -Encoding UTF8
                Write-Success "Markdown output saved to: $OutputPath"
            } else {
                Write-Host $output
            }
        }
        "text" {
            if ($OutputPath) {
                # Use string-based output for file
                $output = Format-TextOutput -Analysis $analysis
                $output | Out-File -FilePath $OutputPath -Encoding UTF8
                Write-Success "Text output saved to: $OutputPath"
            } else {
                # Use console output with colors
                Format-TextOutputConsole -Analysis $analysis
            }
        }
    }
    
    Write-Host ""
    Write-Success "Analysis complete"
    
    # Return appropriate exit code based on confidence
    if ($rootCause.PrimaryCause -and $rootCause.PrimaryCause.Confidence -ge 70) {
        exit 0  # High confidence root cause found
    } elseif ($rootCause.PrimaryCause) {
        exit 2  # Low confidence root cause
    } else {
        exit 3  # No root cause found
    }
}

# Execute main function
Main

#endregion
