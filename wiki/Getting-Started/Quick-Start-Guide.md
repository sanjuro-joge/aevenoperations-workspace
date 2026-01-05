# Getting Started with Automation

> **Source**: This content is mirrored from [docs/GETTING_STARTED.md](../blob/main/docs/GETTING_STARTED.md)
> **Last Synced**: 2026-01-05



> **Last Reviewed**: 2026-01-05 | **Owner**: @platform-team

> **Template Note**: This page follows the [PAGE-TEMPLATE.md](wiki-templates/PAGE-TEMPLATE.md) structure - see [WIKI_CONTRIBUTING.md](../WIKI_CONTRIBUTING.md#example-1-standard-page) for details.

## Purpose
This guide provides step-by-step instructions for working with the AI Control Plane workspace automation system, including validation, documentation sync, and deployment orchestration.

## Audience
Platform engineers, DevOps engineers, and repository maintainers who need to work with workspace automation, manage repositories, or orchestrate deployments.

## Prerequisites
- Access to the ai-control-plane-workspace repository
- PowerShell 7+ or Windows PowerShell 5.1
- Git installed and configured
- Understanding of the workspace structure (see [CENTRAL_WORKSPACE_GUIDE.md](../CENTRAL_WORKSPACE_GUIDE.md))

> **Also available**: [Quick Start Guide (Wiki)](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Getting-Started/Quick-Start-Guide) - 5-minute quick start  
> **Note**: This document provides detailed automation guides. For a quick overview, see the wiki version.

## Quick Start

### 1. Understand the Structure

```powershell
# View all managed repositories
cat .automation/repos.json | ConvertFrom-Json | 
  Select-Object -ExpandProperty repositories | 
  Format-Table id, name, type, @{l="Dependencies";e={$_.dependencies -join ', '}}
```

### 2. Run Validation

```powershell
# Validate all repositories
.\.automation\scripts\validate-repos.ps1 -all

# Validate specific repository
.\.automation\scripts\validate-repos.ps1 -repo ai-control-plane
```

### 3. Sync Documentation

```powershell
# Dry run (see what would be synced)
.\.automation\scripts\sync-documentation.ps1 -dryrun

# Actually sync
.\.automation\scripts\sync-documentation.ps1 -force
```

## Key Files

### Repository Manifest
**File**: `.automation/repos.json`  
**Purpose**: Single source of truth for all repositories  
**Contains**:
- Repository metadata (id, name, type)
- Purpose and responsibilities
- Dependencies (which repos depend on which)
- Automation configuration

**Edit when**:
- Adding new repository
- Repository changes ownership
- Dependencies change
- Automation rules change

### Automation Workflows
**Folder**: `.automation/workflows/`  
**Files**:
- `validate-all.yml` - Validate all repositories (daily + on push)
- `sync-documentation.yml` - Sync docs (daily)
- `deploy-orchestration.yml` - Orchestrate deployments

**Edit when**:
- Need new validation check
- Sync patterns change
- Deployment order changes

### Configuration Files
**Folder**: `.automation/configs/`  
**Files**:
- `validation-rules.json` - What to validate
- `sync-rules.json` - What to synchronize
- `deployment-rules.json` - Deployment phases and order

**Edit when**:
- Want to change validation rules
- Need new sync patterns
- Deployment order changes

## Common Tasks

This section provides examples of common tasks you'll perform with the automation system.

### Task 1: Add a New Repository

**Files to update**:
1. `.automation/repos.json` - Add repo metadata
2. `.automation/configs/validation-rules.json` - Add validation rules
3. `.automation/configs/sync-rules.json` - Add sync rules
4. `.automation/workflows/deploy-orchestration.yml` - Add deployment phase
5. `docs/REPOSITORY_GUIDELINES.md` - Document responsibilities

**Steps**:

1. Open `.automation/repos.json`
2. Add new entry to `repositories` array:
   ```json
   {
     "id": "my-new-repo",
     "name": "My New Repository",
     "description": "What this repo does",
     "type": "service|core|operations",
     "path": "relative/path/to/repo",
     "purposes": ["responsibility 1", "responsibility 2"],
     "dependencies": ["list", "of", "dependencies"],
     "automation": {
       "enabled": true,
       "workflows": ["validate", "deploy"]
     }
   }
   ```

3. Update documentation files
4. Test validation: `.\.automation\scripts\validate-repos.ps1 -repo my-new-repo`

### Task 2: Change Repository Dependencies

**Files to update**:
1. `.automation/repos.json` - Update dependencies array
2. `docs/REPOSITORY_GUIDELINES.md` - Update dependency diagram
3. `.automation/configs/deployment-rules.json` - Update deployment phases if needed

**Steps**:

1. Open `.automation/repos.json`
2. Find repository and update `dependencies` array
3. Verify no circular dependencies:
   ```powershell
   # Check if new dependency would create a circle
   $repos = Get-Content .automation/repos.json | ConvertFrom-Json
   # Manually trace: if A depends on B, B cannot depend on A
   ```
4. Update deployment-rules.json if order changes
5. Test: `.\.automation\scripts\validate-repos.ps1 -all`

### Task 3: Update Validation Rules

**Files to update**:
1. `.automation/configs/validation-rules.json` - Add/modify rules

**Steps**:

1. Open `.automation/configs/validation-rules.json`
2. Add new validation rule under appropriate section
3. Examples:
   - Required files: `"required_files": ["new-file.md"]`
   - Checks: `"check_name": true`
   - Patterns: `"pattern_name": "regex pattern"`
4. Test: `.\.automation\scripts\validate-repos.ps1 -all -verbose`

### Task 4: Trigger Deployment

**Manual Steps** (via GitHub):

1. Go to repository Actions tab
2. Select "Orchestrate Deployments" workflow
3. Click "Run workflow"
4. Select environment (dev, staging, production)
5. Choose dry-run or actual deployment
6. Click "Run workflow"
7. Monitor execution

**Via GitHub CLI**:
```bash
gh workflow run deploy-orchestration.yml -f environment=staging -f dry_run=true
```

### Task 5: Run Automation Manually

**Validate all repositories**:
```powershell
.\.automation\scripts\validate-repos.ps1 -all -verbose
```

**Validate specific repository**:
```powershell
.\.automation\scripts\validate-repos.ps1 -repo ai-control-plane
```

**Sync documentation (dry-run)**:
```powershell
.\.automation\scripts\sync-documentation.ps1 -dryrun -verbose
```

**Sync documentation (actual)**:
```powershell
.\.automation\scripts\sync-documentation.ps1 -force
```

**Update dependencies**:
```powershell
.\.automation\scripts\update-dependencies.ps1 -all -check
```

## Troubleshooting

### Issue: Validation fails for a repository

**Steps**:
1. Run validation with verbose output:
   ```powershell
   .\.automation\scripts\validate-repos.ps1 -repo <repo-id> -verbose
   ```
2. Check the error messages
3. Common issues:
   - Missing README.md in repository
   - Invalid repository path in repos.json
   - Dependency not found in repos.json
4. Fix the issue and re-run

### Issue: Sync fails

**Steps**:
1. Run dry-run to see what would sync:
   ```powershell
   .\.automation\scripts\sync-documentation.ps1 -dryrun -verbose
   ```
2. Check for permission issues
3. Verify file paths exist
4. Check git status in individual repos

### Issue: Deployment fails

**Steps**:
1. Check pre-deployment validation passed
2. Verify dependencies are met
3. Check GitHub Actions logs
4. Look for specific error messages
5. Fix issues in respective repositories

## Best Practices

### 1. Keep repos.json Updated
- Update immediately when repository changes
- Document dependencies clearly
- Include accurate purposes

### 2. Test Before Deploying
- Always run validation first
- Use dry-run for deployments
- Test in staging before production

### 3. Document Everything
- Add comments to configuration files
- Keep wiki updated
- Document any custom rules

### 4. Review Changes
- Have changes reviewed by team
- Test impact on other repositories
- Verify dependencies

### 5. Monitor Automation
- Check GitHub Actions regularly
- Review validation reports
- Fix issues promptly

## See Also

- [Central Workspace Guide](../CENTRAL_WORKSPACE_GUIDE.md) - Workspace overview and structure
- [Automation Guide](../.automation/AUTOMATION_GUIDE.md) - Detailed automation documentation
- [Architecture Guide](ARCHITECTURE.md) - System architecture details
- [Repository Guidelines](REPOSITORY_GUIDELINES.md) - Repository coordination rules
- [Repository Manifest](../.automation/repos.json) - Source of truth for all repositories

## References
- [GitHub Actions Documentation](https://docs.github.com/actions) - Official GitHub Actions docs
- [PowerShell Documentation](https://docs.microsoft.com/powershell/) - PowerShell reference

---
*Page maintained by: @platform-team | Last updated: 2026-01-05*
