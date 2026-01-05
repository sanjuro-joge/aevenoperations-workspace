# Automation Framework

**Navigation**: [Home](../../Home) > [Operations](../../Operations) > Automation Framework

> **Source**: Mirrored from [.automation/AUTOMATION_GUIDE.md](https://github.com/aevenoperation/ai-control-plane-workspace/blob/main/.automation/AUTOMATION_GUIDE.md)  
> **Last Synced**: 2026-01-05

## Overview

The **Automation Framework** provides centralized orchestration and workflow management across all AI Control Plane repositories. It enables:

- **Cross-Repository Workflows** - Coordinate actions across multiple repositories
- **Automated Synchronization** - Keep configurations and documentation in sync
- **Validation & Testing** - Ensure consistency and compliance
- **Deployment Orchestration** - Manage multi-repository deployments
- **Failure Detection** - Automated monitoring and issue creation

**Key Principle**: Zero per-repository workflow duplication through centralized automation.

---

## Architecture

### Centralized Approach

All automation lives in the workspace root (`.automation/` directory):

```
.automation/
├── repos.json                 # Repository inventory and configuration
├── AUTOMATION_GUIDE.md        # Detailed automation guide
├── workflows/                 # GitHub Actions workflows
│   ├── sync-documentation.yml
│   ├── validate-all.yml
│   └── deploy-orchestration.yml
├── scripts/                   # PowerShell/Bash automation scripts
│   ├── sync-documentation.ps1
│   ├── validate-repos.ps1
│   └── update-dependencies.ps1
└── configs/                   # Configuration files
    ├── deployment-rules.json
    ├── validation-rules.json
    └── sync-rules.json
```

### Repository Configuration

Each repository is configured in [repos.json](../../Reference/Repository-Manifest):

- **Automation enablement** - Enable/disable automation per repo
- **Workflow types** - Which workflows run for each repo
- **Dependencies** - Cross-repository dependency graph
- **Failure detection** - Monitoring and alerting configuration

---

## Key Workflows

### 1. Documentation Synchronization

**Purpose**: Keep documentation, configurations, and shared files in sync across repositories

**File**: `.automation/workflows/sync-documentation.yml`

**Triggers**:
- Daily at 2 AM UTC (scheduled)
- On demand via GitHub Actions UI
- On push to main branch (workspace changes)

**What it does**:
1. Reads repository configuration from `repos.json`
2. Identifies files marked for synchronization
3. Copies files to target repositories
4. Creates pull requests with changes
5. Notifies teams of sync activities

**Usage**:
```bash
# Trigger manually via GitHub CLI
gh workflow run sync-documentation.yml

# View recent runs
gh run list --workflow=sync-documentation.yml
```

### 2. Multi-Repository Validation

**Purpose**: Ensure consistency, compliance, and correctness across all repositories

**File**: `.automation/workflows/validate-all.yml`

**Triggers**:
- On push to any monitored repository
- On pull request creation
- On demand via GitHub Actions UI

**What it does**:
1. Validates repository structure and conventions
2. Checks dependency consistency
3. Runs security scans (Trivy, CodeQL)
4. Validates configuration files (JSON, YAML)
5. Checks for broken links in documentation
6. Verifies naming conventions

**Validation Checks**:
- ✅ Repository structure matches conventions
- ✅ All dependencies exist and are valid
- ✅ Configuration files are valid JSON/YAML
- ✅ Security vulnerabilities identified
- ✅ Documentation links are valid
- ✅ Naming conventions followed

**Usage**:
```bash
# Trigger validation for all repositories
gh workflow run validate-all.yml

# View validation results
gh run list --workflow=validate-all.yml --limit 5
```

### 3. Deployment Orchestration

**Purpose**: Coordinate deployments across multiple repositories respecting dependencies

**File**: `.automation/workflows/deploy-orchestration.yml`

**Triggers**:
- On demand via GitHub Actions UI
- Webhook from deployment system
- Manual trigger with environment parameter

**What it does**:
1. Reads dependency graph from `repos.json`
2. Determines deployment order
3. Deploys repositories in sequence
4. Validates each deployment before proceeding
5. Rolls back on failure
6. Notifies teams of deployment status

**Deployment Order** (based on dependencies):
```
1. ai-control-plane (no dependencies)
2. AISolution (depends on: ai-control-plane)
3. ai-control-plane-ui (depends on: ai-control-plane)
4. control-plane-docs-service (no dependencies)
5. vmpatching (no dependencies)
```

**Usage**:
```bash
# Deploy to staging environment
gh workflow run deploy-orchestration.yml \
  --field environment=staging

# Deploy specific repository only
gh workflow run deploy-orchestration.yml \
  --field environment=production \
  --field repository=ai-control-plane
```

---

## Automation Scripts

### sync-documentation.ps1

**Purpose**: Synchronize documentation and configuration files

**Location**: `.automation/scripts/sync-documentation.ps1`

**Usage**:
```powershell
# Sync all repositories
.\sync-documentation.ps1 -all

# Sync specific repository
.\sync-documentation.ps1 -repo ai-control-plane

# Dry-run mode (preview changes)
.\sync-documentation.ps1 -all -dryrun

# Force sync (overwrite conflicts)
.\sync-documentation.ps1 -all -force
```

**What it syncs**:
- Workflow templates (`.github/workflows/`)
- Configuration files (`.editorconfig`, `.gitignore`)
- Documentation templates
- Security policies
- Contributing guidelines

### validate-repos.ps1

**Purpose**: Validate repository structure and configuration

**Location**: `.automation/scripts/validate-repos.ps1`

**Usage**:
```powershell
# Validate all repositories
.\validate-repos.ps1 -all

# Validate specific repository
.\validate-repos.ps1 -repo ai-control-plane

# Validate with detailed output
.\validate-repos.ps1 -all -verbose

# Generate validation report
.\validate-repos.ps1 -all -report
```

**Validation checks**:
- Repository structure
- Configuration file syntax
- Dependency graph consistency
- Security policy compliance
- Documentation completeness

### update-dependencies.ps1

**Purpose**: Update shared dependencies across repositories

**Location**: `.automation/scripts/update-dependencies.ps1`

**Usage**:
```powershell
# Update dependencies in all repos
.\update-dependencies.ps1 -all

# Update specific repositories
.\update-dependencies.ps1 -repos ai-control-plane,ai-control-plane-ui

# Update specific dependency type
.\update-dependencies.ps1 -all -type npm

# Preview updates without applying
.\update-dependencies.ps1 -all -preview
```

**What it updates**:
- NPM packages (`package.json`)
- NuGet packages (`.csproj`)
- Python packages (`requirements.txt`)
- Terraform modules
- GitHub Actions versions

---

## Failure Detection System

The automation framework includes comprehensive failure detection:

### Components

1. **Monitoring Workflow** - Watches all workflow runs across repositories
2. **Analysis Script** - Performs root cause analysis on failures
3. **Issue Creation** - Automatically creates GitHub issues
4. **Notifications** - Sends Slack/Teams alerts
5. **Metrics Dashboard** - Visualizes failure trends

### Configuration

Failure detection is configured per-repository in `repos.json`:

```json
{
  "failure_detection": {
    "enabled": true,
    "exclude_workflows": ["scheduled-*", "dependabot/*"],
    "severity_routing": {
      "critical": "#critical-alerts",
      "high": "#devops-alerts"
    },
    "component_assignments": {
      "terraform": ["@infrastructure-team"]
    }
  }
}
```

**See**: [Failure Detection Runbook](../Runbooks/Failure-Detection) for complete implementation details

---

## Configuration Files

### deployment-rules.json

Defines deployment policies and rules:

- Environment-specific settings
- Approval requirements
- Rollback procedures
- Health check configurations

### validation-rules.json

Defines validation policies:

- Required file structure
- Naming conventions
- Security requirements
- Documentation standards

### sync-rules.json

Defines synchronization policies:

- Files to sync
- Target repositories
- Conflict resolution strategy
- Exclusion patterns

---

## Best Practices

### 1. Use Centralized Configuration

**DO**:
- Define shared configuration in workspace
- Reference workspace config from repositories
- Update configuration in one place

**DON'T**:
- Duplicate configuration in each repository
- Maintain separate copies of shared files
- Override workspace settings without good reason

### 2. Respect Dependencies

**DO**:
- Define dependencies in `repos.json`
- Deploy in dependency order
- Validate dependency graph

**DON'T**:
- Deploy out of order
- Create circular dependencies
- Skip dependency validation

### 3. Test Automation Locally

**DO**:
- Use `act` for local testing of workflows
- Test scripts with `-dryrun` flag
- Validate changes before committing

**DON'T**:
- Push untested automation changes
- Skip validation steps
- Modify production workflows directly

### 4. Monitor and Alert

**DO**:
- Enable failure detection for all repos
- Configure appropriate alert channels
- Review metrics regularly

**DON'T**:
- Ignore automation failures
- Disable alerts without good reason
- Skip failure investigation

---

## Troubleshooting

### Workflow Not Triggering

**Symptoms**: Expected workflow doesn't run

**Causes**:
- Workflow disabled in GitHub settings
- Trigger conditions not met
- Secrets not configured

**Solutions**:
```bash
# Check workflow status
gh workflow view <workflow-name>

# Enable workflow if disabled
gh workflow enable <workflow-name>

# Verify secrets are set
gh secret list --repo <repo-name>
```

### Synchronization Failures

**Symptoms**: Files not syncing to target repositories

**Causes**:
- Permission issues
- Conflicts with local changes
- Invalid sync rules

**Solutions**:
```powershell
# Run sync in verbose mode
.\sync-documentation.ps1 -all -verbose

# Check sync rules
Get-Content .automation/configs/sync-rules.json | ConvertFrom-Json

# Force sync (overwrite conflicts)
.\sync-documentation.ps1 -all -force
```

### Validation Errors

**Symptoms**: Validation workflow fails

**Causes**:
- Invalid configuration syntax
- Broken dependencies
- Missing required files

**Solutions**:
```powershell
# Run validation locally
.\validate-repos.ps1 -repo <repo-name> -verbose

# Check configuration syntax
jq . .automation/repos.json

# Validate specific repo only
.\validate-repos.ps1 -repo <repo-name>
```

### Deployment Failures

**Symptoms**: Deployment orchestration fails

**Causes**:
- Dependency not deployed
- Health check failure
- Environment misconfiguration

**Solutions**:
```bash
# View deployment logs
gh run view <run-id> --log

# Check deployment order
# Review repos.json dependencies

# Deploy dependencies first
gh workflow run deploy-orchestration.yml \
  --field repository=<dependency-repo>
```

---

## Common Tasks

### Add New Repository to Automation

1. **Update repos.json**:
   ```json
   {
     "id": "new-repo",
     "name": "New Repository",
     "automation": {
       "enabled": true,
       "workflows": ["build", "test"]
     }
   }
   ```

2. **Add sync rules** (if needed)
3. **Configure failure detection**
4. **Test automation**:
   ```powershell
   .\validate-repos.ps1 -repo new-repo
   ```

### Update Workflow Template

1. **Edit workflow** in `.automation/workflows/`
2. **Test locally** with `act` (if possible)
3. **Update documentation**
4. **Sync to repositories**:
   ```powershell
   .\sync-documentation.ps1 -all
   ```

### Disable Automation for Repository

1. **Update repos.json**:
   ```json
   {
     "automation": {
       "enabled": false
     }
   }
   ```

2. **Commit and push**
3. **Verify workflows stop running**

---

## See Also

- [Workspace Setup](../../Getting-Started/Workspace-Setup) - Complete workspace guide
- [Repository Manifest](../../Reference/Repository-Manifest) - Configuration schema
- [Failure Detection Runbook](../Runbooks/Failure-Detection) - Failure detection setup
- **Source**: [.automation/AUTOMATION_GUIDE.md](https://github.com/aevenoperation/ai-control-plane-workspace/blob/main/.automation/AUTOMATION_GUIDE.md)
- **Workflows**: [.automation/workflows/](https://github.com/aevenoperation/ai-control-plane-workspace/tree/main/.automation/workflows)
- **Scripts**: [.automation/scripts/](https://github.com/aevenoperation/ai-control-plane-workspace/tree/main/.automation/scripts)

---

## References

- **GitHub Actions**: https://docs.github.com/actions
- **PowerShell**: https://learn.microsoft.com/powershell/
- **Workflow Syntax**: https://docs.github.com/actions/reference/workflow-syntax-for-github-actions

---

**Last Updated**: 2026-01-05  
**Owner**: Platform Team  
**Maintained By**: DevOps Team

> **Note**: This is a mirror of the automation documentation. For implementation details and scripts, refer to the [source files](https://github.com/aevenoperation/ai-control-plane-workspace/tree/main/.automation).
