# Deployment Orchestration

**Navigation**: [Home](../../Home) > [Operations](../../Operations) > [Runbooks](../Runbooks) > Deployment Orchestration

Multi-repository deployment procedures, dependency ordering, and rollback strategies.

---

## Purpose

This runbook provides step-by-step procedures for deploying services across the AI Control Plane platform, including multi-repository coordination, dependency management, and rollback procedures.

---

## Prerequisites

- Access to GitHub Actions workflows
- Azure credentials for target environment
- Deployment approval (for stage/prod)
- Understanding of service dependencies

---

## Deployment Types

### Standard Deployment
Regular planned deployments to any environment.

### Hot Fix Deployment
Emergency deployments to fix critical issues.

### Rollback Deployment
Revert to previous known-good version.

---

## Procedure

### Phase 1: Pre-Deployment

1. **Verify prerequisites**
   ```bash
   # Check Azure authentication
   az account show
   
   # Verify GitHub access
   gh auth status
   ```

2. **Review deployment plan**
   - Check service dependencies in `repos.json`
   - Verify target environment
   - Confirm deployment window

3. **Create deployment tracking issue**
   ```bash
   gh issue create --title "Deploy v1.2.0 to Production" \
     --label "deployment" \
     --body "Deployment checklist..."
   ```

### Phase 2: Deployment Execution

4. **Deploy in dependency order**
   ```powershell
   # Deploy Tier 1: Core Platform
   .\.automation\scripts\deploy-orchestration.ps1 -repo ai-control-plane -environment prod
   
   # Wait for health checks
   Start-Sleep -Seconds 60
   
   # Deploy Tier 2: Services
   .\.automation\scripts\deploy-orchestration.ps1 -repo ai-control-plane-ui -environment prod
   ```

5. **Monitor deployment progress**
   - Watch GitHub Actions workflows
   - Monitor Azure deployment status
   - Check application logs
   - Verify health endpoints

### Phase 3: Post-Deployment

6. **Verify deployment**
   ```powershell
   # Run smoke tests
   .\.automation\scripts\smoke-tests.ps1 -environment prod
   
   # Verify service endpoints
   curl https://api.aicontrolplane.cloud/health
   ```

7. **Update documentation**
   - Mark deployment issue as complete
   - Update changelog
   - Communicate to stakeholders

---

## Expected Outcome

- All services deployed successfully
- Health checks passing
- No errors in logs
- Smoke tests passing
- Monitoring shows healthy metrics

---

## Troubleshooting

### Deployment Fails

**Symptoms**: Deployment workflow fails  
**Solution**:
1. Check workflow logs for error
2. Verify Azure credentials
3. Check resource quotas
4. Retry deployment

### Health Check Fails

**Symptoms**: Service reports unhealthy after deployment  
**Solution**:
1. Check application logs
2. Verify configuration
3. Check dependencies
4. Consider rollback

### Performance Degradation

**Symptoms**: Slow response times after deployment  
**Solution**:
1. Check resource utilization
2. Review recent changes
3. Check database performance
4. Consider rollback

---

## Rollback Procedure

### When to Rollback

- Deployment causes service outage
- Critical bugs discovered
- Performance unacceptable
- Security vulnerability introduced

### Rollback Steps

```powershell
# Identify previous version
$previousVersion = "v1.1.0"

# Execute rollback
.\.automation\scripts\deploy-orchestration.ps1 `
  -repo ai-control-plane-ui `
  -environment prod `
  -version $previousVersion `
  -rollback

# Verify rollback success
.\.automation\scripts\smoke-tests.ps1 -environment prod
```

---

## See Also

- [Failure Detection](Failure-Detection) - Detect failures
- [Incident Response](Incident-Response) - Handle incidents
- [Monitoring Dashboards](../Monitoring-Dashboards) - Track deployment

---

**Last Updated**: January 5, 2026  
**Section Owner**: SRE Team  
**Review Cycle**: Quarterly
