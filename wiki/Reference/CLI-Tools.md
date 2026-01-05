# CLI Tools

**Navigation**: [Home](../Home) > [Reference](../Reference) > CLI Tools

Command-line tools for automation, validation, and deployment.

---

## Overview

The AI Control Plane platform provides several PowerShell-based CLI tools for automation, validation, synchronization, and deployment tasks. These tools are located in the `.automation/scripts/` directory.

---

## Available Tools

### [Validation CLI](CLI-Tools/Validation-CLI)
Repository validation commands and rules.

**Purpose**: Validate repository configuration and dependencies

**Usage**:
```powershell
# Validate all repositories
.\.automation\scripts\validate-repos.ps1 -all

# Validate specific repository
.\.automation\scripts\validate-repos.ps1 -repo ai-control-plane
```

### [Sync CLI](CLI-Tools/Sync-CLI)
Documentation synchronization commands and conflict resolution.

**Purpose**: Synchronize documentation across repositories

**Usage**:
```powershell
# Preview sync (dry run)
.\.automation\scripts\sync-documentation.ps1 -dryrun

# Execute sync
.\.automation\scripts\sync-documentation.ps1 -force
```

### [Deployment CLI](CLI-Tools/Deployment-CLI)
Deployment orchestration commands and rollback procedures.

**Purpose**: Deploy services to target environments

**Usage**:
```powershell
# Deploy to dev environment
.\.automation\scripts\deploy-orchestration.ps1 -environment dev

# Deploy specific service
.\.automation\scripts\deploy-orchestration.ps1 -repo ai-control-plane-ui -environment dev
```

---

## Installation

### Prerequisites

- PowerShell 7+ installed
- Azure CLI installed
- Git installed
- GitHub CLI (optional)

### Setup

```powershell
# Clone workspace
git clone https://github.com/aevenoperation/ai-control-plane-workspace.git
cd ai-control-plane-workspace

# Set execution policy
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned

# Authenticate to Azure
az login
```

---

## Common Options

### Global Options

All CLI tools support these common options:

| Option | Description | Example |
|--------|-------------|---------|
| `-verbose` | Enable verbose logging | `-verbose` |
| `-whatif` | Show what would happen | `-whatif` |
| `-force` | Skip confirmations | `-force` |
| `-help` | Show help message | `-help` |

---

## Command Reference

### Repository Management

```powershell
# List all managed repositories
Get-Content .automation\repos.json | ConvertFrom-Json | 
  Select-Object -ExpandProperty repositories

# Get repository details
$repos = Get-Content .automation\repos.json | ConvertFrom-Json
$repos.repositories | Where-Object { $_.id -eq "ai-control-plane" }
```

### Validation Commands

```powershell
# Validate all repositories
.\.automation\scripts\validate-repos.ps1 -all

# Validate with verbose output
.\.automation\scripts\validate-repos.ps1 -all -verbose

# Validate specific repository
.\.automation\scripts\validate-repos.ps1 -repo ai-control-plane
```

### Sync Commands

```powershell
# Preview sync changes
.\.automation\scripts\sync-documentation.ps1 -dryrun

# Execute sync with confirmation
.\.automation\scripts\sync-documentation.ps1

# Force sync without confirmation
.\.automation\scripts\sync-documentation.ps1 -force

# Sync specific repository
.\.automation\scripts\sync-documentation.ps1 -repo ai-control-plane -force
```

### Deployment Commands

```powershell
# Deploy to dev
.\.automation\scripts\deploy-orchestration.ps1 -environment dev

# Deploy specific service to stage
.\.automation\scripts\deploy-orchestration.ps1 `
  -repo ai-control-plane-ui `
  -environment stage

# Deploy with rollback option
.\.automation\scripts\deploy-orchestration.ps1 `
  -environment prod `
  -allowRollback
```

---

## Environment Variables

### Required Variables

```powershell
# Azure subscription
$env:AZURE_SUBSCRIPTION_ID = "your-subscription-id"
$env:AZURE_TENANT_ID = "your-tenant-id"

# GitHub token (optional)
$env:GITHUB_TOKEN = "your-github-token"
```

---

## Troubleshooting

### Script Execution Blocked

**Error**: "cannot be loaded because running scripts is disabled"

**Solution**:
```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```

### Azure Authentication Failed

**Error**: "Authentication failed"

**Solution**:
```bash
az login
az account set --subscription "your-subscription-id"
```

### Module Not Found

**Error**: "The term 'X' is not recognized"

**Solution**:
```powershell
Install-Module -Name Az -Scope CurrentUser -Force
Install-Module -Name Microsoft.Graph -Scope CurrentUser -Force
```

---

## See Also

- [Validation CLI](CLI-Tools/Validation-CLI) - Validation tool details
- [Configuration Schemas](Configuration-Schemas) - Schema reference
- [API Reference](API-Reference) - REST API documentation
- [PowerShell Modules](PowerShell-Modules) - Module reference

---

**Last Updated**: January 5, 2026  
**Section Owner**: Platform Team  
**Review Cycle**: Quarterly
