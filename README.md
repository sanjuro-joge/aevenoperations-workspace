# AI Control Plane Workspace

[![Repository](https://img.shields.io/badge/repo-ai--control--plane--workspace-purple?style=flat-square)](https://github.com/aevenoperation/ai-control-plane-workspace)
[![Type](https://img.shields.io/badge/type-workspace--hub-blue?style=flat-square)](.)
[![Visibility](https://img.shields.io/badge/visibility-internal-orange?style=flat-square)](.)

> 🚀 Central orchestration hub for AI Control Plane multi-repository ecosystem
>
> Unified automation, documentation, and governance for managing all AI Control Plane repositories.

This is the **centralized hub** for the AI Control Plane ecosystem. It provides:
- ✅ **Centralized Automation** - Cross-repository workflows and process orchestration
- ✅ **Repository Coordination** - Dependency management and synchronization
- ✅ **Centralized Documentation** - Architecture, guidelines, and runbooks
- ✅ **Team Wiki** - Collaborative knowledge base

## 📊 Workspace Structure

```
ai-control-plane-workspace/     (You are here - Central Hub)
│
├── .automation/                 ⭐ Automation & Orchestration Hub
│   ├── repos.json              # Source of truth for all repositories
│   ├── workflows/              # GitHub Actions automation
│   ├── scripts/                # PowerShell automation scripts
│   └── configs/                # Validation, sync, deployment rules
│
├── docs/              # Centralized documentation
│   ├── ARCHITECTURE.md         # System design and structure
│   ├── REPOSITORY_GUIDELINES.md # How repos work together
│   └── GETTING_STARTED.md      # Step-by-step automation guide
│
├── wiki/                       # Team wiki & knowledge base
│   └── HOME.md                 # Wiki home page
│
└── [Managed Repositories]
    ├── ai-control-plane/       # AI governance platform (Core)
    ├── AISolution/             # AI solution (Core)
    ├── ai-control-plane-ui/    # Control plane UI (Service)
    ├── control-plane-docs-service/  # Docs service (Service)
    └── vmpatching/             # Operations (Operations)
```

**→ Start here:** [Workspace Setup Guide (Wiki)](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Getting-Started-Workspace-Setup)

## Repositories

### 1. **vmpatching**
Main operations repository containing:
- VM patching automation workflows
- Infrastructure as Code (Terraform/Bicep)
- Documentation and runbooks
- GitHub Actions workflows

### 2. **ai-control-plane**
Dedicated repository for AI Solution Control Plane:
- Architecture and governance documentation
- Control plane presentations and diagrams
- Infrastructure templates
- Deployment automation

### 3. **control-plane-docs-service**
Microservice for documentation conversion:
- FastAPI REST API for document conversion
- CLI tool for local development
- Converts Markdown + Mermaid to PDF/DOCX
- Docker containerized for deployment

## Getting Started

### Clone All Repositories
```powershell
.\scripts\clone-all.ps1
```

### Open in VS Code
```powershell
code ai-control-plane.code-workspace
```

This opens all repositories in a single VS Code workspace.

## Development Workflow

### Working Across Multiple Repos

1. **Use the VS Code Workspace** - All repos visible in one window
2. **Git Operations** - Each repo has its own Git history
3. **Cross-Repository Changes** - Coordinate via issues and PRs

### Common Tasks

#### Update All Repositories
```powershell
# From aevenoperation directory
Get-ChildItem -Directory | Where-Object { Test-Path (Join-Path $_.FullName ".git") } | ForEach-Object {
    Push-Location $_.FullName
    Write-Host "Updating $($_.Name)..." -ForegroundColor Cyan
    git pull
    Pop-Location
}
```

#### Check Status Across All Repos
```powershell
Get-ChildItem -Directory | Where-Object { Test-Path (Join-Path $_.FullName ".git") } | ForEach-Object {
    Push-Location $_.FullName
    Write-Host "`n=== $($_.Name) ===" -ForegroundColor Yellow
    git status -s
    Pop-Location
}
```

## Repository Relationships

```mermaid
graph TD
    A[vmpatching] -->|Source for| B[ai-control-plane]
    B -->|Uses| C[control-plane-docs-service]
    A -->|CI/CD Workflows| C
    
    style A fill:#e1f5ff
    style B fill:#fff4e1
    style C fill:#e8f5e9
```

## � Quick Start

### 1. Understand the Workspace
Read the guide to understand how this workspace is organized and used:
```bash
# View workspace guide (redirects to wiki)
cat CENTRAL_WORKSPACE_GUIDE.md

# Or visit the wiki directly
# https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Getting-Started-Workspace-Setup
```

### 2. View Managed Repositories
See all repositories and their metadata:
```powershell
cat .automation/repos.json | ConvertFrom-Json | 
  Select-Object -ExpandProperty repositories | 
  Format-Table id, name, type, dependencies
```

### 3. Run Validation
Validate all repositories in the workspace:
```powershell
.\.automation\scripts\validate-repos.ps1 -all
```

### 4. Sync Documentation
Sync central documentation to all repositories:
```powershell
.\.automation\scripts\sync-documentation.ps1 -dryrun
```

**→ Full guide:** [docs/GETTING_STARTED.md](docs/GETTING_STARTED.md)

---

## 📚 Managed Repositories

| Repository | Type | Purpose | Status |
|---|---|---|---|
| **ai-control-plane** | Core | AI governance & multi-cloud orchestration | Active |
| **AISolution** | Core | AI solution implementation | Active |
| **ai-control-plane-ui** | Service | Control plane UI & dashboard | Active |
| **control-plane-docs-service** | Service | Document conversion microservice | Active |
| **vmpatching** | Operations | VM patching & infrastructure | Active |

See [docs/REPOSITORY_GUIDELINES.md](docs/REPOSITORY_GUIDELINES.md) for detailed information.

---

## 🤖 Automation Features

### Validation Workflow
- **Runs**: Daily + on every push
- **Checks**: Repository structure, dependencies, configuration
- **Output**: Validation report with status

### Synchronization Workflow
- **Runs**: Daily (3 AM UTC)
- **Syncs**: Documentation, templates, shared configurations
- **Target**: All managed repositories

### Deployment Orchestration
- **Strategy**: Sequential with dependency validation
- **Respects**: Repository dependencies defined in repos.json
- **Features**: Pre-deployment checks, health verification, auto-rollback

### Scheduled Maintenance
- **Daily**: Validation and documentation sync
- **Weekly**: Dependency updates, security scans
- **Monthly**: Full compliance audit

**→ Details:** [.automation/AUTOMATION_GUIDE.md](.automation/AUTOMATION_GUIDE.md)

---

## 📖 Documentation

### Team Wiki (Primary Knowledge Base)
🌐 **[Visit the Team Wiki](https://github.com/aevenoperation/ai-control-plane-workspace/wiki)** - Collaborative knowledge hub

**Quick Links:**
- [Platform Vision](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Overview/Platform-Vision) - Strategic objectives and roadmap
- [Quick Start Guide](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Getting-Started/Quick-Start-Guide) - Get up and running in 5 minutes
- [System Architecture](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Architecture/System-Overview) - Platform design and components
- [Operations Runbooks](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Operations) - Troubleshooting and procedures
- [Governance & Policies](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Governance) - Standards and contribution guidelines

**Contributing to Wiki:**
- [WIKI_CONTRIBUTING.md](WIKI_CONTRIBUTING.md) - Complete wiki contribution guide
- [Wiki Templates](docs/wiki-templates/) - Standard templates for consistent documentation

### Core Documentation (Versioned)
- [**CENTRAL_WORKSPACE_GUIDE.md**](CENTRAL_WORKSPACE_GUIDE.md) - Workspace overview (→ redirects to [Workspace Setup Wiki](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Getting-Started-Workspace-Setup))
- [**docs/ARCHITECTURE.md**](docs/ARCHITECTURE.md) - Detailed multi-repo system design
- [**docs/REPOSITORY_GUIDELINES.md**](docs/REPOSITORY_GUIDELINES.md) - Repository coordination and dependencies
- [**docs/GETTING_STARTED.md**](docs/GETTING_STARTED.md) - Automation step-by-step guides

### Automation Documentation
- [**.automation/AUTOMATION_GUIDE.md**](.automation/AUTOMATION_GUIDE.md) - Automation detailed guide
- [**.automation/repos.json**](.automation/repos.json) - Repository manifest (source of truth)
- [**.automation/configs/**](.automation/configs/) - Configuration files
- **Wiki**: [Automation Framework](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Operations-Automation-Framework) - Operator-focused automation guide
- **Wiki**: [Repository Manifest](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Reference-Repository-Manifest) - repos.json schema documentation

---

## 🔧 Key Files

| File | Purpose |
|---|---|
| [.automation/repos.json](.automation/repos.json) | **Source of truth** for all repository metadata |
| [.automation/workflows/](.automation/workflows/) | GitHub Actions automation workflows |
| [.automation/scripts/](.automation/scripts/) | PowerShell automation scripts |
| [.automation/configs/](.automation/configs/) | Validation, sync, and deployment rules |
| [docs/](docs/) | Centralized documentation |
| [wiki/](wiki/) | Team wiki and knowledge base |

---

## 📋 Repository Manifest (repos.json)

The `.automation/repos.json` file is the **single source of truth** for the workspace:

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
    },
    // ... other repositories
  ]
}
```

**Use this file to**:
- List all managed repositories
- Define repository types and purposes
- Specify dependencies
- Configure automation

---

## 🎯 Common Tasks

### Add a New Repository
1. Update `.automation/repos.json`
2. Update configuration files in `.automation/configs/`
3. Create GitHub Actions workflows if needed
4. Run validation: `.\.automation\scripts\validate-repos.ps1 -all`

See [docs/GETTING_STARTED.md](docs/GETTING_STARTED.md#task-1-add-a-new-repository)

### Change Repository Dependencies
1. Update `dependencies` in `.automation/repos.json`
2. Verify no circular dependencies
3. Update deployment phases in `.automation/configs/deployment-rules.json`
4. Run validation: `.\.automation\scripts\validate-repos.ps1 -all`

See [docs/GETTING_STARTED.md](docs/GETTING_STARTED.md#task-2-change-repository-dependencies)

### Trigger Deployment
1. Go to GitHub Actions tab
2. Select "Orchestrate Deployments"
3. Choose environment (dev, staging, production)
4. Click "Run workflow"

See [docs/GETTING_STARTED.md](docs/GETTING_STARTED.md#task-4-trigger-deployment)

---

## 🔄 Development Workflow

```
Developer makes changes in repository
    ↓
Commit and push
    ↓
Validation workflow runs (checks dependencies)
    ↓
If valid: Documentation sync workflow
    ↓
Central workspace updated
    ↓
Team notified of changes
```

---

## 🚀 Deployment Flow

```
1. Trigger deployment orchestration
   ↓
2. Pre-deployment validation
   ↓
3. Phase 1: Core repositories (ai-control-plane, AISolution)
   ↓
4. Phase 2: Service repositories (parallel if no dependencies)
   ↓
5. Phase 3: Operations repositories
   ↓
6. Health checks and verification
   ↓
7. Report results to team
```

---

## 💡 Best Practices

### 1. Keep repos.json Updated
Always update the manifest when repositories change.

### 2. Test Before Deploying
- Run validation first
- Use dry-run for deployments
- Test in staging before production

### 3. Use Centralized Configuration
- Define shared configs in central workspace
- Reference from individual repositories
- Avoid duplication

### 4. Document Everything
- Explain why repositories exist
- Document dependencies clearly
- Keep runbooks current
- Update team wiki

### 5. Follow Dependency Rules
- No circular dependencies
- Deploy in dependency order
- Validate before each phase

---

## 📚 Help & Resources

### Getting Started
- [CENTRAL_WORKSPACE_GUIDE.md](CENTRAL_WORKSPACE_GUIDE.md) - Start here (→ [Wiki](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Getting-Started-Workspace-Setup))
- [docs/GETTING_STARTED.md](docs/GETTING_STARTED.md) - Step-by-step guides
- [wiki/HOME.md](wiki/HOME.md) - Team wiki home

### Documentation
- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) - System architecture
- [docs/REPOSITORY_GUIDELINES.md](docs/REPOSITORY_GUIDELINES.md) - How repos work together
- [.automation/AUTOMATION_GUIDE.md](.automation/AUTOMATION_GUIDE.md) - Automation details

### Configuration
- [.automation/repos.json](.automation/repos.json) - Repository manifest
- [.automation/configs/](automation/configs/) - Automation configuration

### Support
- Check the Team Wiki for FAQs
- Review GitHub Actions logs for workflow issues
- Create an issue for problems or suggestions

---

## 📞 Support & Contribution

### Reporting Issues
Issues affecting multiple repositories should be created in this workspace.

### Contributing

**Code & Infrastructure**:
1. Read [CONTRIBUTING.md](CONTRIBUTING.md) for general contribution guidelines
2. Read [docs/REPOSITORY_GUIDELINES.md](docs/REPOSITORY_GUIDELINES.md) for repository coordination
3. Create a PR with clear description
4. Ensure validation passes
5. Wait for team review

**Wiki & Documentation**:
1. Read [WIKI_CONTRIBUTING.md](WIKI_CONTRIBUTING.md) for wiki contribution guidelines
2. Use templates from [docs/wiki-templates/](docs/wiki-templates/) for consistent formatting
3. Follow the style guide and review process
4. Get approval from page owner

### Feedback
Have suggestions for the automation or documentation?
- Create an issue in this repository
- Discuss in team meetings
- Update the wiki with improvements

---

## 📄 License

This workspace uses the same license as the AI Control Plane. See individual repositories for license details.

---

## 🔗 Related Repositories

- **Main Platform**: [ai-control-plane](ai-control-plane/)
- **AI Solution**: [AISolution](AISolution/)
- **UI**: [ai-control-plane-ui](ai-control-plane-ui/)
- **Documentation Service**: [control-plane-docs-service](control-plane-docs-service/)
- **Operations**: [vmpatching](vmpatching/)

---

**Last Updated**: December 2025  
**Status**: Active  
**Maintained By**: DevOps Team
- Create circular dependencies
- Make breaking changes without coordination
- Mix unrelated concerns in one repository

## Branching Strategy

Each repository follows the same branching model:
- `main` - Production-ready code
- `develop` - Integration branch (if needed)
- `feature/*` - New features
- `fix/*` - Bug fixes
- `copilot/*` - AI-assisted development

## CI/CD Integration

- **vmpatching**: GitHub Actions for infrastructure deployment
- **ai-control-plane**: Documentation publishing workflows
- **control-plane-docs-service**: Docker image builds and tests

## Contact

Organization: aevenoperation
Visibility: Internal (accessible to all organization members)
