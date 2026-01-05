# Workspace Setup

**Navigation**: [Home](../Home) > [Getting Started](../Getting-Started) > Workspace Setup

Learn how to clone the central workspace and configure your local development environment.

---

## Overview

This guide walks you through setting up the AI Control Plane workspace on your local development machine. You'll clone the repository, configure your environment, and validate your setup.

---

## Prerequisites

Before starting, ensure you have completed the [Prerequisites](Prerequisites) guide.

**Required:**
- Git installed and configured
- PowerShell 7+ installed
- Azure CLI installed and authenticated
- GitHub access configured

---

## Step 1: Clone the Workspace

### Clone the Repository

```bash
# Clone the central workspace
git clone https://github.com/aevenoperation/ai-control-plane-workspace.git

# Navigate to the workspace
cd ai-control-plane-workspace
```

### Verify Clone

```bash
# Check repository structure
ls -la

# Expected directories:
# .automation/    - Automation scripts and workflows
# docs/           - Documentation
# wiki/           - Wiki content
# scripts/        - Utility scripts
```

---

## Step 2: Configure Environment

### Set Environment Variables

```powershell
# Set Azure subscription (replace with your subscription ID)
$env:AZURE_SUBSCRIPTION_ID = "your-subscription-id"
$env:AZURE_TENANT_ID = "your-tenant-id"

# Set GitHub token (optional, for API calls)
$env:GITHUB_TOKEN = "your-github-token"
```

### Configure Git

```bash
# Set your Git identity
git config user.name "Your Name"
git config user.email "your.email@example.com"

# Set default branch name
git config init.defaultBranch main
```

---

## Step 3: Install Automation Tools

### PowerShell Modules

```powershell
# Install required PowerShell modules
Install-Module -Name Az -Scope CurrentUser -Force
Install-Module -Name Microsoft.Graph -Scope CurrentUser -Force

# Verify installation
Get-Module -Name Az -ListAvailable
```

### Additional Tools

```bash
# Install Azure CLI (if not already installed)
# Windows: Download from https://aka.ms/installazurecliwindows
# Linux: curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash
# macOS: brew install azure-cli

# Verify Azure CLI
az --version
```

---

## Step 4: Authenticate

### Azure Authentication

```bash
# Login to Azure
az login

# Set default subscription
az account set --subscription "your-subscription-id"

# Verify authentication
az account show
```

### GitHub Authentication

```bash
# Login to GitHub CLI (optional)
gh auth login

# Verify authentication
gh auth status
```

---

## Step 5: Validate Setup

### Run Validation Script

```powershell
# Navigate to automation directory
cd .automation

# Run setup validation
.\scripts\validate-setup.ps1

# Expected output:
# ✅ Git installed and configured
# ✅ PowerShell 7+ detected
# ✅ Azure CLI installed and authenticated
# ✅ Required modules installed
# ✅ Workspace structure valid
```

### Test Repository Access

```powershell
# Validate all managed repositories
.\scripts\validate-repos.ps1 -all

# Expected: Validation passes for all repositories
```

---

## Step 6: Explore the Workspace

### Key Directories

```
ai-control-plane-workspace/
├── .automation/           # Automation scripts and workflows
│   ├── scripts/          # PowerShell automation scripts
│   ├── workflows/        # GitHub Actions workflows
│   └── configs/          # Configuration files
├── docs/                 # Documentation
│   ├── architecture/     # Architecture documentation
│   ├── operations/       # Operations guides
│   └── wiki-planning/    # Wiki planning documents
├── wiki/                 # Wiki content
│   ├── Overview/         # Overview section
│   ├── Getting-Started/  # Getting Started section
│   └── ...               # Other sections
└── scripts/              # Utility scripts
```

### Key Files

- **repos.json** - Repository manifest (source of truth)
- **README.md** - Workspace overview
- **CONTRIBUTING.md** - Contribution guidelines

---

## Troubleshooting

### Common Issues

**Issue**: PowerShell script execution blocked  
**Solution**: 
```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```

**Issue**: Azure authentication fails  
**Solution**:
```bash
az login --use-device-code
az account list --output table
az account set --subscription "your-subscription-id"
```

**Issue**: Git clone fails with authentication error  
**Solution**:
```bash
# Use HTTPS with token
git clone https://github.com/aevenoperation/ai-control-plane-workspace.git

# Or configure SSH key
gh auth login
```

---

## Next Steps

After completing workspace setup:

1. ✅ Read [Common Workflows](Common-Workflows) - Daily development tasks
2. ✅ Try [Quick Start Guide](Quick-Start-Guide) - Run your first validation
3. ✅ Review [Architecture Overview](../Architecture/System-Overview) - Understand the system
4. ✅ Check [Contribution Guide](../Governance/Contribution-Guide) - Learn how to contribute

---

## See Also

- [Prerequisites](Prerequisites) - Required tools and access
- [Quick Start Guide](Quick-Start-Guide) - Get started quickly
- [Common Workflows](Common-Workflows) - Development workflows
- [Troubleshooting](../Operations/Troubleshooting) - Solve common issues

---

**Last Updated**: January 5, 2026  
**Section Owner**: DevOps Team  
**Review Cycle**: Quarterly
