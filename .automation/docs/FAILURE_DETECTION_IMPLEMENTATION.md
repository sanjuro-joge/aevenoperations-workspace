# Workspace-Wide Failure Detection Implementation Plan

**Version**: 1.0  
**Last Updated**: 2025-12-15  
**Status**: Planning  
**Epic**: [#277](https://github.com/aevenoperation/ai-control-plane/issues/277)

## Overview

This document provides the comprehensive implementation plan for deploying automated workflow failure detection, root cause analysis, and issue management across the entire AI Control Plane Workspace.

### Scope

All workspace repositories will have centralized failure detection:
- `ai-control-plane` - Core governance platform
- `AISolution` - Foundation platform (parent)
- `ai-control-plane-ui` - Frontend application
- `vmpatching` - Operations platform
- `control-plane-docs-service` - Documentation service

### Architecture Principles

1. **Centralized Implementation**: All automation lives in workspace root `.automation/` directory
2. **Repository-Specific Configuration**: Per-repo settings in `.automation/repos.json`
3. **Reusable Components**: Shared scripts and workflows across all repositories
4. **Cross-Repository Intelligence**: Correlate failures across multiple repos
5. **Zero Per-Repo Maintenance**: No per-repository workflow duplication

---

## Phase 1: Workspace-Level Monitoring Workflow

**Timeline**: Week 1 (Dec 16-20, 2025)  
**Issue**: [#278](https://github.com/aevenoperation/ai-control-plane/issues/278)

### Objective
Create a centralized GitHub Actions workflow that monitors all workspace repositories for workflow failures.

### Implementation

#### 1.1 Create Monitoring Workflow

**File**: `.automation/workflows/monitor-workflow-failures.yml`

```yaml
name: Monitor Workspace Workflow Failures

on:
  # Monitor all workflow runs across workspace repositories
  workflow_run:
    workflows: ['*']  # Monitor all workflows
    types:
      - completed

  # Manual trigger for testing
  workflow_dispatch:
    inputs:
      repository:
        description: 'Repository to test (leave empty for all)'
        required: false
        type: string

permissions:
  issues: write
  contents: read
  actions: read

jobs:
  detect-failure:
    name: Detect and Process Failure
    runs-on: ubuntu-latest
    if: ${{ github.event.workflow_run.conclusion == 'failure' }}
    
    steps:
      - name: Checkout Workspace
        uses: actions/checkout@v4
        with:
          repository: aevenoperation/aevenoperation
          token: ${{ secrets.WORKSPACE_PAT }}
      
      - name: Load Repository Configuration
        id: load-config
        shell: pwsh
        run: |
          $config = Get-Content '.automation/repos.json' | ConvertFrom-Json
          $repoId = "${{ github.repository }}" -replace 'aevenoperation/', ''
          $repoConfig = $config.repositories | Where-Object { $_.id -eq $repoId }
          
          if (-not $repoConfig.automation.failure_detection.enabled) {
            Write-Host "Failure detection disabled for $repoId"
            echo "enabled=false" >> $env:GITHUB_OUTPUT
            exit 0
          }
          
          echo "enabled=true" >> $env:GITHUB_OUTPUT
          echo "repo_id=$repoId" >> $env:GITHUB_OUTPUT
          echo "config=$($repoConfig.automation.failure_detection | ConvertTo-Json -Compress)" >> $env:GITHUB_OUTPUT
      
      - name: Download Workflow Logs
        if: steps.load-config.outputs.enabled == 'true'
        uses: actions/download-artifact@v4
        continue-on-error: true
        with:
          name: workflow-logs
          path: ./logs
      
      - name: Analyze Failure Root Cause
        if: steps.load-config.outputs.enabled == 'true'
        id: analyze
        shell: pwsh
        run: |
          # Call centralized analysis script
          ./.automation/scripts/Analyze-WorkflowFailure.ps1 `
            -WorkflowName "${{ github.event.workflow_run.name }}" `
            -RunId "${{ github.event.workflow_run.id }}" `
            -Repository "${{ github.repository }}" `
            -LogPath "./logs" `
            -ConfigJson '${{ steps.load-config.outputs.config }}'
      
      - name: Check for Duplicate Issues
        if: steps.load-config.outputs.enabled == 'true'
        id: deduplicate
        uses: actions/github-script@v7
        with:
          script: |
            const analysis = JSON.parse('${{ steps.analyze.outputs.analysis }}');
            const config = JSON.parse('${{ steps.load-config.outputs.config }}');
            
            // Search for existing issues with same signature
            const query = `repo:${{ github.repository }} is:issue is:open label:workflow-failure "${analysis.workflow_name}" "${analysis.error_pattern}"`;
            const existing = await github.rest.search.issuesAndPullRequests({ q: query });
            
            if (existing.data.total_count > 0) {
              console.log(`Found ${existing.data.total_count} duplicate issue(s)`);
              core.setOutput('duplicate', 'true');
              core.setOutput('duplicate_issue', existing.data.items[0].number);
              return;
            }
            
            core.setOutput('duplicate', 'false');
      
      - name: Create GitHub Issue
        if: steps.load-config.outputs.enabled == 'true' && steps.deduplicate.outputs.duplicate == 'false'
        uses: actions/github-script@v7
        with:
          github-token: ${{ secrets.WORKSPACE_PAT }}
          script: |
            const analysis = JSON.parse('${{ steps.analyze.outputs.analysis }}');
            const config = JSON.parse('${{ steps.load-config.outputs.config }}');
            
            const labels = ['workflow-failure', `severity-${analysis.severity}`, analysis.category];
            const assignees = config.component_assignments[analysis.component] || [];
            
            const issue = await github.rest.issues.create({
              owner: context.repo.owner,
              repo: '${{ steps.load-config.outputs.repo_id }}',
              title: `🔴 Workflow Failure: ${analysis.workflow_name}`,
              body: `## Workflow Failure Report
            
            **Repository**: ${{ github.repository }}
            **Workflow**: ${analysis.workflow_name}
            **Run ID**: [#${{ github.event.workflow_run.id }}](${{ github.event.workflow_run.html_url }})
            **Branch**: ${{ github.event.workflow_run.head_branch }}
            **Commit**: ${{ github.event.workflow_run.head_sha }}
            
            ### Root Cause Analysis
            
            **Category**: ${analysis.category}
            **Severity**: ${analysis.severity}
            **Confidence**: ${(analysis.confidence * 100).toFixed(0)}%
            **Component**: ${analysis.component}
            
            **Error Pattern**: 
            \`\`\`
            ${analysis.matched_pattern}
            \`\`\`
            
            **Error Message**:
            \`\`\`
            ${analysis.error_message}
            \`\`\`
            
            ### Log Excerpt
            
            \`\`\`
            ${analysis.log_excerpt}
            \`\`\`
            
            ### Recommendation
            
            ${analysis.recommendation}
            
            ---
            
            **Detected by**: Workspace Failure Detection System
            **Detection Time**: ${{ github.event.workflow_run.updated_at }}
            **Auto-generated**: Issue #277`,
              labels: labels,
              assignees: assignees
            });
            
            core.setOutput('issue_number', issue.data.number);
      
      - name: Send Slack Notification
        if: steps.load-config.outputs.enabled == 'true' && steps.deduplicate.outputs.duplicate == 'false'
        uses: slackapi/slack-github-action@v1.25.0
        with:
          webhook-url: ${{ secrets.SLACK_WEBHOOK_URL }}
          payload: |
            {
              "blocks": [
                {
                  "type": "header",
                  "text": {
                    "type": "plain_text",
                    "text": "🔴 Workflow Failure: ${{ github.event.workflow_run.name }}"
                  }
                },
                {
                  "type": "section",
                  "fields": [
                    {
                      "type": "mrkdwn",
                      "text": "*Repository:*\n${{ github.repository }}"
                    },
                    {
                      "type": "mrkdwn",
                      "text": "*Severity:*\n${{ steps.analyze.outputs.severity }}"
                    },
                    {
                      "type": "mrkdwn",
                      "text": "*Category:*\n${{ steps.analyze.outputs.category }}"
                    },
                    {
                      "type": "mrkdwn",
                      "text": "*Branch:*\n${{ github.event.workflow_run.head_branch }}"
                    }
                  ]
                },
                {
                  "type": "actions",
                  "elements": [
                    {
                      "type": "button",
                      "text": {
                        "type": "plain_text",
                        "text": "View Workflow Run"
                      },
                      "url": "${{ github.event.workflow_run.html_url }}"
                    },
                    {
                      "type": "button",
                      "text": {
                        "type": "plain_text",
                        "text": "View Issue"
                      },
                      "url": "https://github.com/${{ github.repository }}/issues/${{ steps.create-issue.outputs.issue_number }}"
                    }
                  ]
                }
              ]
            }
      
      - name: Update Metrics
        if: steps.load-config.outputs.enabled == 'true'
        shell: pwsh
        run: |
          ./.automation/scripts/Update-FailureMetrics.ps1 `
            -Repository "${{ steps.load-config.outputs.repo_id }}" `
            -Category "${{ steps.analyze.outputs.category }}" `
            -Severity "${{ steps.analyze.outputs.severity }}" `
            -Component "${{ steps.analyze.outputs.component }}" `
            -IssueNumber "${{ steps.create-issue.outputs.issue_number }}"
```

#### 1.2 Repository Access Configuration

**Required GitHub Secrets** (Organization level):
- `WORKSPACE_PAT`: Personal Access Token with permissions:
  - `repo` (full control)
  - `workflow` (trigger workflows)
  - `read:org` (read organization data)

**Webhook Configuration**:
- Each repository must have `workflow_run` webhook enabled
- Point to workspace workflow dispatcher

---

## Phase 2: Root Cause Analysis Script

**Timeline**: Week 2 (Dec 23-27, 2025)  
**Issue**: [#279](https://github.com/aevenoperation/ai-control-plane/issues/279)

### Objective
Create a reusable PowerShell script that analyzes workflow logs and detects root causes using pattern matching.

### Implementation

#### 2.1 Analysis Script

**File**: `.automation/scripts/Analyze-WorkflowFailure.ps1`

```powershell
<#
.SYNOPSIS
    Analyzes workflow failure logs to detect root causes.

.DESCRIPTION
    This script performs pattern-based analysis of GitHub Actions workflow logs
    to identify failure categories, severity, and provide recommendations.

.PARAMETER WorkflowName
    Name of the failed workflow.

.PARAMETER RunId
    GitHub Actions run ID.

.PARAMETER Repository
    Repository name (format: owner/repo).

.PARAMETER LogPath
    Path to downloaded workflow logs.

.PARAMETER ConfigJson
    JSON string containing failure detection configuration.

.OUTPUTS
    JSON object with analysis results.

.EXAMPLE
    .\Analyze-WorkflowFailure.ps1 -WorkflowName "CI/CD" -RunId 12345 -Repository "org/repo" -LogPath "./logs"
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$WorkflowName,

    [Parameter(Mandatory = $true)]
    [string]$RunId,

    [Parameter(Mandatory = $true)]
    [string]$Repository,

    [Parameter(Mandatory = $true)]
    [string]$LogPath,

    [Parameter(Mandatory = $false)]
    [string]$ConfigJson = '{}'
)

$ErrorActionPreference = 'Stop'

# Load configuration
$config = $ConfigJson | ConvertFrom-Json

# Define failure patterns
$patterns = @{
    workflow_issues = @(
        @{ Pattern = 'Invalid workflow syntax'; Confidence = 0.95; Severity = 'high' }
        @{ Pattern = 'Action .* not found'; Confidence = 0.98; Severity = 'high' }
        @{ Pattern = 'Secret .* not defined'; Confidence = 0.99; Severity = 'critical' }
        @{ Pattern = 'Permissions? (?:are )?insufficient'; Confidence = 0.97; Severity = 'high' }
    )
    
    execution_failures = @(
        @{ Pattern = 'Script exited with code \d+'; Confidence = 0.85; Severity = 'medium' }
        @{ Pattern = 'Command not found'; Confidence = 0.90; Severity = 'medium' }
        @{ Pattern = 'Error executing'; Confidence = 0.80; Severity = 'medium' }
        @{ Pattern = 'failed with exit code'; Confidence = 0.85; Severity = 'medium' }
    )
    
    infrastructure_issues = @(
        @{ Pattern = 'Forbidden|Access denied'; Confidence = 0.92; Severity = 'high' }
        @{ Pattern = 'ResourceNotFound|Not found'; Confidence = 0.88; Severity = 'medium' }
        @{ Pattern = 'Quota exceeded'; Confidence = 0.95; Severity = 'critical' }
        @{ Pattern = 'Timeout|timed out'; Confidence = 0.87; Severity = 'medium' }
    )
    
    authentication_issues = @(
        @{ Pattern = 'Unauthorized|401|403'; Confidence = 0.93; Severity = 'high' }
        @{ Pattern = 'Invalid credentials'; Confidence = 0.96; Severity = 'critical' }
        @{ Pattern = 'Token expired'; Confidence = 0.98; Severity = 'high' }
    )
}

# Component detection patterns
$componentPatterns = @{
    terraform = @('terraform', 'azurerm_', 'tfstate')
    dotnet = @('dotnet', 'MSBuild', 'csproj', 'sln')
    docker = @('docker', 'dockerfile', 'container')
    azure_cli = @('az ', 'azure-cli', 'Azure/login')
    powershell = @('pwsh', 'powershell', '.ps1')
    python = @('python', 'pip', '.py')
}

# Read log files
$logContent = ''
if (Test-Path $LogPath) {
    Get-ChildItem -Path $LogPath -Filter "*.log" -Recurse | ForEach-Object {
        $logContent += Get-Content $_.FullName -Raw
    }
}

if ([string]::IsNullOrWhiteSpace($logContent)) {
    Write-Warning "No log content found at $LogPath"
    $logContent = "No logs available"
}

# Analyze patterns
$bestMatch = $null
$bestConfidence = 0.0
$matchedCategory = 'unknown'

foreach ($category in $patterns.Keys) {
    foreach ($patternDef in $patterns[$category]) {
        if ($logContent -match $patternDef.Pattern) {
            if ($patternDef.Confidence -gt $bestConfidence) {
                $bestConfidence = $patternDef.Confidence
                $bestMatch = $patternDef
                $matchedCategory = $category -replace '_', '-'
            }
        }
    }
}

# Detect component
$detectedComponent = 'unknown'
foreach ($component in $componentPatterns.Keys) {
    foreach ($pattern in $componentPatterns[$component]) {
        if ($logContent -imatch [regex]::Escape($pattern)) {
            $detectedComponent = $component
            break
        }
    }
    if ($detectedComponent -ne 'unknown') { break }
}

# Extract error message
$errorLines = $logContent -split "`n" | Where-Object { $_ -match 'error|fail|exception' } | Select-Object -First 5
$errorMessage = ($errorLines -join "`n").Trim()
if ([string]::IsNullOrWhiteSpace($errorMessage)) {
    $errorMessage = "No specific error message found"
}

# Extract log excerpt (last 50 lines)
$logLines = $logContent -split "`n"
$excerptStart = [Math]::Max(0, $logLines.Count - 50)
$logExcerpt = ($logLines[$excerptStart..($logLines.Count - 1)] -join "`n").Trim()

# Determine severity
$severity = if ($bestMatch) { $bestMatch.Severity } else { 'medium' }

# Generate recommendation
$recommendation = switch ($matchedCategory) {
    'workflow-issues' { "Review workflow YAML syntax and configuration. Check that all actions exist and secrets are defined." }
    'execution-failures' { "Investigate script logic and command execution. Review exit codes and error handling." }
    'infrastructure-issues' { "Check Azure resource availability and permissions. Verify quotas and network connectivity." }
    'authentication-issues' { "Verify service principal credentials, token expiration, and role assignments." }
    default { "Manual investigation required. Review full workflow logs for details." }
}

# Build analysis result
$analysis = @{
    workflow_name = $WorkflowName
    run_id = $RunId
    repository = $Repository
    category = $matchedCategory
    severity = $severity
    confidence = $bestConfidence
    matched_pattern = if ($bestMatch) { $bestMatch.Pattern } else { 'No pattern matched' }
    error_message = $errorMessage
    log_excerpt = $logExcerpt
    component = $detectedComponent
    recommendation = $recommendation
    analysis_timestamp = (Get-Date).ToString('o')
}

# Output as JSON
$analysisJson = $analysis | ConvertTo-Json -Compress
Write-Host "Analysis complete:"
Write-Host $analysisJson

# Set GitHub Actions output
if ($env:GITHUB_OUTPUT) {
    Add-Content -Path $env:GITHUB_OUTPUT -Value "analysis=$analysisJson"
    Add-Content -Path $env:GITHUB_OUTPUT -Value "category=$($analysis.category)"
    Add-Content -Path $env:GITHUB_OUTPUT -Value "severity=$($analysis.severity)"
    Add-Content -Path $env:GITHUB_OUTPUT -Value "component=$($analysis.component)"
}

return $analysis
```

---

## Phase 3: Configuration Extension

**Timeline**: Week 3 (Dec 30, 2025 - Jan 3, 2026)  
**Issue**: [#280](https://github.com/aevenoperation/ai-control-plane/issues/280)

### Objective
Extend `.automation/repos.json` with failure detection configuration for each repository.

### Implementation

See Step 3 below for complete repos.json schema update.

---

## Phase 4: Notifications and Dashboard

**Timeline**: Week 3-4 (Dec 30, 2025 - Jan 10, 2026)  
**Issues**: [#281](https://github.com/aevenoperation/ai-control-plane/issues/281), [#282](https://github.com/aevenoperation/ai-control-plane/issues/282)

### 4.1 Slack/Teams Notifications

Already integrated in Phase 1 workflow (see `Send Slack Notification` step).

**Configuration Requirements**:
- Organization secret: `SLACK_WEBHOOK_URL`
- Per-repository channel routing in repos.json
- Severity-based notification batching

### 4.2 Metrics Dashboard

**File**: `.automation/scripts/Update-FailureMetrics.ps1`

```powershell
<#
.SYNOPSIS
    Updates failure metrics for dashboard visualization.

.DESCRIPTION
    Records failure events to JSON metrics file for dashboard aggregation.
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$Repository,

    [Parameter(Mandatory = $true)]
    [string]$Category,

    [Parameter(Mandatory = $true)]
    [string]$Severity,

    [Parameter(Mandatory = $true)]
    [string]$Component,

    [Parameter(Mandatory = $false)]
    [string]$IssueNumber = ''
)

$metricsPath = './.automation/data/failure-metrics.json'

# Load existing metrics
$metrics = if (Test-Path $metricsPath) {
    Get-Content $metricsPath | ConvertFrom-Json
} else {
    @{ failures = @() }
}

# Add new failure record
$metrics.failures += @{
    timestamp = (Get-Date).ToString('o')
    repository = $Repository
    category = $Category
    severity = $Severity
    component = $Component
    issue_number = $IssueNumber
}

# Save metrics
$metrics | ConvertTo-Json -Depth 10 | Set-Content $metricsPath

Write-Host "✅ Metrics updated for $Repository"
```

**Dashboard** (GitHub Pages):
- Location: `docs/dashboard/index.html`
- Technology: HTML5 + D3.js + Bootstrap
- Data Source: `.automation/data/failure-metrics.json` via GitHub API
- Features:
  - Multi-repository trend charts
  - Category/severity breakdown
  - Component-wise analysis
  - MTTR/MTTD calculations
  - Repository comparison

---

## Testing Strategy

### Unit Testing
- Test `Analyze-WorkflowFailure.ps1` with sample logs
- Validate pattern matching accuracy
- Test configuration parsing

### Integration Testing
- Trigger test failures in dev branches
- Verify issue creation
- Confirm Slack notifications
- Validate metrics recording

### Cross-Repository Testing
- Test with failures from different repositories
- Verify repository-specific configuration application
- Confirm dashboard aggregation

---

## Rollout Plan

### Week 1: Pilot (ai-control-plane only)
1. Deploy monitoring workflow
2. Configure ai-control-plane in repos.json
3. Monitor for 3 days
4. Collect feedback

### Week 2: Expand to AISolution
1. Add AISolution configuration
2. Test cross-repo monitoring
3. Validate dashboard aggregation

### Week 3: Full Workspace Rollout
1. Configure remaining repositories
2. Enable production notifications
3. Launch dashboard
4. Document lessons learned

---

## Success Metrics

- ✅ Issue created within 2 minutes of failure detection (100% compliance)
- ✅ Root cause detection accuracy >90% (measured over 30 days)
- ✅ Zero duplicate issues (100% deduplication rate)
- ✅ Slack notifications <1 minute for critical failures
- ✅ Dashboard displays data from all 5 repositories
- ✅ Cross-repo failure patterns identified (at least 1 pattern/week)
- ✅ MTTR reduced by 25% (baseline: current manual process)

---

## Maintenance and Operations

### Weekly Tasks
- Review failure metrics
- Update pattern library based on new failure types
- Adjust severity thresholds

### Monthly Tasks
- Analyze MTTR/MTTD trends
- Update component assignments
- Review and close resolved issues

### Quarterly Tasks
- Performance review of failure detection system
- Update documentation
- Train team on new patterns

---

## References

- Epic: [#277](https://github.com/aevenoperation/ai-control-plane/issues/277)
- Workspace Automation Guide: [.automation/AUTOMATION_GUIDE.md](../AUTOMATION_GUIDE.md)
- Repository Configuration: [.automation/repos.json](../repos.json)
- GitHub Actions Documentation: https://docs.github.com/actions

---

**Status**: ✅ Planning Complete - Ready for Implementation

**Next Action**: Begin Phase 1 implementation (monitoring workflow)
