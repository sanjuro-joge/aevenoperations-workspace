# Workspace-Wide Workflow Failure Monitoring

## Overview

The Workspace-Wide Workflow Failure Monitoring system automatically detects, analyzes, and creates issues for workflow failures across all 5 workspace repositories:
- ai-control-plane
- AISolution
- ai-control-plane-ui
- control-plane-docs-service
- vmpatching

## Architecture

### Monitoring Approach

**Why Scheduled Polling?**

The workflow uses a scheduled polling approach rather than `workflow_run` triggers because:
- `workflow_run` triggers only work within the same repository
- Cross-repository monitoring requires centralized API queries
- Scheduled polling provides reliable, consistent monitoring across all repositories
- 15-minute intervals provide near-real-time detection (< 2 minutes MTTD)

### Workflow File

`.github/workflows/monitor-workflow-failures.yml`

### How It Works

1. **Discovery Phase** (`discover-failures` job)
   - Runs every 15 minutes via cron schedule
   - Queries GitHub API for workflow runs with `status=failure`
   - Filters by `created` timestamp (default: last 20 minutes)
   - Respects per-repository `failure_detection.enabled` setting
   - Applies `exclude_workflows` patterns from `repos.json`
   - Outputs array of failures to process

2. **Processing Phase** (`process-failures` job)
   - Processes failures in parallel using matrix strategy (max 3 concurrent)
   - For each failure:
     - Fetches workflow run details (branch, commit, author, duration)
     - Determines environment based on branch (main=prod, staging=staging, etc.)
     - Calculates severity (prod=critical, staging=high, test/dev=medium)
     - Downloads failed job logs
     - Extracts error messages and patterns
     - Auto-detects component (terraform, dotnet, docker, npm, python, etc.)
     - Checks for duplicate issues (configurable lookback window)
     - Creates new issue or updates existing issue with comment

3. **Issue Management**
   - **New Issue**: Creates structured issue with full context
   - **Duplicate Found**: Adds comment to existing issue with new run link
   - **Labels Applied**: `workflow-failure`, severity level, component
   - **Team Assignment**: Based on `component_assignments` from `repos.json`

## Configuration

All configuration is managed via `.automation/repos.json` under each repository's `automation.failure_detection` section.

### Configuration Schema

```json
{
  "failure_detection": {
    "enabled": true,
    "exclude_workflows": ["scheduled-*", "dependabot/*"],
    "severity_routing": {
      "critical": "#critical-alerts",
      "high": "#devops-alerts",
      "medium": "#devops-log"
    },
    "component_assignments": {
      "terraform": ["@infrastructure-team"],
      "dotnet": ["@backend-team"],
      "docker": ["@devops-team"],
      "npm": ["@frontend-team"],
      "typescript": ["@frontend-team"],
      "python": ["@backend-team"],
      "powershell": ["@devops-team"]
    },
    "deduplication": {
      "enabled": true,
      "lookback_days": 7,
      "match_by": ["workflow_name", "error_pattern"]
    }
  }
}
```

### Configuration Fields

| Field | Type | Description |
|-------|------|-------------|
| `enabled` | boolean | Enable/disable failure detection for this repository |
| `exclude_workflows` | array | Workflow name patterns to exclude (supports wildcards) |
| `severity_routing` | object | Notification channels for each severity level |
| `component_assignments` | object | Team mentions for each detected component |
| `deduplication.enabled` | boolean | Enable duplicate issue detection |
| `deduplication.lookback_days` | number | Days to look back for duplicate issues (default: 7) |
| `deduplication.match_by` | array | Fields to match duplicates (workflow_name, error_pattern, component) |

## Usage

### Automatic Monitoring

The workflow runs automatically every 15 minutes. No action required.

### Manual Triggering

#### Test with Specific Workflow Run

```bash
# Via GitHub UI
# 1. Go to Actions tab
# 2. Select "Monitor Workflow Failures (Workspace-Wide)"
# 3. Click "Run workflow"
# 4. Fill in parameters:
#    - repository: ai-control-plane
#    - workflow_run_id: 1234567890
#    - lookback_minutes: 20 (optional)

# Via GitHub CLI
gh workflow run monitor-workflow-failures.yml \
  --repo aevenoperation/ai-control-plane-workspace \
  --field repository=ai-control-plane \
  --field workflow_run_id=1234567890
```

#### Test Specific Repository

```bash
gh workflow run monitor-workflow-failures.yml \
  --repo aevenoperation/ai-control-plane-workspace \
  --field repository=ai-control-plane \
  --field lookback_minutes=60
```

#### Scan All Repositories

```bash
gh workflow run monitor-workflow-failures.yml \
  --repo aevenoperation/ai-control-plane-workspace \
  --field lookback_minutes=1440  # Last 24 hours
```

## Issue Template

Created issues follow this structure:

```markdown
## 🔴 Workflow Failure Detected

A workflow failure has been automatically detected and analyzed.

### Workflow Information
- **Workflow**: [Workflow Name](link to run)
- **Run ID**: 1234567890
- **Failed Jobs**: job-1, job-2
- **Duration**: 5.2 minutes

### Environment Context
- **Environment**: prod
- **Branch**: `main`
- **Commit**: [abc1234](link to commit)
- **Author**: John Doe
- **Message**: Fix authentication logic

### Error Analysis
- **Severity**: critical
- **Component**: dotnet

**Error Summary:**
```text
Job: Build
Error: CS0103: The name 'ConnectionString' does not exist...
```

### Recommended Actions
1. Review the workflow run logs for detailed error information
2. Check the commit changes for potential issues
3. Verify environment-specific configurations
4. Contact the assigned team if assistance is needed

---

*This issue was automatically created by the Workspace-Wide Failure Detection System.*
*Repository: aevenoperation/ai-control-plane*
*Detection time: 2026-01-05 19:30:00 UTC*
```

### Labels

- `workflow-failure` - All auto-created issues
- Severity: `critical`, `high`, or `medium`
- Component: `terraform`, `dotnet`, `docker`, `npm`, `typescript`, `python`, `powershell`, `unknown`

### Assignees

Automatically assigned based on detected component from `repos.json` configuration.

## Component Detection

The workflow automatically detects components based on error patterns in logs:

| Component | Detection Patterns |
|-----------|-------------------|
| terraform | `terraform`, `.tf` files |
| dotnet | `dotnet`, `.csproj`, `.cs` files |
| docker | `docker`, `Dockerfile` |
| npm | `npm`, `package.json`, `node` |
| typescript | `typescript`, `.ts`, `.tsx` files |
| react | `react` |
| python | `python`, `.py`, `pip` |
| powershell | `powershell`, `.ps1` files |

## Deduplication Logic

### How Duplicates Are Detected

1. Search for open issues in the target repository
2. Match by workflow name in issue title
3. Filter by creation date (default: last 7 days)
4. If match found: Add comment to existing issue
5. If no match: Create new issue

### Example Duplicate Comment

```markdown
## 🔁 Additional Failure Detected

This workflow has failed again. See the [latest run](link) for details.

**Detection time**: 2026-01-05 20:00:00 UTC
```

## Severity Determination

Severity is automatically determined based on the branch:

| Branch Pattern | Environment | Severity |
|---------------|-------------|----------|
| `main`, `master` | prod | critical |
| `staging` | staging | high |
| `test` | test | medium |
| other | dev | medium |

## Troubleshooting

### No Issues Created

**Possible Causes:**
1. `failure_detection.enabled` is `false` in `repos.json`
2. Workflow name matches `exclude_workflows` pattern
3. Duplicate issue already exists (check for comment)
4. `WORKSPACE_PAT` secret not configured or insufficient permissions

**Solution:**
- Check workflow run logs in Actions tab
- Verify `repos.json` configuration
- Ensure `WORKSPACE_PAT` has `repo` and `workflow` scopes

### Wrong Repository for Issue

**Possible Cause:**
- Repository ID mismatch in `repos.json`

**Solution:**
- Verify `id` field in `repos.json` matches repository name

### Missing Team Assignments

**Possible Causes:**
1. Component not detected (shows as `unknown`)
2. Component not configured in `component_assignments`

**Solution:**
- Check error logs to verify component detection
- Add component to `component_assignments` in `repos.json`

### Workflow Not Running

**Possible Causes:**
1. Cron schedule paused (repos with no activity for 60 days)
2. Workflow file syntax error

**Solution:**
- Make a commit to re-enable scheduled workflows
- Validate YAML syntax: `yamllint .github/workflows/monitor-workflow-failures.yml`

## Permissions Required

### GitHub Token Permissions

The workflow requires a `WORKSPACE_PAT` (Personal Access Token) with:

- `repo` - Full control of private repositories
  - Needed to query workflow runs across all 5 repositories
  - Needed to create issues in target repositories
- `workflow` - Update GitHub Actions workflows
  - Needed to query workflow run details and logs

### Alternative: Fine-Grained PAT

For improved security, use a fine-grained Personal Access Token with:

**Repository Access:** All 5 workspace repositories

**Permissions:**
- Actions: Read
- Contents: Read
- Issues: Write
- Metadata: Read

## Metrics & Monitoring

### Key Metrics

- **MTTD (Mean Time To Detection)**: < 15 minutes (cron interval)
- **Processing Time**: < 2 minutes per failure
- **Duplicate Rate**: Should be > 80% (prevents spam)
- **Issue Creation Success Rate**: Should be > 95%

### Monitoring the Monitor

Check workflow execution in:
```
https://github.com/aevenoperation/ai-control-plane-workspace/actions/workflows/monitor-workflow-failures.yml
```

Look for:
- Successful runs every 15 minutes
- Failures count in workflow summary
- Processing time for each failure

## Customization

### Change Scan Frequency

Edit the cron schedule in `.github/workflows/monitor-workflow-failures.yml`:

```yaml
on:
  schedule:
    - cron: '*/5 * * * *'  # Every 5 minutes (aggressive)
    - cron: '*/30 * * * *'  # Every 30 minutes (conservative)
```

### Adjust Lookback Window

Default is 20 minutes. Adjust for scan frequency:

```yaml
lookback_minutes:
  default: 25  # Recommend: cron_interval + 5 minutes buffer
```

### Exclude Additional Workflows

Add patterns to `repos.json`:

```json
{
  "exclude_workflows": [
    "scheduled-*",
    "dependabot/*",
    "CodeQL",
    "manual-*"
  ]
}
```

### Customize Issue Template

Edit the `$issueBody` variable in the `process-failures` job.

## Best Practices

1. **Keep exclude_workflows Updated**
   - Exclude scheduled maintenance workflows
   - Exclude dependabot workflows
   - Exclude manual test workflows

2. **Configure Component Assignments**
   - Map all detected components to teams
   - Use team mentions (@team-name) for notifications
   - Keep assignments up to date as teams change

3. **Review Deduplication Settings**
   - Increase `lookback_days` for frequently failing workflows
   - Decrease for fast-moving development
   - Monitor duplicate rate in workflow logs

4. **Monitor Workflow Health**
   - Set up alerts for workflow execution failures
   - Review workflow logs weekly
   - Check issue creation success rate

5. **Tune Severity Levels**
   - Adjust branch patterns for your workflow
   - Consider adding more granular severity rules
   - Align severity with incident management process

## Future Enhancements

- [ ] Slack notifications based on severity routing
- [ ] Cross-repo failure correlation (detect cascading failures)
- [ ] Metrics dashboard (failure trends, MTTR, etc.)
- [ ] Root cause analysis using AI/ML
- [ ] Automated remediation suggestions
- [ ] Integration with incident management systems (PagerDuty, Opsgenie)

## Support

For issues or questions:
1. Check this documentation
2. Review workflow logs in Actions tab
3. Check `.automation/repos.json` configuration
4. Create an issue in `ai-control-plane-workspace` repository

## Related Documentation

- [repos.json Schema](../repos.json)
- [Automation Guide](../AUTOMATION_GUIDE.md)
- [Wiki: Operations/Runbooks/Failure-Detection](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Operations-Runbooks-Failure-Detection)

---

**Version**: 1.0
**Last Updated**: 2026-01-05
**Maintainer**: DevOps Team
