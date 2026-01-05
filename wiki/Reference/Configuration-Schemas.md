# Configuration Schemas

**Navigation**: [Home](../Home) > [Reference](../Reference) > Configuration Schemas

JSON schemas for configuration files, validation rules, and deployment settings.

---

## Overview

Configuration schemas define the structure and validation rules for all configuration files used in the AI Control Plane platform. These schemas ensure consistency and enable automated validation.

---

## Core Schemas

### repos.json Schema

The central repository manifest defines all managed repositories.

**Location**: `.automation/repos.json`

**Schema**:
```json
{
  "$schema": "https://json-schema.org/draft-07/schema",
  "type": "object",
  "properties": {
    "version": {
      "type": "string",
      "description": "Schema version"
    },
    "repositories": {
      "type": "array",
      "description": "List of managed repositories",
      "items": {
        "type": "object",
        "properties": {
          "id": {
            "type": "string",
            "description": "Unique repository identifier"
          },
          "name": {
            "type": "string",
            "description": "Repository name"
          },
          "type": {
            "type": "string",
            "enum": ["core", "service", "operations", "workspace"],
            "description": "Repository type/tier"
          },
          "owner": {
            "type": "string",
            "description": "Owning team"
          },
          "purpose": {
            "type": "string",
            "description": "Repository purpose"
          },
          "dependencies": {
            "type": "array",
            "items": { "type": "string" },
            "description": "Repository dependencies (by ID)"
          },
          "automationEnabled": {
            "type": "boolean",
            "description": "Whether automation is enabled"
          }
        },
        "required": ["id", "name", "type", "owner"]
      }
    }
  },
  "required": ["version", "repositories"]
}
```

**Example**:
```json
{
  "version": "1.0",
  "repositories": [
    {
      "id": "ai-control-plane",
      "name": "ai-control-plane",
      "type": "core",
      "owner": "Platform Team",
      "purpose": "Core governance engine",
      "dependencies": [],
      "automationEnabled": true
    },
    {
      "id": "ai-control-plane-ui",
      "name": "ai-control-plane-ui",
      "type": "service",
      "owner": "Frontend Team",
      "purpose": "User interface",
      "dependencies": ["ai-control-plane"],
      "automationEnabled": true
    }
  ]
}
```

---

## Validation Rules Schema

Defines repository validation rules.

**Location**: `.automation/configs/validation-rules.json`

**Schema**:
```json
{
  "$schema": "https://json-schema.org/draft-07/schema",
  "type": "object",
  "properties": {
    "rules": {
      "type": "array",
      "items": {
        "type": "object",
        "properties": {
          "id": { "type": "string" },
          "name": { "type": "string" },
          "severity": { 
            "type": "string",
            "enum": ["error", "warning", "info"]
          },
          "description": { "type": "string" },
          "check": { "type": "string" }
        },
        "required": ["id", "name", "severity"]
      }
    }
  }
}
```

**Example**:
```json
{
  "rules": [
    {
      "id": "readme-exists",
      "name": "README file exists",
      "severity": "error",
      "description": "Repository must have a README.md file",
      "check": "Test-Path README.md"
    },
    {
      "id": "has-license",
      "name": "License file exists",
      "severity": "warning",
      "description": "Repository should have a LICENSE file",
      "check": "Test-Path LICENSE"
    }
  ]
}
```

---

## Sync Rules Schema

Defines documentation synchronization rules.

**Location**: `.automation/configs/sync-rules.json`

**Schema**:
```json
{
  "$schema": "https://json-schema.org/draft-07/schema",
  "type": "object",
  "properties": {
    "syncRules": {
      "type": "array",
      "items": {
        "type": "object",
        "properties": {
          "source": { "type": "string" },
          "targets": {
            "type": "array",
            "items": { "type": "string" }
          },
          "files": {
            "type": "array",
            "items": { "type": "string" }
          },
          "mode": {
            "type": "string",
            "enum": ["overwrite", "merge", "skip-if-exists"]
          }
        },
        "required": ["source", "targets", "files"]
      }
    }
  }
}
```

**Example**:
```json
{
  "syncRules": [
    {
      "source": "docs/templates/",
      "targets": ["ai-control-plane", "ai-control-plane-ui"],
      "files": ["CONTRIBUTING.md", "SECURITY.md"],
      "mode": "overwrite"
    }
  ]
}
```

---

## Deployment Configuration Schema

Defines deployment settings per environment.

**Location**: `.automation/configs/deployment-config.json`

**Schema**:
```json
{
  "$schema": "https://json-schema.org/draft-07/schema",
  "type": "object",
  "properties": {
    "environments": {
      "type": "object",
      "patternProperties": {
        "^(dev|test|stage|prod)$": {
          "type": "object",
          "properties": {
            "subscriptionId": { "type": "string" },
            "resourceGroup": { "type": "string" },
            "region": { "type": "string" },
            "approvalRequired": { "type": "boolean" }
          }
        }
      }
    }
  }
}
```

**Example**:
```json
{
  "environments": {
    "dev": {
      "subscriptionId": "dev-sub-id",
      "resourceGroup": "rg-aicp-dev",
      "region": "eastus",
      "approvalRequired": false
    },
    "prod": {
      "subscriptionId": "prod-sub-id",
      "resourceGroup": "rg-aicp-prod",
      "region": "westeurope",
      "approvalRequired": true
    }
  }
}
```

---

## Schema Validation

### Validate Configuration Files

```powershell
# Validate repos.json
Test-Json -Path .automation\repos.json `
  -SchemaFile .automation\schemas\repos-schema.json

# Validate all configuration files
Get-ChildItem .automation\configs\*.json | ForEach-Object {
  Write-Host "Validating $_..."
  Test-Json -Path $_.FullName
}
```

---

## Custom Schemas

### Creating Custom Schemas

1. **Define schema** in `.automation/schemas/`
2. **Add validation** to CI/CD pipeline
3. **Document** in this page
4. **Test** with sample data

---

## See Also

- [CLI Tools](CLI-Tools) - Command-line tools
- [API Reference](API-Reference) - REST API schemas
- [GitHub Actions](GitHub-Actions) - Workflow configuration
- [Validation CLI](CLI-Tools/Validation-CLI) - Validation tool

---

**Last Updated**: January 5, 2026  
**Section Owner**: Platform Team  
**Review Cycle**: Quarterly
