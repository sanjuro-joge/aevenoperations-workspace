# Runbook: Workspace-Wide Failure Detection Implementation

**Navigation**: [Home](../../Home) > [Operations](../../Operations) > [Runbooks](../../Operations#runbooks) > Failure Detection

> **Last Reviewed**: 2026-01-05 | **Owner**: @ops-team

> **Source**: Migrated from `.automation/docs/FAILURE_DETECTION_IMPLEMENTATION.md`  
> **Migration Date**: 2026-01-05

## Overview

**Purpose**: Deploy automated workflow failure detection, root cause analysis, and issue management across the entire AI Control Plane Workspace  
**When to use**: When setting up or updating the failure detection system across all workspace repositories  
**Time required**: 2-4 weeks for full implementation across all phases

**Scope**: All workspace repositories will have centralized failure detection:
- `ai-control-plane` - Core governance platform
- `AISolution` - Foundation platform (parent)
- `ai-control-plane-ui` - Frontend application
- `vmpatching` - Operations platform
- `control-plane-docs-service` - Documentation service

**Epic**: [#277](https://github.com/aevenoperation/ai-control-plane/issues/277)

## Prerequisites

- [ ] Access to aevenoperation GitHub organization with admin permissions
- [ ] Permission level: Repository Admin or Organization Owner
- [ ] Required tools:
  - PowerShell 7+
  - GitHub CLI (`gh`) installed and authenticated
  - Git configured with write access
  - Text editor (VS Code recommended)
- [ ] GitHub Secrets configured:
  - `WORKSPACE_PAT` - Personal Access Token with repo, workflow, and read:org permissions
  - `SLACK_WEBHOOK_URL` - Slack webhook for notifications (optional)

## Architecture Principles

The implementation follows these key principles:
1. **Centralized Implementation**: All automation lives in workspace root `.automation/` directory
2. **Repository-Specific Configuration**: Per-repo settings in `.automation/repos.json`
3. **Reusable Components**: Shared scripts and workflows across all repositories
4. **Cross-Repository Intelligence**: Correlate failures across multiple repos
5. **Zero Per-Repo Maintenance**: No per-repository workflow duplication

## Procedure

### Phase 1: Workspace-Level Monitoring Workflow

**Timeline**: Week 1  
**Issue**: [#278](https://github.com/aevenoperation/ai-control-plane/issues/278)  
**Objective**: Create a centralized GitHub Actions workflow that monitors all workspace repositories for workflow failures

#### Step 1.1: Create Monitoring Workflow

**Objective**: Set up the main failure detection workflow

```bash
# Navigate to workspace root
cd /path/to/ai-control-plane-workspace

# Create workflow directory if it doesn't exist
mkdir -p .automation/workflows

# Create the monitoring workflow file
# See full workflow YAML in source repository
```

**Expected output**: Workflow file created at `.automation/workflows/monitor-workflow-failures.yml`  
**If it fails**: Ensure you have write permissions to the repository and the directory exists

#### Step 1.2: Configure Repository Access

**Objective**: Set up GitHub secrets and webhook configuration

```bash
# Add organization-level secret (requires org admin)
gh secret set WORKSPACE_PAT --org aevenoperation --body "YOUR_PAT_TOKEN"

# Verify secret is set
gh secret list --org aevenoperation | grep WORKSPACE_PAT
```

**Expected output**: Secret `WORKSPACE_PAT` appears in the list  
**If it fails**: 
- Verify you have organization admin permissions
- Check that the PAT token has correct scopes: `repo`, `workflow`, `read:org`
- Ensure the token hasn't expired

### Phase 2: Root Cause Analysis Script

**Timeline**: Week 2  
**Issue**: [#279](https://github.com/aevenoperation/ai-control-plane/issues/279)  
**Objective**: Create a reusable PowerShell script that analyzes workflow logs and detects root causes

#### Step 2.1: Create Analysis Script

**Objective**: Implement the pattern-based log analysis script

The analysis script (`.automation/scripts/Analyze-WorkflowFailure.ps1`) performs pattern-based analysis of GitHub Actions workflow logs to identify:
- Failure categories (workflow issues, execution failures, infrastructure issues, authentication issues)
- Severity levels (critical, high, medium, low)
- Root cause patterns and recommendations
- Component detection (terraform, dotnet, docker, azure_cli, powershell, python)

#### Step 2.2: Test Analysis Script

**Objective**: Validate the script works with sample log files

```powershell
# Create test log file
$testLog = @"
2025-12-15T10:30:00Z Error: terraform apply failed with exit code 1
2025-12-15T10:30:01Z ResourceNotFound: The resource 'my-resource' was not found
"@ | Out-File -FilePath ./test-logs/sample.log

# Run analysis script
./.automation/scripts/Analyze-WorkflowFailure.ps1 `
  -WorkflowName "Test CI/CD" `
  -RunId 12345 `
  -Repository "aevenoperation/test-repo" `
  -LogPath "./test-logs"
```

**Expected output**: JSON output with analysis results including category, severity, and recommendation  
**If it fails**: 
- Check PowerShell version (requires 7+)
- Verify log file path exists
- Review error messages in script output

### Phase 3: Configuration Extension

**Timeline**: Week 3  
**Issue**: [#280](https://github.com/aevenoperation/ai-control-plane/issues/280)  
**Objective**: Extend `.automation/repos.json` with failure detection configuration for each repository

#### Step 3.1: Update Repository Configuration

**Objective**: Add failure detection settings to repos.json

```bash
# Backup current repos.json
cp .automation/repos.json .automation/repos.json.backup

# Edit repos.json to add failure detection configuration
# See Repository Manifest documentation for schema details
```

**Configuration Schema**: Each repository in `repos.json` includes:
- `automation.failure_detection.enabled` - Enable/disable failure detection
- `automation.failure_detection.exclude_workflows` - Patterns to exclude
- `automation.failure_detection.severity_routing` - Slack channel routing by severity
- `automation.failure_detection.component_assignments` - Team assignments per component
- `automation.failure_detection.deduplication` - Duplicate issue prevention settings
- `automation.failure_detection.notifications` - Notification preferences

**Expected output**: Updated `repos.json` with failure detection settings for all repositories  
**If it fails**: 
- Validate JSON syntax with `jq .automation/repos.json`
- Ensure all required fields are present
- Check for syntax errors

### Phase 4: Notifications and Dashboard

**Timeline**: Week 3-4  
**Issues**: [#281](https://github.com/aevenoperation/ai-control-plane/issues/281), [#282](https://github.com/aevenoperation/ai-control-plane/issues/282)  
**Objective**: Set up Slack/Teams notifications and create a metrics dashboard

#### Step 4.1: Configure Slack Notifications

**Objective**: Set up Slack webhook for failure notifications

```bash
# Add Slack webhook secret
gh secret set SLACK_WEBHOOK_URL --org aevenoperation --body "https://hooks.slack.com/services/YOUR/WEBHOOK/URL"

# Test notification (manually trigger a test workflow)
gh workflow run monitor-workflow-failures.yml --ref main
```

**Expected output**: Slack notification received in designated channel  
**If it fails**: 
- Verify webhook URL is correct
- Check Slack app permissions
- Review workflow logs for notification step errors

#### Step 4.2: Create Metrics Dashboard

**Objective**: Set up dashboard for failure metrics visualization

```bash
# Create dashboard directory
mkdir -p docs/dashboard

# Create metrics data directory
mkdir -p .automation/data

# Metrics are automatically collected by Update-FailureMetrics.ps1
```

**Dashboard Features**:
- Location: `docs/dashboard/index.html`
- Technology: HTML5 + D3.js + Bootstrap
- Data Source: `.automation/data/failure-metrics.json` via GitHub API
- Visualizations:
  - Multi-repository trend charts
  - Category/severity breakdown
  - Component-wise analysis
  - MTTR/MTTD calculations
  - Repository comparison

**Expected output**: Metrics dashboard accessible via GitHub Pages  
**If it fails**: 
- Enable GitHub Pages in repository settings
- Verify dashboard files are in correct location
- Check browser console for JavaScript errors

## Validation

After completing all phases, verify the system is working correctly:

- [ ] **Checkpoint 1**: Monitoring workflow is enabled and running
  ```bash
  gh workflow list | grep "Monitor Workspace Workflow Failures"
  gh workflow view monitor-workflow-failures.yml
  ```
- [ ] **Checkpoint 2**: Analysis script produces valid JSON output
  ```powershell
  ./.automation/scripts/Analyze-WorkflowFailure.ps1 -WorkflowName "Test" -RunId 1 -Repository "test/repo" -LogPath "./test-logs" | ConvertFrom-Json
  ```
- [ ] **Checkpoint 3**: Repository configuration is valid JSON
  ```bash
  jq . .automation/repos.json > /dev/null && echo "Valid JSON"
  ```
- [ ] **Checkpoint 4**: Slack notifications are being sent (check Slack channel)
- [ ] **Checkpoint 5**: Dashboard is accessible and showing data
- [ ] **Final check**: Trigger a test workflow failure and verify end-to-end functionality

## Rollback Procedure

If something goes wrong during implementation:

1. **Disable the monitoring workflow**
   ```bash
   # Using gh CLI
   gh workflow disable monitor-workflow-failures.yml
   
   # Verify workflow is disabled
   gh workflow view monitor-workflow-failures.yml
   ```
   
   Or via GitHub UI:
   - Navigate to **Actions → Monitor Workspace Workflow Failures**
   - Click the "..." menu → **Disable workflow**

2. **Restore repository configuration from backup**
   ```bash
   # Restore from backup
   cp .automation/repos.json.backup .automation/repos.json
   
   # Validate restored configuration
   jq . .automation/repos.json > /dev/null && echo "Valid JSON"
   
   # Commit and push
   git add .automation/repos.json
   git commit -m "rollback: restore repos.json to previous state"
   git push
   ```

3. **Remove secrets if needed**
   ```bash
   # Remove organization secrets
   gh secret delete WORKSPACE_PAT --org aevenoperation
   gh secret delete SLACK_WEBHOOK_URL --org aevenoperation
   ```

4. **Revert workflow files**
   ```bash
   # Revert to previous commit or restore from main
   git checkout main -- .automation/workflows/monitor-workflow-failures.yml
   git checkout main -- .automation/scripts/Analyze-WorkflowFailure.ps1
   
   # Or revert the last commit
   git revert HEAD --no-edit
   git push
   ```

5. **Notify team about rollback and reason**
   - Post in ops/on-call Slack channel with:
     - What was rolled back
     - Reason for rollback (symptoms and impact)
     - Which rollback steps were executed
     - Next actions (e.g., incident ticket, follow-up investigation)

## Common Issues

| Issue | Cause | Solution |
|-------|-------|----------|
| Workflow doesn't trigger | Webhook not configured | Verify `workflow_run` events are enabled |
| Analysis script fails | PowerShell version too old | Upgrade to PowerShell 7+ |
| Duplicate issues created | Deduplication logic failure | Check GitHub search query in workflow |
| Slack notifications not sent | Webhook URL incorrect | Verify `SLACK_WEBHOOK_URL` secret |
| Dashboard shows no data | Metrics file not updating | Check script execution in logs |
| Permission denied errors | PAT token lacks permissions | Regenerate PAT with correct scopes |

## Success Metrics

- ✅ Issue created within 2 minutes of failure detection (100% compliance)
- ✅ Root cause detection accuracy >90% (measured over 30 days)
- ✅ Zero duplicate issues (100% deduplication rate)
- ✅ Slack notifications <1 minute for critical failures
- ✅ Dashboard displays data from all 5 repositories
- ✅ Cross-repo failure patterns identified (at least 1 pattern/week)
- ✅ MTTR reduced by 25% (baseline: current manual process)

## See Also

- [Automation Framework](../Automation-Framework) - Complete automation documentation
- [Repository Manifest](../../Reference/Repository-Manifest) - Configuration reference
- [Workspace Automation Guide](https://github.com/aevenoperation/ai-control-plane-workspace/blob/main/.automation/AUTOMATION_GUIDE.md)
- [Incident Response](Incident-Response) - Full incident procedures (coming soon)
- [Common Issues](../Troubleshooting/Common-Issues) - Known problems

## References

- **Epic**: [#277](https://github.com/aevenoperation/ai-control-plane/issues/277)
- **Source Repository**: [.automation/docs/FAILURE_DETECTION_IMPLEMENTATION.md](https://github.com/aevenoperation/ai-control-plane-workspace/blob/main/.automation/docs/FAILURE_DETECTION_IMPLEMENTATION.md)
- GitHub Actions Documentation: https://docs.github.com/actions
- PowerShell Documentation: https://learn.microsoft.com/powershell/

---

**Last Updated**: 2026-01-05  
**Owner**: Operations Team (@ops-team)  
**Maintained By**: Platform Team
