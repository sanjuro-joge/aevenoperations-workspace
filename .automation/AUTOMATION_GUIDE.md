# AI Control Plane Workspace - Automation Guide

> **Also available**: [Wiki: Operations/Automation-Framework](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Operations-Automation-Framework) (may be more current for operational content)

> **Repository Manifest**: For detailed documentation on the `repos.json` schema, see [Wiki: Reference/Repository-Manifest](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Reference-Repository-Manifest)

## Overview

The AI Control Plane Workspace serves as the **central hub** for:
- **Automation**: Cross-repository workflows and process orchestration
- **Documentation**: Centralized wiki, guides, and runbooks
- **Configuration**: Repository metadata, automation rules, and deployment configs
- **Coordination**: Dependency management across all AI Control Plane repositories

## Directory Structure

```
.automation/
├── repos.json                 # Repository inventory and metadata
├── AUTOMATION_GUIDE.md        # This file
├── workflows/                 # GitHub Actions workflows
│   ├── sync-repos.yml        # Synchronize across repositories
│   ├── validate-all.yml      # Validate all repositories
│   ├── deploy-orchestration/ # Multi-repo deployment workflows
│   └── scheduled-tasks/      # Scheduled maintenance tasks
├── scripts/                   # Automation scripts
│   ├── sync-documentation.ps1
│   ├── Sync-Wiki.ps1          # Wiki synchronization (NEW)
│   ├── validate-repos.ps1
│   ├── update-dependencies.ps1
│   └── manage-secrets.ps1
└── configs/                   # Configuration files
    ├── deployment-rules.json
    ├── validation-rules.json
    ├── sync-rules.json
    └── wiki-sync.json          # Wiki sync mappings (NEW)
```

## Key Automation Tasks

### 1. Repository Synchronization
**Purpose**: Keep configurations, documentation, and shared files in sync across repos

```powershell
# Sync documentation from central repository
.\scripts\sync-documentation.ps1 -force

# Sync shared configuration files
.\scripts\update-dependencies.ps1 -repos ai-control-plane,ai-control-plane-ui
```

### 2. Wiki Synchronization
**Purpose**: Sync documentation from repository to GitHub Wiki

```powershell
# Preview changes without writing files (dry-run mode)
.\scripts\Sync-Wiki.ps1 -DryRun

# Sync all enabled mappings to wiki
.\scripts\Sync-Wiki.ps1

# Sync specific mapping only
.\scripts\Sync-Wiki.ps1 -Mapping getting-started

# Use custom configuration
.\scripts\Sync-Wiki.ps1 -ConfigPath custom-wiki-sync.json -DryRun

# Specify custom wiki path
.\scripts\Sync-Wiki.ps1 -WikiPath ../ai-control-plane-workspace.wiki
```

**Features**:
- Configuration-driven mappings (`.automation/configs/wiki-sync.json`)
- Metadata injection with source tracking and sync date
- Dry-run mode for safe preview
- Selective sync by mapping ID
- Automatic directory creation

**Configuration Example** (`wiki-sync.json`):
```json
{
  "mappings": [
    {
      "id": "getting-started",
      "enabled": true,
      "source": "docs/GETTING_STARTED.md",
      "destination": "Getting-Started/Quick-Start-Guide.md",
      "type": "mirror",
      "metadata_injection": {
        "enabled": true,
        "position": "top"
      }
    }
  ]
}
```

### 3. Validation & Testing
**Purpose**: Ensure consistency and compliance across repositories

```powershell
# Validate all repositories
.\scripts\validate-repos.ps1 -all

# Validate specific repository
.\scripts\validate-repos.ps1 -repo ai-control-plane
```

### 4. Automated Deployments
**Purpose**: Orchestrate deployments across dependent repositories

- Triggered by workflow in `workflows/deploy-orchestration/`
- Respects dependency order defined in `repos.json`
- Validates each stage before proceeding

### 5. Scheduled Maintenance
**Purpose**: Regular updates, cleanups, and health checks

- Daily: Documentation sync, validation checks
- Weekly: Security scans, dependency updates
- Monthly: Full compliance audit

## Using repos.json

The `repos.json` file is the **source of truth** for all repository information:

```json
{
  "repositories": [
    {
      "id": "ai-control-plane",
      "name": "AI Solution Control Plane",
      "type": "core",
      "dependencies": [],
      "automation": {
        "enabled": true,
        "workflows": ["validate", "deploy", "test"]
      }
    }
  ]
}
```

### Key Fields

- **id**: Unique identifier (used in scripts and automation)
- **type**: Repository category (core, service, operations)
- **dependencies**: List of repositories this depends on (order matters)
- **automation**: Which automated workflows are enabled
- **purposes**: What this repository is responsible for

## Automation Workflows

### GitHub Actions Integration

All workflows are defined in `.automation/workflows/` and can be triggered by:
- Push to main branch
- Pull requests
- Manual trigger via GitHub UI
- Scheduled (cron jobs)

### Example: Cross-Repo Validation

```yaml
name: Validate All Repositories

on:
  schedule:
    - cron: '0 2 * * *'  # Daily at 2 AM
  workflow_dispatch:

jobs:
  validate:
    runs-on: ubuntu-latest
    strategy:
      matrix:
        repo: ['ai-control-plane', 'AISolution', 'ai-control-plane-ui']
    steps:
      - uses: actions/checkout@v3
      - name: Validate ${{ matrix.repo }}
        run: |
          ./.automation/scripts/validate-repos.ps1 -repo ${{ matrix.repo }}
```

## Common Workflows

### Adding a New Repository

1. Update `repos.json` with new repository metadata
2. Add synchronization rules to `.automation/scripts/sync-documentation.ps1`
3. Create validation rules in `.automation/configs/validation-rules.json`
4. Add GitHub Actions workflow if automation is needed

### Synchronizing Documentation

The documentation sync workflow:
1. Pulls latest from each repository
2. Merges into centralized wiki/documentation
3. Generates index and cross-references
4. Pushes back to repositories if needed

### Managing Dependencies

Dependencies are validated in order:
1. Core repositories (ai-control-plane, AISolution)
2. Service repositories (ai-control-plane-ui, control-plane-docs-service)
3. Operations repositories (vmpatching)

## Best Practices

### 1. Keep repos.json Updated
- Always update when adding/removing repositories
- Include accurate dependencies
- Document the purpose of each repository

### 2. Use Consistent Configuration
- Share configuration schemas across repositories
- Use this workspace as the source of truth
- Reference centralized configs from individual repos

### 3. Automation Rules
- Enable automation for critical repositories
- Set up dependency validation
- Run validation on every push

### 4. Documentation
- Maintain documentation here for cross-repo topics
- Link to individual repository docs for specific details
- Keep runbooks updated and tested

## Troubleshooting

### Sync Issues
```powershell
# Debug sync process
.\scripts\sync-documentation.ps1 -verbose -dryrun

# Force resync (careful!)
.\scripts\sync-documentation.ps1 -force
```

### Validation Failures
```powershell
# Validate with detailed output
.\scripts\validate-repos.ps1 -verbose -repo <repo-id>

# Check specific validation rules
Get-Content .automation/configs/validation-rules.json | ConvertFrom-Json
```

## Support & Updates

- For automation issues: Check `workflows/` folder
- For configuration issues: Check `configs/` folder
- For script issues: Check `scripts/` folder
- For documentation: Check main `wiki/` folder

## See Also

- [Main README](../README.md)
- [Centralized Documentation](../docs/)
- [Repository Manifest](./repos.json)
