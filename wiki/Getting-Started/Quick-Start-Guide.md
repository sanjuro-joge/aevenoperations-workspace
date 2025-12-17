# Quick Start Guide

**Navigation**: [Home](../Home) > [Getting Started](../Getting-Started) > Quick Start Guide

## Overview

Get up and running with the AI Control Plane platform in just 5 minutes. This guide walks you through cloning the workspace, running your first validation, and viewing dashboards.

## Quick Start (5 Minutes)

### Step 1: Clone Workspace (1 minute)

```bash
# Clone the central workspace
git clone https://github.com/aevenoperation/ai-control-plane-workspace.git
cd ai-control-plane-workspace
```

### Step 2: Verify Configuration (1 minute)

```powershell
# View managed repositories
Get-Content .automation/repos.json | ConvertFrom-Json | 
  Select-Object -ExpandProperty repositories | 
  Format-Table id, name, type
```

### Step 3: Run Validation (2 minutes)

```powershell
# Validate all repositories
.\.automation\scripts\validate-repos.ps1 -all
```

Expected output:
```
✅ Validating ai-control-plane-workspace... PASSED
✅ Validating ai-control-plane... PASSED
✅ Validating AISolution... PASSED
✅ Validating ai-control-plane-ui... PASSED
✅ Validating control-plane-docs-service... PASSED
✅ Validating vmpatching... PASSED

All repositories validated successfully!
```

### Step 4: Explore Dashboards (1 minute)

Access monitoring dashboards:
- **Platform Health**: Check system status
- **Governance Metrics**: View policy compliance
- **Cost Monitoring**: Track spending

## What's Next?

### Learn the Platform
1. Read [Platform Vision](../Overview/Platform-Vision)
2. Understand [System Architecture](../Architecture/System-Overview)
3. Explore [Repository Ecosystem](../Overview/Repository-Ecosystem)

### Make Your First Changes
1. Review [Contribution Guide](../Governance/Contribution-Guide)
2. Follow [Common Workflows](Common-Workflows)
3. Try [First Deployment](First-Deployment)

### Operational Tasks
1. Check [Operations Overview](../Operations/Overview)
2. Review [Runbooks](../Operations/Runbooks)
3. Access [Monitoring Dashboards](../Operations/Monitoring-Dashboards)

## Common First Tasks

### Task: Sync Documentation
```powershell
# Preview documentation sync
.\.automation\scripts\sync-documentation.ps1 -dryrun

# Execute sync
.\.automation\scripts\sync-documentation.ps1 -force
```

### Task: Deploy to Dev
```powershell
# Deploy all services to dev
.\.automation\scripts\deploy-orchestration.ps1 -environment dev
```

### Task: Check Platform Health
Visit the [Platform Health Dashboard](../Operations/Monitoring-Dashboards/Platform-Health)

## See Also

- [Prerequisites](Prerequisites) - Required setup
- [First Deployment](First-Deployment) - Deploy your first service
- [Workspace Setup](Workspace-Setup) - Detailed configuration
- [Common Workflows](Common-Workflows) - Daily development tasks

---

**Last Updated**: December 16, 2025  
**Owner**: DevOps Team
