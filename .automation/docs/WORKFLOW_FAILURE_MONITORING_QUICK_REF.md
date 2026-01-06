# Workflow Failure Monitoring - Quick Reference

## Quick Start

### How to Test the Workflow

```bash
# Test with a specific failed workflow run
gh workflow run monitor-workflow-failures.yml \
  --repo aevenoperation/ai-control-plane-workspace \
  --field repository=ai-control-plane \
  --field workflow_run_id=YOUR_RUN_ID
```

### Check Workflow Status

```bash
# List recent runs
gh run list --workflow=monitor-workflow-failures.yml \
  --repo aevenoperation/ai-control-plane-workspace

# View specific run
gh run view RUN_ID \
  --repo aevenoperation/ai-control-plane-workspace \
  --log
```

## Configuration Checklist

### Per Repository (in `.automation/repos.json`)

- [ ] `failure_detection.enabled` set to `true`
- [ ] `exclude_workflows` patterns configured
- [ ] `component_assignments` defined for all components
- [ ] `deduplication.lookback_days` set (default: 7)

### Workspace Level

- [ ] `WORKSPACE_PAT` secret configured with required permissions:
  - `repo` scope (full control)
  - `workflow` scope
- [ ] Workflow file at `.github/workflows/monitor-workflow-failures.yml`
- [ ] Cron schedule configured (default: every 15 minutes)

## Common Commands

### Manual Scan

```bash
# Scan all repositories for last hour
gh workflow run monitor-workflow-failures.yml \
  --repo aevenoperation/ai-control-plane-workspace \
  --field lookback_minutes=60

# Scan specific repository only
gh workflow run monitor-workflow-failures.yml \
  --repo aevenoperation/ai-control-plane-workspace \
  --field repository=ai-control-plane-ui \
  --field lookback_minutes=1440  # Last 24 hours
```

### View Created Issues

```bash
# List workflow-failure issues across all repos
gh issue list --repo aevenoperation/ai-control-plane --label workflow-failure
gh issue list --repo aevenoperation/AISolution --label workflow-failure
gh issue list --repo aevenoperation/ai-control-plane-ui --label workflow-failure
gh issue list --repo aevenoperation/control-plane-docs-service --label workflow-failure
gh issue list --repo aevenoperation/vmpatching --label workflow-failure
```

## Quick Troubleshooting

### Issue: No issues created for known failure

1. Check if failure detection enabled:
   ```bash
   cat .automation/repos.json | jq '.repositories[] | select(.id=="REPO_NAME") | .automation.failure_detection.enabled'
   ```

2. Check exclude patterns:
   ```bash
   cat .automation/repos.json | jq '.repositories[] | select(.id=="REPO_NAME") | .automation.failure_detection.exclude_workflows'
   ```

3. Check for duplicate issue:
   ```bash
   gh issue list --repo aevenoperation/REPO_NAME --label workflow-failure --state open
   ```

### Issue: Wrong team assigned

Update component_assignments in `.automation/repos.json`:
```json
{
  "component_assignments": {
    "terraform": ["@infrastructure-team"],
    "dotnet": ["@backend-team"]
  }
}
```

### Issue: Too many duplicate issues

Increase the lookback window in `.automation/repos.json` (e.g., change from 7 to 14 days):
```json
{
  "deduplication": {
    "lookback_days": 14
  }
}
```

## Component Detection

| Error Pattern | Detected Component |
|--------------|-------------------|
| `terraform`, `.tf` | terraform |
| `dotnet`, `.csproj` | dotnet |
| `docker`, `Dockerfile` | docker |
| `npm`, `node` | npm |
| `typescript`, `.ts` | typescript |
| `python`, `.py` | python |
| `powershell`, `.ps1` | powershell |

## Severity Levels

| Branch | Severity | Use Case |
|--------|----------|----------|
| `main`, `master` | critical | Production deployments |
| `staging` | high | Pre-production testing |
| `test`, `dev`, others | medium | Development |

## Workflow Schedule

- **Frequency**: Every 15 minutes
- **Lookback**: Last 20 minutes (configurable)
- **Max Parallel**: 3 failures processed simultaneously

## Permissions Matrix

| Action | Required Permission | Token Scope |
|--------|-------------------|-------------|
| Query workflow runs | Actions: Read | `workflow` |
| Download logs | Actions: Read | `workflow` |
| Create issues | Issues: Write | `repo` |
| Search issues | Metadata: Read | `repo` |
| Add comments | Issues: Write | `repo` |

## Files to Know

| File | Purpose |
|------|---------|
| `.github/workflows/monitor-workflow-failures.yml` | Main workflow |
| `.automation/repos.json` | Configuration |
| `.automation/docs/WORKFLOW_FAILURE_MONITORING.md` | Full documentation |

## Support

- **Documentation**: [WORKFLOW_FAILURE_MONITORING.md](./WORKFLOW_FAILURE_MONITORING.md)
- **Configuration**: [repos.json](../repos.json)
- **Workflow Runs**: [Actions](https://github.com/aevenoperation/ai-control-plane-workspace/actions/workflows/monitor-workflow-failures.yml)

---

**Quick Tip**: Use `workflow_dispatch` with specific `workflow_run_id` to test issue creation without waiting for scheduled run!
