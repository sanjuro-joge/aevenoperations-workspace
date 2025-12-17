# Getting Started

**Navigation**: [Home](Home) > Getting Started

Welcome to the Getting Started section! This section provides hands-on guides to help you quickly onboard and become productive with the AI Control Plane platform.

---

## In This Section

### Essential Guides

#### [Prerequisites](Getting-Started/Prerequisites)
Set up your development environment with all required tools and access.

**Topics covered:**
- Required software and tools
- Cloud account setup (Azure, AWS, GCP)
- GitHub access and permissions
- Development environment configuration

#### [Quick Start Guide](Getting-Started/Quick-Start-Guide)
Get started in 5 minutes with your first validation, dashboard view, and test deployment.

**Topics covered:**
- 5-minute quickstart workflow
- Run your first repository validation
- View monitoring dashboards
- Deploy a test resource
- Verify successful operations

#### [First Deployment](Getting-Started/First-Deployment)
Learn how to deploy to development environment and monitor the deployment workflow.

**Topics covered:**
- Deploy to dev environment
- Understand deployment phases
- Monitor deployment status
- Verify successful deployment
- Troubleshoot common issues

#### [Workspace Setup](Getting-Started/Workspace-Setup)
Clone the central workspace and configure your local development environment.

**Topics covered:**
- Clone workspace repository
- Configure local environment
- Install automation tools
- Validate setup
- Development workflow overview

#### [Common Workflows](Getting-Started/Common-Workflows)
Master daily development tasks including making changes, running tests, and submitting pull requests.

**Topics covered:**
- Daily development workflow
- Making changes to repositories
- Running validation and tests
- Submitting pull requests
- Code review process

---

## Quick Start Path

### 🚀 Get Up and Running in 15 Minutes

**Step 1: Prerequisites (5 minutes)**
- Install required tools: Git, PowerShell 7+, Azure CLI
- Configure GitHub access
- Set up Azure credentials

**Step 2: Clone Workspace (2 minutes)**
```bash
git clone https://github.com/aevenoperation/ai-control-plane-workspace.git
cd ai-control-plane-workspace
```

**Step 3: Validate Setup (3 minutes)**
```powershell
# Run validation on all repositories
.\.automation\scripts\validate-repos.ps1 -all
```

**Step 4: Explore (5 minutes)**
- View repository structure
- Check `.automation/repos.json`
- Browse documentation in `docs/`
- Explore monitoring dashboards

**✅ You're ready to go!**

---

## Learning Paths

### Path 1: Platform Engineer
Perfect for engineers who will build and maintain platform infrastructure.

1. ✅ [Prerequisites](Getting-Started/Prerequisites) - Install tools
2. ✅ [Workspace Setup](Getting-Started/Workspace-Setup) - Configure environment
3. ✅ [Quick Start Guide](Getting-Started/Quick-Start-Guide) - First steps
4. ➡️ [System Overview](Architecture/System-Overview) - Architecture deep dive
5. ➡️ [CLI Tools](Reference/CLI-Tools) - Development tools
6. ➡️ [Contribution Guide](Governance/Contribution-Guide) - Contributing code

### Path 2: SRE / Operations
Perfect for SREs and operations engineers running production systems.

1. ✅ [Quick Start Guide](Getting-Started/Quick-Start-Guide) - Platform basics
2. ➡️ [Operations Overview](Operations/Overview) - Operations philosophy
3. ➡️ [Monitoring Dashboards](Operations/Monitoring-Dashboards) - Key metrics
4. ➡️ [Runbooks](Operations/Runbooks) - Operational procedures
5. ➡️ [Troubleshooting](Operations/Troubleshooting) - Solve issues

### Path 3: Developer / Contributor
Perfect for developers contributing to platform repositories.

1. ✅ [Prerequisites](Getting-Started/Prerequisites) - Setup environment
2. ✅ [Workspace Setup](Getting-Started/Workspace-Setup) - Clone repos
3. ✅ [Common Workflows](Getting-Started/Common-Workflows) - Development flow
4. ➡️ [Contribution Guide](Governance/Contribution-Guide) - How to contribute
5. ➡️ [API Reference](Reference/API-Reference) - API docs
6. ➡️ [Change Management](Governance/Change-Management) - Change process

---

## Common First Tasks

### Task 1: Run Repository Validation
Validate all managed repositories against governance rules.

```powershell
# Validate all repositories
.\.automation\scripts\validate-repos.ps1 -all

# Validate specific repository
.\.automation\scripts\validate-repos.ps1 -repo ai-control-plane
```

**Learn more**: [Validation CLI](Reference/CLI-Tools/Validation-CLI)

### Task 2: View Monitoring Dashboards
Access platform health and governance metrics.

- Platform Health: [Dashboard Link](Operations/Monitoring-Dashboards/Platform-Health)
- Governance Metrics: [Dashboard Link](Operations/Monitoring-Dashboards/Governance-Metrics)
- Cost Monitoring: [Dashboard Link](Operations/Monitoring-Dashboards/Cost-Monitoring)

**Learn more**: [Monitoring Dashboards](Operations/Monitoring-Dashboards)

### Task 3: Deploy to Dev Environment
Deploy a service to development environment.

```powershell
# Deploy all services to dev
.\.automation\scripts\deploy-orchestration.ps1 -environment dev

# Deploy specific service
.\.automation\scripts\deploy-orchestration.ps1 -repo ai-control-plane-ui -environment dev
```

**Learn more**: [First Deployment](Getting-Started/First-Deployment)

### Task 4: Sync Documentation
Synchronize documentation from central workspace to repositories.

```powershell
# Preview sync (dry run)
.\.automation\scripts\sync-documentation.ps1 -dryrun

# Execute sync
.\.automation\scripts\sync-documentation.ps1 -force
```

**Learn more**: [Sync CLI](Reference/CLI-Tools/Sync-CLI)

---

## Video Tutorials

### Introduction Series
- 🎥 **Platform Overview** (5 min) - High-level introduction
- 🎥 **Environment Setup** (10 min) - Step-by-step installation
- 🎥 **First Deployment** (15 min) - Complete deployment walkthrough

### Advanced Topics
- 🎥 **Multi-Repository Orchestration** (20 min)
- 🎥 **Governance Workflows** (25 min)
- 🎥 **Troubleshooting Guide** (30 min)

*Note: Video tutorials coming soon in Phase 2*

---

## Quick Reference

### Essential Commands

```powershell
# Validation
.\.automation\scripts\validate-repos.ps1 -all
.\.automation\scripts\validate-repos.ps1 -repo <repo-name>

# Synchronization
.\.automation\scripts\sync-documentation.ps1 -dryrun
.\.automation\scripts\sync-documentation.ps1 -force

# Deployment
.\.automation\scripts\deploy-orchestration.ps1 -environment dev
.\.automation\scripts\deploy-orchestration.ps1 -repo <repo-name> -environment <env>

# Repository Info
Get-Content .automation\repos.json | ConvertFrom-Json
```

### Essential Files

| File | Purpose |
|------|---------|
| `.automation/repos.json` | Repository manifest (source of truth) |
| `docs/ARCHITECTURE.md` | System architecture |
| `docs/GETTING_STARTED.md` | Automation guide |
| `.automation/workflows/` | GitHub Actions workflows |
| `.automation/configs/` | Validation and sync rules |

---

## Troubleshooting First Steps

### Setup Issues
**Problem**: Can't run PowerShell scripts  
**Solution**: Run `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`

**Problem**: Azure authentication fails  
**Solution**: Run `az login` and verify subscription access

**Problem**: Repository validation fails  
**Solution**: Check [Common Issues](Operations/Troubleshooting/Common-Issues)

### Getting Help
- Check [Troubleshooting Guide](Operations/Troubleshooting)
- Review [Common Issues](Operations/Troubleshooting/Common-Issues)
- Contact DevOps team for platform questions
- Create issue in workspace repository

---

## Next Steps

### After Setup
1. ✅ Complete setup and run first validation
2. ➡️ Explore [Architecture](Architecture) section for technical details
3. ➡️ Review [Operations](Operations) for runbooks and monitoring
4. ➡️ Check [Reference](Reference) for API and CLI documentation
5. ➡️ Read [Governance](Governance) for contribution guidelines

### Contribute to Platform
- Read [Contribution Guide](Governance/Contribution-Guide)
- Understand [Change Management](Governance/Change-Management)
- Review [Ownership Matrix](Governance/Ownership-Matrix)

---

## See Also

- [Overview Section](Overview) - Platform vision and concepts
- [Architecture Section](Architecture) - Technical architecture
- [Operations Section](Operations) - Operational procedures
- [Reference Section](Reference) - API and CLI documentation

---

**Last Updated**: December 16, 2025  
**Section Owner**: DevOps Team  
**Review Cycle**: Quarterly
