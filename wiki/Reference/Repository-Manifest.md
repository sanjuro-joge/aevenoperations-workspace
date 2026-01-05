# Repository Manifest Reference

**Navigation**: [Home](../../Home) > [Reference](../../Reference) > Repository Manifest

> **Source**: Mirrored from [.automation/repos.json](https://github.com/aevenoperation/ai-control-plane-workspace/blob/main/.automation/repos.json)  
> **Last Synced**: 2026-01-05

## Overview

The **Repository Manifest** (`repos.json`) is the single source of truth for all repository information in the AI Control Plane Workspace. It defines:

- Repository inventory and metadata
- Cross-repository dependencies
- Automation configuration
- Failure detection settings
- Team assignments

**Location**: `.automation/repos.json`

---

## Schema Overview

The manifest is a JSON document with the following top-level structure:

```json
{
  "workspace": { /* Workspace metadata */ },
  "repositories": [ /* Array of repository objects */ ],
  "automation_rules": { /* Global automation settings */ }
}
```

---

## Workspace Object

Defines metadata about the workspace itself.

### Fields

| Field | Type | Description |
|-------|------|-------------|
| `name` | string | Workspace display name |
| `description` | string | Purpose and responsibilities |
| `purpose` | string | Short description of workspace role |
| `owner` | string | GitHub organization name |
| `type` | string | Always "workspace" for the root workspace |

### Example

```json
{
  "workspace": {
    "name": "AI Control Plane Workspace",
    "description": "Central orchestration hub for managing all AI Control Plane repositories",
    "purpose": "Centralized documentation, automation, and workflow orchestration",
    "owner": "aevenoperation",
    "type": "workspace"
  }
}
```

---

## Repository Object

Each repository is defined as an object in the `repositories` array.

### Core Fields

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `id` | string | ✅ | Unique repository identifier (matches GitHub repo name) |
| `name` | string | ✅ | Display name |
| `description` | string | ✅ | Purpose and responsibilities |
| `type` | string | ✅ | Repository type: "core", "service", "operations", or "foundation" |
| `owner` | string | ✅ | GitHub organization/user name |
| `path` | string | ✅ | Repository path (relative to workspace) |
| `purposes` | array | ✅ | List of repository responsibilities |
| `dependencies` | array | ✅ | Array of repository IDs this repo depends on |
| `automation` | object | ✅ | Automation configuration (see below) |

### Optional Fields

| Field | Type | Description |
|-------|------|-------------|
| `notes` | string | Additional context or comments |
| `evolved_from` | string | Parent repository (if applicable) |
| `informs` | array | Repositories that learn from this repo's patterns |

---

## Automation Object

Defines automation behavior for each repository.

### Structure

```json
{
  "automation": {
    "enabled": true,
    "workflows": ["build", "test", "deploy"],
    "failure_detection": { /* See Failure Detection Object */ }
  }
}
```

### Fields

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `enabled` | boolean | ✅ | Enable/disable all automation for this repo |
| `workflows` | array | ✅ | List of enabled workflow types |
| `failure_detection` | object | ✅ | Failure detection configuration |

---

## Failure Detection Object

Comprehensive failure detection and notification configuration.

### Structure

```json
{
  "failure_detection": {
    "enabled": true,
    "exclude_workflows": ["scheduled-*", "dependabot/*"],
    "severity_routing": {
      "critical": "#critical-alerts",
      "high": "#devops-alerts",
      "medium": "#devops-log"
    },
    "component_assignments": {
      "terraform": ["@infrastructure-team"],
      "dotnet": ["@backend-team"],
      "docker": ["@devops-team"]
    },
    "deduplication": {
      "enabled": true,
      "lookback_days": 7,
      "match_by": ["workflow_name", "error_pattern"]
    },
    "notifications": {
      "slack": {
        "enabled": true,
        "batch_medium_severity": true,
        "batch_interval_minutes": 60
      }
    }
  }
}
```

### Fields

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `enabled` | boolean | ✅ | Enable failure detection for this repo |
| `exclude_workflows` | array | ❌ | Workflow name patterns to exclude |
| `severity_routing` | object | ✅ | Map severity levels to Slack channels |
| `component_assignments` | object | ✅ | Map components to team mentions |
| `deduplication` | object | ✅ | Duplicate issue prevention settings |
| `notifications` | object | ✅ | Notification preferences |

### Severity Routing

Maps failure severity levels to Slack channels:

- `critical` - Immediate attention required
- `high` - Urgent investigation needed
- `medium` - Standard priority

### Component Assignments

Maps detected components to GitHub team mentions:

- `terraform` - Infrastructure as Code
- `dotnet` - .NET applications
- `docker` - Container builds
- `azure_cli` - Azure CLI operations
- `powershell` - PowerShell scripts
- `python` - Python applications

### Deduplication Settings

| Field | Type | Description |
|-------|------|-------------|
| `enabled` | boolean | Enable duplicate issue detection |
| `lookback_days` | number | Days to search for existing issues |
| `match_by` | array | Fields to match when detecting duplicates |

---

## Repository Types

The `type` field categorizes repositories:

### `core`
Primary platform components that provide core functionality.

**Examples**: `ai-control-plane`, `AISolution`

### `service`
Microservices and supporting applications.

**Examples**: `ai-control-plane-ui`, `control-plane-docs-service`

### `operations`
Operational tools and infrastructure automation.

**Examples**: `vmpatching`

### `foundation`
Foundational/parent repositories that inform others.

**Examples**: `AISolution` (parent of `ai-control-plane`)

---

## Automation Rules Object

Global automation settings applied across all repositories.

### Structure

```json
{
  "automation_rules": {
    "sync_frequency": "daily",
    "validation_on_push": true,
    "cross_repo_checks": true,
    "dependency_validation": true,
    "documentation_sync": true
  }
}
```

### Fields

| Field | Type | Description |
|-------|------|-------------|
| `sync_frequency` | string | How often to sync: "daily", "hourly", "weekly" |
| `validation_on_push` | boolean | Validate on every push |
| `cross_repo_checks` | boolean | Run cross-repository checks |
| `dependency_validation` | boolean | Validate dependency graph |
| `documentation_sync` | boolean | Sync documentation automatically |

---

## Usage Examples

### Finding Dependencies

```powershell
# Load manifest
$manifest = Get-Content .automation/repos.json | ConvertFrom-Json

# Find all dependencies for ai-control-plane-ui
$manifest.repositories | 
  Where-Object { $_.id -eq "ai-control-plane-ui" } |
  Select-Object -ExpandProperty dependencies
```

### Listing All Repositories

```powershell
# Get all repository IDs and names
$manifest.repositories | 
  Select-Object id, name, type | 
  Format-Table
```

### Finding Repositories with Automation Enabled

```powershell
# Filter by automation status
$manifest.repositories | 
  Where-Object { $_.automation.enabled -eq $true } |
  Select-Object id, name
```

### Checking Failure Detection Configuration

```powershell
# Get failure detection settings for specific repo
$manifest.repositories | 
  Where-Object { $_.id -eq "ai-control-plane" } |
  Select-Object -ExpandProperty automation |
  Select-Object -ExpandProperty failure_detection
```

---

## Validation

### JSON Schema Validation

```bash
# Validate JSON syntax
jq . .automation/repos.json > /dev/null && echo "Valid JSON"

# Pretty-print for review
jq . .automation/repos.json | less
```

### Required Fields Check

All repositories must have:
- `id`, `name`, `description`, `type`, `owner`, `path`
- `purposes` (non-empty array)
- `dependencies` (array, may be empty)
- `automation` object with `enabled` and `workflows`
- `automation.failure_detection` object

### Dependency Validation

Dependencies must reference existing repository IDs:

```powershell
# Check for invalid dependencies
$manifest = Get-Content .automation/repos.json | ConvertFrom-Json
$allIds = $manifest.repositories.id

foreach ($repo in $manifest.repositories) {
  foreach ($dep in $repo.dependencies) {
    if ($dep -notin $allIds) {
      Write-Warning "Invalid dependency: $($repo.id) depends on non-existent $dep"
    }
  }
}
```

---

## Adding a New Repository

To add a new repository to the manifest:

1. **Add repository object** to the `repositories` array:

```json
{
  "id": "new-service",
  "name": "New Service",
  "description": "Description of the service",
  "type": "service",
  "owner": "aevenoperation",
  "path": "new-service",
  "purposes": [
    "Primary purpose",
    "Secondary purpose"
  ],
  "dependencies": ["ai-control-plane"],
  "automation": {
    "enabled": true,
    "workflows": ["build", "test", "deploy"],
    "failure_detection": {
      "enabled": true,
      "exclude_workflows": ["scheduled-*"],
      "severity_routing": {
        "critical": "#critical-alerts",
        "high": "#services-alerts",
        "medium": "#services-log"
      },
      "component_assignments": {
        "docker": ["@devops-team"]
      },
      "deduplication": {
        "enabled": true,
        "lookback_days": 7,
        "match_by": ["workflow_name", "error_pattern"]
      },
      "notifications": {
        "slack": {
          "enabled": true,
          "batch_medium_severity": true,
          "batch_interval_minutes": 60
        }
      }
    }
  }
}
```

2. **Validate JSON** syntax:
   ```bash
   jq . .automation/repos.json > /dev/null
   ```

3. **Update automation scripts** to include the new repository

4. **Commit and push** changes:
   ```bash
   git add .automation/repos.json
   git commit -m "feat: add new-service repository to manifest"
   git push
   ```

---

## See Also

- [Workspace Setup](../../Getting-Started/Workspace-Setup) - Complete workspace guide
- [Automation Framework](../../Operations/Automation-Framework) - Automation documentation
- [Failure Detection Runbook](../../Operations/Runbooks/Failure-Detection) - Failure detection setup
- **Source File**: [.automation/repos.json](https://github.com/aevenoperation/ai-control-plane-workspace/blob/main/.automation/repos.json)

---

## References

- **Source**: [.automation/repos.json](https://github.com/aevenoperation/ai-control-plane-workspace/blob/main/.automation/repos.json)
- **Validation**: Use `jq` for JSON syntax validation
- **Schema**: Custom JSON schema (no formal JSON Schema yet)

---

**Last Updated**: 2026-01-05  
**Owner**: Platform Team  
**Maintained By**: Workspace Administrators

> **Note**: This is a mirror of the source documentation. For the latest values, always refer to the canonical [repos.json](https://github.com/aevenoperation/ai-control-plane-workspace/blob/main/.automation/repos.json) file.
