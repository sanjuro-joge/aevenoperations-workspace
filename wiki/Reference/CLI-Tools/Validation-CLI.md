# Validation CLI

**Navigation**: [Home](../../Home) > [Reference](../../Reference) > [CLI Tools](../../Reference#cli-tools) > Validation CLI

## Overview

The Validation CLI provides commands to validate repository configuration, dependencies, and compliance with governance rules.

## Installation

Validation CLI is included in the workspace repository:

```bash
cd ai-control-plane-workspace
# Scripts are in .automation/scripts/
```

## Commands

### Validate All Repositories

```powershell
.\.automation\scripts\validate-repos.ps1 -all
```

**Output**:
```
✅ Validating ai-control-plane-workspace... PASSED
✅ Validating ai-control-plane... PASSED
✅ Validating AISolution... PASSED
✅ Validating ai-control-plane-ui... PASSED
✅ Validating control-plane-docs-service... PASSED
✅ Validating vmpatching... PASSED

All repositories validated successfully!
```

### Validate Specific Repository

```powershell
.\.automation\scripts\validate-repos.ps1 -repo ai-control-plane
```

### Validate with Verbose Output

```powershell
.\.automation\scripts\validate-repos.ps1 -all -verbose
```

### Validate Specific Rule

```powershell
.\.automation\scripts\validate-repos.ps1 -repo ai-control-plane -rule dependencies
```

## Validation Rules

### Dependency Validation
Ensures all declared dependencies exist and are properly configured.

### Schema Validation
Validates repos.json against JSON schema.

### Configuration Validation
Verifies repository configuration is complete and correct.

### Policy Compliance
Checks compliance with governance policies.

## Exit Codes

| Code | Meaning |
|------|---------|
| **0** | All validations passed |
| **1** | Validation failed |
| **2** | Invalid arguments |
| **3** | Repository not found |

## Output Interpretation

### Success Output
```
✅ Validating ai-control-plane... PASSED
  ✓ Dependencies validated
  ✓ Schema validated
  ✓ Configuration validated
  ✓ Policies compliant
```

### Failure Output
```
❌ Validating ai-control-plane... FAILED
  ✓ Dependencies validated
  ✗ Schema validation failed
    - Invalid property 'typ' (should be 'type')
  ✓ Configuration validated
  ✓ Policies compliant
```

## Common Issues

### Issue: Validation Script Not Found
**Solution**: Ensure you're in the workspace repository root

### Issue: Permission Denied
**Solution**: Set PowerShell execution policy:
```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```

### Issue: Dependency Not Found
**Solution**: Check spelling and ensure dependency is defined in repos.json

## See Also

- [Sync CLI](Sync-CLI) - Documentation synchronization
- [Deployment CLI](Deployment-CLI) - Deployment commands (coming soon)
- [Common Issues](../../Operations/Troubleshooting/Common-Issues) - Troubleshooting
- [Configuration Schemas](../Configuration-Schemas) - Schema reference (coming soon)

---

**Last Updated**: December 16, 2025  
**Owner**: DevOps Team
