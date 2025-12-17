# Common Issues

**Navigation**: [Home](../../Home) > [Operations](../../Operations) > [Troubleshooting](../../Operations#troubleshooting) > Common Issues

## Overview

This page documents frequently encountered issues and their solutions. Check here first before creating a support ticket.

## Repository Validation Issues

### Issue: Validation Fails with Dependency Error
**Symptoms**:
```
❌ Validation failed: Missing dependency 'ai-control-plane'
```

**Solution**:
1. Verify dependency exists in repos.json
2. Check dependency spelling and casing
3. Ensure dependency is defined before dependent repo

### Issue: Schema Validation Error
**Symptoms**:
```
❌ Schema validation failed: Invalid property 'typ' (should be 'type')
```

**Solution**:
1. Review repos.json syntax
2. Validate against schema
3. Check for typos in property names

## Deployment Issues

### Issue: Deployment Stuck in "In Progress"
**Symptoms**: Deployment shows "in_progress" for > 10 minutes

**Solution**:
```powershell
# Check deployment logs (script location TBD)
# .\.automation\scripts\get-deployment-logs.ps1 -deploymentId "deploy-123456"

# If truly stuck, cancel via API or Azure Portal
# Manual cancellation: Check Azure Portal > Container Apps > Revisions
```

### Issue: Container Image Pull Error
**Symptoms**:
```
Error: Failed to pull image 'acraisolutionprod001.azurecr.io/service:latest'
```

**Solution**:
1. Verify ACR credentials are valid
2. Check image exists in registry
3. Validate network connectivity to ACR

## Authentication Issues

### Issue: Azure CLI Not Authenticated
**Symptoms**:
```
ERROR: Please run 'az login' to setup account.
```

**Solution**:
```bash
# Login to Azure
az login

# Set subscription
az account set --subscription "your-subscription-id"

# Verify
az account show
```

### Issue: Service Principal Expired
**Symptoms**: 401 errors from Azure APIs

**Solution**:
1. Check service principal expiration
2. Rotate credentials if needed
3. Update GitHub secrets

## Network Connectivity Issues

### Issue: Cannot Reach API Endpoint
**Symptoms**: Connection timeout errors

**Solution**:
1. Check network connectivity
2. Verify firewall rules
3. Validate DNS resolution
4. Check service status

### Issue: Private Endpoint Connection Failed
**Symptoms**: Cannot connect to Azure services

**Solution**:
1. Verify private endpoint configuration
2. Check virtual network peering
3. Validate DNS resolution to private IP

## Performance Issues

### Issue: Slow Deployment Times
**Symptoms**: Deployments taking > 10 minutes

**Troubleshooting**:
1. Check [Performance Issues Guide](Performance-Issues) (coming soon)
2. Review resource utilization
3. Check for network bottlenecks
4. Optimize container image size

### Issue: High Memory Usage
**Symptoms**: Service restarts due to OOM

**Solution**:
1. Review memory limits
2. Check for memory leaks
3. Optimize code if needed
4. Scale resources

## Configuration Issues

### Issue: Environment Variable Not Set
**Symptoms**: Service fails to start with config error

**Solution**:
```powershell
# Check environment variables
az containerapp show --name <app-name> --resource-group <rg> --query "properties.configuration.secrets"
```

### Issue: Invalid Configuration Schema
**Symptoms**: Validation fails on configuration files

**Solution**:
1. Validate JSON/YAML syntax
2. Check against schema
3. Review examples in docs

## Getting Additional Help

If your issue is not listed:
1. Search wiki for related topics
2. Check [Diagnostics Tools](Diagnostics-Tools) (coming soon)
3. Review [Operations Runbooks](../Runbooks)
4. Create support ticket with details

## See Also

- [Performance Issues](Performance-Issues) - Performance troubleshooting (coming soon)
- [Diagnostics Tools](Diagnostics-Tools) - Available tools (coming soon)
- [Failure Detection](../Runbooks/Failure-Detection) - Detection procedures
- [Operations Overview](../Overview) - Operational procedures (coming soon)

---

**Last Updated**: December 16, 2025  
**Owner**: SRE Team
