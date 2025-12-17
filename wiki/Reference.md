# Reference

**Navigation**: [Home](Home) > Reference

Welcome to the Reference section. This section provides technical reference documentation for APIs, CLIs, configuration schemas, and automation tools.

---

## In This Section

### Technical Reference

#### [Overview](Reference/Overview)
Reference documentation structure, API versioning, and how to use reference docs.

**Topics covered:**
- Reference documentation organization
- How to use reference materials
- API versioning strategy
- Documentation conventions

#### [API Reference](Reference/API-Reference)
Complete REST API documentation with endpoints, authentication, and examples.

**Topics covered:**
- REST API endpoints and methods
- Authentication and authorization
- Request and response formats
- Error codes and handling
- Rate limiting and throttling
- API versioning

#### [CLI Tools](Reference/CLI-Tools)
Command-line tools for automation, validation, and deployment.

**Topics covered:**
- CLI tools overview
- Installation and setup
- Command reference
- Usage examples and patterns

##### [Validation CLI](Reference/CLI-Tools/Validation-CLI)
Repository validation commands and rules.

**Topics covered:**
- Validation commands
- Validation rules and configuration
- Output interpretation
- Troubleshooting validation failures

##### [Sync CLI](Reference/CLI-Tools/Sync-CLI)
Documentation synchronization commands and conflict resolution.

**Topics covered:**
- Sync commands and options
- Sync configuration
- Conflict resolution strategies
- Dry-run and preview modes

##### [Deployment CLI](Reference/CLI-Tools/Deployment-CLI)
Deployment orchestration commands and rollback procedures.

**Topics covered:**
- Deployment commands
- Environment targeting
- Rollback commands
- Deployment status monitoring

#### [Configuration Schemas](Reference/Configuration-Schemas)
JSON schemas for configuration files and validation rules.

**Topics covered:**
- repos.json schema and structure
- Validation rules schema
- Sync rules schema
- Deployment configuration
- Schema validation

#### [GitHub Actions](Reference/GitHub-Actions)
GitHub Actions workflows, inputs, outputs, and custom actions.

**Topics covered:**
- Available workflows
- Workflow inputs and outputs
- Triggers and scheduling
- Custom actions reference
- Workflow examples

#### [PowerShell Modules](Reference/PowerShell-Modules)
PowerShell automation modules and function reference.

**Topics covered:**
- Available PowerShell modules
- Function reference
- Usage examples
- Module installation
- Best practices

---

## Quick Reference

### API Endpoints

#### Core Endpoints

| Endpoint | Method | Purpose |
|----------|--------|---------|
| `/api/v1/repositories` | GET | List managed repositories |
| `/api/v1/repositories/{id}` | GET | Get repository details |
| `/api/v1/policies` | GET | List governance policies |
| `/api/v1/policies/{id}` | GET | Get policy details |
| `/api/v1/deployments` | POST | Trigger deployment |
| `/api/v1/deployments/{id}` | GET | Get deployment status |
| `/api/v1/health` | GET | Health check |
| `/api/v1/metrics` | GET | Platform metrics |

**Learn more**: [API Reference](Reference/API-Reference)

### CLI Commands

#### Validation Commands
```powershell
# Validate all repositories
.\.automation\scripts\validate-repos.ps1 -all

# Validate specific repository
.\.automation\scripts\validate-repos.ps1 -repo ai-control-plane

# Validate with verbose output
.\.automation\scripts\validate-repos.ps1 -all -verbose
```

#### Sync Commands
```powershell
# Preview sync (dry run)
.\.automation\scripts\sync-documentation.ps1 -dryrun

# Execute sync
.\.automation\scripts\sync-documentation.ps1 -force

# Sync specific repository
.\.automation\scripts\sync-documentation.ps1 -repo ai-control-plane
```

#### Deployment Commands
```powershell
# Deploy to dev environment
.\.automation\scripts\deploy-orchestration.ps1 -environment dev

# Deploy specific service
.\.automation\scripts\deploy-orchestration.ps1 -repo ai-control-plane-ui -environment dev

# Deploy with rollback option
.\.automation\scripts\deploy-orchestration.ps1 -environment stage -allowRollback
```

**Learn more**: [CLI Tools](Reference/CLI-Tools)

---

## API Documentation

### Authentication

All API requests require authentication using Azure AD bearer tokens.

```http
GET /api/v1/repositories
Authorization: Bearer {token}
```

#### Obtaining a Token
```bash
# Using Azure CLI
az account get-access-token --resource https://api.aicontrolplane.cloud
```

### Request Format

```http
POST /api/v1/deployments
Content-Type: application/json
Authorization: Bearer {token}

{
  "repositoryId": "ai-control-plane",
  "environment": "dev",
  "version": "1.0.0"
}
```

### Response Format

```json
{
  "id": "deploy-123456",
  "status": "in_progress",
  "repositoryId": "ai-control-plane",
  "environment": "dev",
  "version": "1.0.0",
  "startTime": "2025-12-16T12:00:00Z",
  "links": {
    "self": "/api/v1/deployments/deploy-123456",
    "status": "/api/v1/deployments/deploy-123456/status"
  }
}
```

### Error Handling

```json
{
  "error": {
    "code": "VALIDATION_FAILED",
    "message": "Repository validation failed",
    "details": [
      {
        "field": "dependencies",
        "issue": "Missing required dependency: ai-control-plane"
      }
    ]
  }
}
```

**Learn more**: [API Reference](Reference/API-Reference)

---

## Configuration Schemas

### repos.json Schema

The central repository manifest defines all managed repositories.

```json
{
  "$schema": "https://json-schema.org/draft-07/schema",
  "type": "object",
  "properties": {
    "version": { "type": "string" },
    "repositories": {
      "type": "array",
      "items": {
        "type": "object",
        "properties": {
          "id": { "type": "string" },
          "name": { "type": "string" },
          "type": { "enum": ["core", "service", "operations", "workspace"] },
          "owner": { "type": "string" },
          "purpose": { "type": "string" },
          "dependencies": { "type": "array", "items": { "type": "string" } },
          "automationEnabled": { "type": "boolean" }
        },
        "required": ["id", "name", "type", "owner"]
      }
    }
  },
  "required": ["version", "repositories"]
}
```

**Learn more**: [Configuration Schemas](Reference/Configuration-Schemas)

---

## GitHub Actions Reference

### Available Workflows

#### Repository Validation Workflow
**Trigger**: Push, Pull Request, Manual  
**Purpose**: Validate repository configuration and dependencies

```yaml
name: Repository Validation
on:
  push:
    branches: [main, dev]
  pull_request:
  workflow_dispatch:

jobs:
  validate:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Run validation
        run: pwsh .automation/scripts/validate-repos.ps1 -all
```

#### Deployment Orchestration Workflow
**Trigger**: Manual, Scheduled  
**Purpose**: Multi-repository deployment orchestration

```yaml
name: Deploy Orchestration
on:
  workflow_dispatch:
    inputs:
      environment:
        description: 'Target environment'
        required: true
        type: choice
        options:
          - dev
          - test
          - stage
          - prod

jobs:
  deploy:
    runs-on: ubuntu-latest
    environment: ${{ inputs.environment }}
    steps:
      - uses: actions/checkout@v4
      - name: Deploy
        run: pwsh .automation/scripts/deploy-orchestration.ps1 -environment ${{ inputs.environment }}
```

**Learn more**: [GitHub Actions](Reference/GitHub-Actions)

---

## PowerShell Modules

### Core Automation Functions

#### Repository Management
```powershell
# Get repository information
Get-ManagedRepository -Id "ai-control-plane"

# List all repositories
Get-ManagedRepository -All

# Validate repository
Test-RepositoryValidation -Id "ai-control-plane"
```

#### Deployment Functions
```powershell
# Start deployment
Start-Deployment -Repository "ai-control-plane-ui" -Environment "dev"

# Get deployment status
Get-DeploymentStatus -Id "deploy-123456"

# Rollback deployment
Start-Rollback -DeploymentId "deploy-123456"
```

#### Synchronization Functions
```powershell
# Sync documentation
Sync-Documentation -Repository "ai-control-plane" -Force

# Preview sync
Sync-Documentation -Repository "ai-control-plane" -WhatIf
```

**Learn more**: [PowerShell Modules](Reference/PowerShell-Modules)

---

## Code Examples

### Example 1: Deploy Using API

```bash
#!/bin/bash
# Get access token
TOKEN=$(az account get-access-token --resource https://api.aicontrolplane.cloud --query accessToken -o tsv)

# Trigger deployment
curl -X POST https://api.aicontrolplane.cloud/api/v1/deployments \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "repositoryId": "ai-control-plane-ui",
    "environment": "dev",
    "version": "1.2.0"
  }'
```

### Example 2: Validate Repositories Using CLI

```powershell
# PowerShell validation script
$repos = @("ai-control-plane", "AISolution", "ai-control-plane-ui")

foreach ($repo in $repos) {
    Write-Host "Validating $repo..."
    .\.automation\scripts\validate-repos.ps1 -repo $repo
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ $repo validation passed" -ForegroundColor Green
    } else {
        Write-Host "❌ $repo validation failed" -ForegroundColor Red
    }
}
```

### Example 3: Monitor Deployment Status

```python
import requests
import time

def monitor_deployment(deployment_id, token):
    """Monitor deployment until completion"""
    url = f"https://api.aicontrolplane.cloud/api/v1/deployments/{deployment_id}"
    headers = {"Authorization": f"Bearer {token}"}
    
    while True:
        response = requests.get(url, headers=headers)
        data = response.json()
        status = data["status"]
        
        print(f"Deployment status: {status}")
        
        if status in ["completed", "failed", "rolled_back"]:
            return status
        
        time.sleep(30)  # Check every 30 seconds
```

---

## Environment Variables

### Required Variables

| Variable | Purpose | Example |
|----------|---------|---------|
| `AZURE_SUBSCRIPTION_ID` | Azure subscription | `abc123...` |
| `AZURE_TENANT_ID` | Azure AD tenant | `def456...` |
| `AZURE_CLIENT_ID` | Service principal | `ghi789...` |
| `GITHUB_TOKEN` | GitHub authentication | `ghp_...` |
| `API_BASE_URL` | API endpoint | `https://api.aicontrolplane.cloud` |

### Optional Variables

| Variable | Purpose | Default |
|----------|---------|---------|
| `LOG_LEVEL` | Logging verbosity | `INFO` |
| `TIMEOUT_SECONDS` | Operation timeout | `300` |
| `MAX_RETRIES` | Retry attempts | `3` |

---

## SDK & Libraries

### .NET SDK
```csharp
using AISolution.ControlPlane.Client;

var client = new ControlPlaneClient(
    endpoint: "https://api.aicontrolplane.cloud",
    credential: new DefaultAzureCredential()
);

// List repositories
var repositories = await client.Repositories.ListAsync();

// Trigger deployment
var deployment = await client.Deployments.CreateAsync(
    new DeploymentRequest
    {
        RepositoryId = "ai-control-plane-ui",
        Environment = "dev",
        Version = "1.2.0"
    }
);
```

### Python SDK
```python
from aicontrolplane import ControlPlaneClient
from azure.identity import DefaultAzureCredential

client = ControlPlaneClient(
    endpoint="https://api.aicontrolplane.cloud",
    credential=DefaultAzureCredential()
)

# List repositories
repositories = client.repositories.list()

# Trigger deployment
deployment = client.deployments.create(
    repository_id="ai-control-plane-ui",
    environment="dev",
    version="1.2.0"
)
```

*SDKs are planned for Phase 2*

---

## Rate Limiting

### Rate Limits

| Tier | Requests per Hour | Burst |
|------|-------------------|-------|
| **Free** | 1,000 | 100 |
| **Standard** | 10,000 | 500 |
| **Premium** | 100,000 | 2,000 |

### Rate Limit Headers
```http
X-RateLimit-Limit: 10000
X-RateLimit-Remaining: 9500
X-RateLimit-Reset: 1639656000
```

---

## Versioning Strategy

### API Versioning
- **Current**: v1 (stable)
- **Beta**: v2-beta (preview features)
- **Deprecation**: 12-month notice

### Breaking Changes
- New major version (v2, v3, etc.)
- Parallel support for 6 months
- Migration guides provided

---

## See Also

- [Getting Started](Getting-Started) - Setup and onboarding
- [Architecture](Architecture) - System design
- [Operations](Operations) - Operational procedures
- [Governance](Governance) - Policies and compliance

---

**Last Updated**: December 16, 2025  
**Section Owner**: Platform Team  
**Review Cycle**: Quarterly
