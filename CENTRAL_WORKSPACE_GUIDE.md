# AI Control Plane Workspace - Central Hub Guide

> **Quick Links**: [Team Wiki](https://github.com/aevenoperation/ai-control-plane-workspace/wiki) | [Documentation Index](DOCUMENTATION_INDEX.md) | [Contributing](CONTRIBUTING.md)

## What is This Repository?

**AI Control Plane Workspace** is the **centralized orchestration hub** for managing all AI Control Plane repositories and automating cross-repository processes.

### Key Responsibilities

✅ **Centralized Documentation** - Wiki, runbooks, guides for all repos  
✅ **Automation & Orchestration** - Cross-repo workflows and process automation  
✅ **Configuration Management** - Shared configs, templates, and rules  
✅ **Repository Coordination** - Manage dependencies and synchronization  
✅ **Team Communication** - Central source of truth for process documentation  

---

## Repository Structure

### 📁 `.automation/` - Automation Hub
Contains all automation, orchestration, and cross-repo management

```
.automation/
├── repos.json                    # Repository inventory (source of truth)
├── AUTOMATION_GUIDE.md           # How to use automation features
├── workflows/                    # GitHub Actions workflows
│   ├── sync-repos.yml           # Sync across repositories
│   ├── validate-all.yml         # Multi-repo validation
│   └── deploy-orchestration.yml # Orchestrated deployments
├── scripts/                      # PowerShell/Bash automation scripts
│   ├── sync-documentation.ps1
│   ├── validate-repos.ps1
│   └── update-dependencies.ps1
└── configs/                      # Configuration and rules
    ├── deployment-rules.json
    └── validation-rules.json
```

**→ See [.automation/AUTOMATION_GUIDE.md](.automation/AUTOMATION_GUIDE.md) for details**

### 📚 `docs/` - Centralized Docs
High-level documentation covering multiple repositories

- Architecture and design decisions
- Cross-repository workflows and procedures
- Integration guides
- Deployment runbooks
- Troubleshooting guides

### 📖 `wiki/` - Team Wiki
Collaboratively maintained knowledge base

- Getting started guides
- FAQ and common issues
- Team processes and standards
- Reference materials
- Decision logs

### 📋 `docs/` - Cross-Repo Docs
Documentation shared across the workspace

---

## Managed Repositories

### 🔷 Core Repositories
| Repository | Purpose | Status |
|---|---|---|
| [ai-control-plane](ai-control-plane/) | AI governance, multi-cloud orchestration, control plane | Active |
| [AISolution](AISolution/) | AI solution implementation and deployment | Active |

### 🔶 Service Repositories
| Repository | Purpose | Status |
|---|---|---|
| [ai-control-plane-ui](ai-control-plane-ui/) | Control plane user interface and dashboard | Active |
| [control-plane-docs-service](control-plane-docs-service/) | Documentation conversion microservice | Active |

### 🔴 Operations Repositories
| Repository | Purpose | Status |
|---|---|---|
| [vmpatching](vmpatching/) | VM patching and infrastructure operations | Active |

---

## Getting Started

### 1. Understand the Structure
```bash
# View repository metadata
cat .automation/repos.json

# Read automation guide
cat .automation/AUTOMATION_GUIDE.md

# Check centralized documentation
ls -la docs/
```

### 2. Run Automation Scripts
```powershell
# Validate all repositories
.\.automation\scripts\validate-repos.ps1 -all

# Sync documentation
.\.automation\scripts\sync-documentation.ps1

# Check repository status
.\.automation\scripts\validate-repos.ps1 -repo ai-control-plane
```

### 3. View Repository Dependencies
```powershell
# See which repos depend on which
Get-Content .automation/repos.json | ConvertFrom-Json | 
  Select-Object -ExpandProperty repositories |
  Where-Object { $_.dependencies.Count -gt 0 }
```

---

## Key Workflows

### 📦 Synchronization Workflow
Keeps configurations, templates, and documentation in sync

```
Central Workspace → ai-control-plane
                  → ai-control-plane-ui
                  → AISolution
                  → vmpatching
                  → control-plane-docs-service
```

**Runs**: Daily at 2 AM UTC  
**Triggers**: On demand via GitHub Actions  
**Output**: Synced files in each repository

### ✅ Validation Workflow
Ensures consistency and compliance across all repos

```
Validate ai-control-plane
    ↓ (dependencies: none)
Validate AISolution
    ↓ (depends on: ai-control-plane)
Validate ai-control-plane-ui
    ↓ (depends on: ai-control-plane)
Validate control-plane-docs-service
Validate vmpatching
```

### 🚀 Deployment Orchestration Workflow
Orchestrates deployments respecting dependencies

```
Deploy ai-control-plane (no deps) →
    ↓
Deploy AISolution (depends on control-plane) →
    ↓
Deploy ai-control-plane-ui (depends on control-plane)
```

---

## Using repos.json

The `repos.json` file is the **single source of truth** for all repository information.

### Key Features

1. **Repository Inventory** - Lists all repos and their metadata
2. **Dependency Tracking** - Defines which repos depend on which
3. **Automation Configuration** - Specifies which workflows are enabled
4. **Purpose Tracking** - Documents what each repo is responsible for

### Example Usage

```powershell
# Load repository data
$repos = Get-Content .automation/repos.json | ConvertFrom-Json

# Find all repositories with automation enabled
$repos.repositories | Where-Object { $_.automation.enabled }

# Find dependencies for a specific repo
$repos.repositories | 
  Where-Object { $_.id -eq "AISolution" } | 
  Select-Object -ExpandProperty dependencies
```

---

## Automation & Orchestration

### Available Scripts

| Script | Purpose | Frequency |
|--------|---------|-----------|
| `sync-documentation.ps1` | Sync docs across repos | Daily |
| `validate-repos.ps1` | Validate all repos | On push |
| `update-dependencies.ps1` | Update shared dependencies | Weekly |
| `manage-secrets.ps1` | Manage GitHub secrets | On demand |

### GitHub Actions Workflows

All workflows automatically:
- ✅ Validate changes
- ✅ Check dependencies
- ✅ Run cross-repo tests
- ✅ Sync configurations
- ✅ Update documentation

### Manual Triggers

```bash
# Via GitHub CLI
gh workflow run sync-repos.yml
gh workflow run validate-all.yml
gh workflow run deploy-orchestration.yml

# View workflow status
gh workflow list
gh run list
```

---

## Contributing

### Adding a New Repository

1. **Update repos.json**
   ```json
   {
     "id": "new-repo",
     "name": "New Repository",
     "type": "service|core|operations",
     "dependencies": ["ai-control-plane"],
     "automation": { "enabled": true }
   }
   ```

2. **Update synchronization rules** in `.automation/scripts/sync-documentation.ps1`

3. **Add validation rules** in `.automation/configs/validation-rules.json`

4. **Create GitHub Actions workflow** if needed

5. **Document in this guide**

### Modifying Automation

1. Edit workflows in `.automation/workflows/`
2. Test locally with `act` or in a feature branch
3. Update documentation
4. Create pull request with changes

### Updating Documentation

1. Add content to `docs/` or `wiki/`
2. Update indices and cross-references
3. Link from individual repository READMEs
4. Keep synchronized with automation

---

## Best Practices

### 1. Keep repos.json Updated
- Add new repos immediately
- Update dependencies when they change
- Document the purpose of each repo

### 2. Use Centralized Configuration
- Define shared configs here
- Reference them from individual repos
- Avoid duplication

### 3. Document Everything
- Explain automation workflows
- Keep runbooks current
- Link to related documentation

### 4. Test Automation
- Validate scripts before merging
- Use dry-run mode when available
- Test in staging first

### 5. Communicate Changes
- Update this guide when structure changes
- Notify team of new workflows
- Document breaking changes

---

## Directory Reference

```
ai-control-plane-workspace/
├── .automation/                     # ⭐ Automation Hub
│   ├── repos.json                  # Source of truth for repos
│   ├── AUTOMATION_GUIDE.md         # How to use automation
│   ├── workflows/                  # GitHub Actions
│   ├── scripts/                    # Automation scripts
│   └── configs/                    # Configuration files
├── docs/                   # Centralized documentation
├── wiki/                           # Team wiki
├── docs/                           # Cross-repo documentation
├── scripts/                        # Workspace-level scripts
├── ai-control-plane/               # Main control plane repo
├── AISolution/                     # AI solution repo
├── ai-control-plane-ui/            # UI repo
├── control-plane-docs-service/     # Docs service repo
├── vmpatching/                     # Operations repo
├── README.md                       # Workspace overview
└── CENTRAL_WORKSPACE_GUIDE.md      # This file
```

---

## Support & Troubleshooting

### Common Issues

**Q: How do I run automation manually?**  
A: Use `gh workflow run <workflow-name>` or trigger via GitHub UI

**Q: How do I sync a specific repository?**  
A: Edit `sync-rules.json` and run `sync-documentation.ps1 -repo <id>`

**Q: Where do I find logs?**  
A: Check GitHub Actions "Run details" tab for workflow logs

**Q: How do I add a new automation task?**  
A: See [.automation/AUTOMATION_GUIDE.md](.automation/AUTOMATION_GUIDE.md) - "Adding a New Repository" section

### Getting Help

1. Check documentation in `docs/` folder
2. Review `.automation/AUTOMATION_GUIDE.md`
3. Look at existing GitHub Actions workflows
4. Check repository-specific README files

---

## Next Steps

1. ✅ Read [.automation/AUTOMATION_GUIDE.md](.automation/AUTOMATION_GUIDE.md)
2. ✅ Review `.automation/repos.json`
3. ✅ Explore `docs/` folder
4. ✅ Check GitHub Actions workflows
5. ✅ Run validation: `.\.automation\scripts\validate-repos.ps1 -all`

---

## Related Documentation

- [Automation Guide](.automation/AUTOMATION_GUIDE.md)
- [Repository Manifest](.automation/repos.json)
- [Main README](./README.md)
- Individual repository READMEs
