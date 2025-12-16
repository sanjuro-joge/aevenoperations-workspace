# Team Wiki - AI Control Plane

Welcome to the AI Control Plane team wiki. This is your collaborative knowledge base.

## Quick Navigation

### 📚 Essential Guides
- [Getting Started with Automation](../docs/GETTING_STARTED.md) - Step-by-step automation guide
- [Automation Guide](../.automation/AUTOMATION_GUIDE.md) - How automation works
- [Architecture Overview](../docs/ARCHITECTURE.md) - System design and structure
- [Repository Guidelines](../docs/REPOSITORY_GUIDELINES.md) - How repos work together

### 🔧 Common Tasks
- **Running Validation**: See [Getting Started](../docs/GETTING_STARTED.md#task-1-run-validation)
- **Adding a Repository**: See [Getting Started](../docs/GETTING_STARTED.md#task-1-add-a-new-repository)
- **Triggering Deployment**: See [Getting Started](../docs/GETTING_STARTED.md#task-4-trigger-deployment)
- **Syncing Documentation**: See [Getting Started](../docs/GETTING_STARTED.md#task-3-sync-documentation)

### 📋 Reference
- [Repository Manifest](../.automation/repos.json)
- [Automation Configuration](../.automation/configs/)
- [GitHub Actions Workflows](../.automation/workflows/)

### 🆘 Help & Support
- [FAQ](#faq)
- [Troubleshooting](../docs/GETTING_STARTED.md#troubleshooting)
- [Glossary](#glossary)

---

## Repository Information

### Active Repositories

| Repo | Type | Owner | Purpose |
|------|------|-------|---------|
| [ai-control-plane](../ai-control-plane/) | Core | Platform | AI governance & multi-cloud orchestration |
| [AISolution](../AISolution/) | Core | AI/ML | AI solution implementation |
| [ai-control-plane-ui](../ai-control-plane-ui/) | Service | Frontend | Control plane UI & dashboard |
| [control-plane-docs-service](../control-plane-docs-service/) | Service | DevOps | Document conversion service |
| [vmpatching](../vmpatching/) | Operations | Ops | VM patching & infrastructure |

See [Repository Guidelines](../docs/REPOSITORY_GUIDELINES.md) for detailed information about each repo.

---

## Getting Started

### For New Team Members
1. Read [Central Workspace Guide](../CENTRAL_WORKSPACE_GUIDE.md)
2. Understand [Architecture](../docs/ARCHITECTURE.md)
3. Check [Repository Guidelines](../docs/REPOSITORY_GUIDELINES.md)
4. Try [Getting Started Guide](../docs/GETTING_STARTED.md)

### For Running Automation
1. Clone the workspace repository
2. Review `.automation/` folder
3. Run validation: `.\.automation\scripts\validate-repos.ps1 -all`
4. Check documentation before making changes

---

## FAQ

### Q: Where is the source of truth for repository information?
**A:** `.automation/repos.json` - This file contains all metadata about managed repositories.

### Q: How do I add a new repository to the workspace?
**A:** See [Getting Started - Add a New Repository](../docs/GETTING_STARTED.md#task-1-add-a-new-repository)

### Q: How do dependencies work?
**A:** Repositories listed in `dependencies` in repos.json must exist. Deployment respects dependency order.

### Q: Can I deploy a repository independently?
**A:** No - always use the orchestration workflow to ensure dependency chain is validated.

### Q: Who can edit repos.json?
**A:** Any team member can propose changes via PR. Should be reviewed by DevOps team.

### Q: How often does synchronization happen?
**A:** Daily at 3 AM UTC. Can also be triggered manually via GitHub Actions.

### Q: What happens if validation fails?
**A:** The failing repository blocks other operations. Fix the issue and re-run validation.

---

## Glossary

**Central Workspace** - This repository (ai-control-plane-workspace). Hub for automation and documentation.

**Managed Repository** - A repository tracked in repos.json as part of the ecosystem.

**Dependency** - When one repository requires another (e.g., ui depends on control-plane).

**Automation Rule** - Configuration that defines how repositories are managed (validation, sync, deployment).

**Synchronization** - Process of copying/updating files from central workspace to managed repositories.

**Validation Workflow** - GitHub Actions workflow that checks repositories against rules.

**Orchestration Workflow** - GitHub Actions workflow that manages multi-repository deployments.

**Dry Run** - Preview of what would happen without actually making changes.

---

## Team Contacts

For issues related to:
- **Automation & Orchestration**: DevOps team
- **Architecture decisions**: Platform team
- **Repository-specific issues**: Check CONTRIBUTING.md in that repo
- **Documentation**: All teams (collaborative)

---

## Resources

- 📖 [Main README](../README.md)
- 📄 [Central Workspace Guide](../CENTRAL_WORKSPACE_GUIDE.md)
- 🔧 [Automation Guide](../.automation/AUTOMATION_GUIDE.md)
- 📊 [Repository Manifest](../.automation/repos.json)
- 🏗️ [Architecture](../docs/ARCHITECTURE.md)
- 📋 [Repository Guidelines](../docs/REPOSITORY_GUIDELINES.md)
- 🚀 [Getting Started](../docs/GETTING_STARTED.md)

---

**Last Updated**: December 2025  
**Status**: Active

*This wiki is maintained collaboratively by all teams. Feel free to add information!*
