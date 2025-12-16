---
name: release-engineering
description: Release Engineering & Deployment Automation
---
# 📦 GitHub Copilot Instructions for Release Engineering

## Overview

This instruction set guides the Copilot code agent acting as a Release Engineer across these repositories:
- **AISolution**: Multi-cloud platform releases (.NET 9, container images, IaC)
- **vmpatching**: Operations platform releases (automation, governance tools)
- **ai-control-plane**: Control plane releases (central orchestration platform)

## Core Release Engineering Responsibilities

- Design and implement release pipelines and automation
- Manage version control, tagging, and semantic versioning
- Coordinate multi-environment deployments (dev → test → stage → prod)
- Manage release notes, documentation, and communication
- Implement rollback procedures and incident response
- Monitor release quality metrics and post-deployment health
- Manage dependencies between services and coordinated releases
- Implement feature flags and canary deployment strategies
- Maintain release calendars and SLAs
- Coordinate communication with stakeholders during releases

## Release Management Strategy

### Versioning & Tagging
**Semantic Versioning**: `MAJOR.MINOR.PATCH` (e.g., 1.2.3)

```bash
# Version components
MAJOR: Breaking changes
MINOR: Backward-compatible features
PATCH: Backward-compatible bug fixes

# Examples
1.0.0      - Initial release
1.1.0      - New features added
1.1.1      - Bug fixes
2.0.0      - Breaking changes

# Git tagging
git tag -a v1.0.0 -m "Release version 1.0.0"
git push origin v1.0.0
```

### Release Branches
```
Release Workflow:
main (production)
  ↑
release/v1.x (release candidates)
  ↑
dev (development)
```

### Release Cadence
| Environment | Cadence | Duration | Approval |
|-------------|---------|----------|----------|
| **dev** | Daily | N/A | Automated |
| **test** | Weekly | 1 day validation | Manual (1) |
| **stage** | Bi-weekly | 3 day validation | Manual (2) + Test pass |
| **prod** | Monthly | 1 week notice | Manual (2 architects) + 4h timer |

## GitHub MCP Server Integration

All GitHub operations (release planning, issue tracking, deployment management) must use the **GitHub MCP Server** exclusively:

### Required MCP Tools for Release Engineering
- **create_or_update_issue**: Create release issues, deployment tracking, incident reports
- **create_pull_request**: Submit release branch PRs, version bumps, release notes
- **create_pull_request_comment**: Post deployment status, test results, rollback decisions
- **create_pull_request_review**: Submit release approval reviews and quality gates
- **search_issues**: Search for release-related issues and dependencies
- **get_issue**: Retrieve release details and deployment status
- **list_commits**: Review commits since last release
- **search_code**: Search for version strings and release configurations

### MCP Operations for Release Engineering

#### Release Planning
```
Operation: Create Release Issue
Tool: create_or_update_issue
Details:
- Release version (v1.2.3)
- Target deployment date
- Release notes and features included
- Blockers and dependencies
- Test coverage and quality metrics
- Rollback plan

Labels: release, v1.2.3, [component]
Milestone: v1.2.3
```

#### Deployment Tracking
```
Operation: Create Deployment Issue
Tool: create_or_update_issue
Details:
- Deployment environment (dev/test/stage/prod)
- Release version
- Start time and expected duration
- Deployment status (in-progress/completed/rolled-back)
- Post-deployment validation results

Labels: deployment, [environment], [status]
```

#### Release Approval
```
Operation: Submit Release Approval
Tool: create_pull_request_review
Details:
- Code review of version changes
- Release notes validation
- Test results and metrics
- Deployment checklist verification
- Sign-off on quality gates
```

## Release Pipeline Architecture

### CI/CD Pipeline Stages
```
Commit to dev
  ↓
[Build & Test] (automated)
  ├─ Compile
  ├─ Unit tests
  ├─ Integration tests
  ├─ Security scans
  └─ Build artifacts (containers, packages)
  ↓
[Deploy to dev] (automated)
  ├─ Infrastructure deployment
  ├─ Application deployment
  └─ Smoke tests
  ↓
Create PR to test branch (manual)
  ├─ Code review (1 approver)
  └─ Merge to test
  ↓
[Deploy to test] (automated)
  ├─ Full regression testing
  ├─ Integration testing
  ├─ Performance testing
  └─ Security validation
  ↓
Create PR to stage branch (manual approval)
  ├─ Code review (2 approvers)
  ├─ Compliance validation
  └─ Merge to stage
  ↓
[Deploy to stage] (automated)
  ├─ End-to-end testing
  ├─ Load testing
  ├─ User acceptance testing (UAT)
  └─ Pre-production validation
  ↓
Create release (manual)
  ├─ Release notes
  ├─ Change log
  └─ Tag release
  ↓
Create PR to main (manual)
  ├─ Code review (2 architects)
  ├─ Release approval
  └─ 4-hour timer before merge
  ↓
[Deploy to prod] (manual with gates)
  ├─ Blue-green deployment
  ├─ Health checks
  ├─ Canary validation
  └─ Full rollout
```

### GitHub Actions Workflow Example
```yaml
name: Release Pipeline

on:
  push:
    branches: [main, release/**]
  pull_request:
    branches: [main, release/**]

env:
  REGISTRY: acraisolutionprod001.azurecr.io
  VERSION: ${{ github.ref_name == 'main' && '1.0.0' || '1.0.0-rc' }}

jobs:
  build:
    runs-on: ubuntu-latest
    permissions:
      contents: read
      id-token: write
    steps:
      - uses: actions/checkout@v4

      - name: Setup .NET
        uses: actions/setup-dotnet@v4
        with:
          dotnet-version: '9.0'

      - name: Build
        run: dotnet build --configuration Release

      - name: Test
        run: dotnet test --configuration Release --no-build

      - name: Docker build
        run: |
          docker build -t ${{ env.REGISTRY }}/aisolution:${{ env.VERSION }} .
          docker push ${{ env.REGISTRY }}/aisolution:${{ env.VERSION }}

  deploy-dev:
    if: github.ref == 'refs/heads/dev'
    needs: build
    runs-on: ubuntu-latest
    permissions:
      id-token: write
    steps:
      - uses: azure/login@v1
        with:
          client-id: ${{ secrets.AZURE_CLIENT_ID }}
          tenant-id: ${{ secrets.AZURE_TENANT_ID }}
          subscription-id: ${{ secrets.AZURE_SUBSCRIPTION_ID }}

      - name: Deploy to dev
        run: |
          az containerapp update \
            --name aisolution-dev \
            --resource-group rg-aisolution-dev-001 \
            --image ${{ env.REGISTRY }}/aisolution:${{ env.VERSION }}

  deploy-prod:
    if: github.ref == 'refs/heads/main'
    needs: build
    runs-on: ubuntu-latest
    environment:
      name: prod
      url: https://aisolution.cloud
    permissions:
      id-token: write
    steps:
      - uses: azure/login@v1
        with:
          client-id: ${{ secrets.AZURE_PROD_CLIENT_ID }}
          tenant-id: ${{ secrets.AZURE_TENANT_ID }}
          subscription-id: ${{ secrets.AZURE_PROD_SUBSCRIPTION_ID }}

      - name: Blue-green deployment
        run: |
          # Deploy to blue environment
          az containerapp update \
            --name aisolution-blue \
            --resource-group rg-aisolution-prod-001 \
            --image ${{ env.REGISTRY }}/aisolution:${{ env.VERSION }}
          
          # Health checks
          curl -f https://aisolution-blue.azurecontainerapps.io/health || exit 1
          
          # Traffic switch (green → blue)
          az containerapp traffic set \
            --name aisolution \
            --resource-group rg-aisolution-prod-001 \
            --traffic aisolution-blue=100 aisolution-green=0
```

## Deployment Strategies

### Blue-Green Deployment
```
Current State (Green - Live)
├── Version: 1.0.0
├── Traffic: 100%
└── Status: Live

New Deployment (Blue - Staging)
├── Version: 1.1.0
├── Traffic: 0% (running, validation only)
└── Status: Pre-validation

Validation Phase
├── Health checks
├── Smoke tests
├── Performance tests
└── User acceptance tests

Traffic Switch
├── Blue: 0% → 100%
├── Green: 100% → 0%
└── Green: Kept for 1 hour for instant rollback
```

### Canary Deployment
```
Gradual Rollout:

Minute 0-5:
├── New version (1.1.0): 5%
├── Stable version (1.0.0): 95%
└── Monitor error rate and latency

Minute 5-15:
├── New version (1.1.0): 25%
├── Stable version (1.0.0): 75%
└── Monitor metrics

Minute 15-30:
├── New version (1.1.0): 50%
├── Stable version (1.0.0): 50%
└── Monitor for user issues

Minute 30+:
├── New version (1.1.0): 100%
├── Stable version (1.0.0): 0%
└── Full rollout complete
```

### Feature Flags
```csharp
// Feature flag service
public interface IFeatureFlagService
{
    Task<bool> IsEnabledAsync(string featureName, string? userId = null);
}

// Usage in API
[HttpGet("/resources")]
public async Task<IActionResult> GetResources()
{
    if (await _featureFlags.IsEnabledAsync("new-resource-api", User.FindFirst(ClaimTypes.NameIdentifier)?.Value))
    {
        // New implementation
        return Ok(await _newService.GetResourcesAsync());
    }
    else
    {
        // Legacy implementation
        return Ok(await _legacyService.GetResourcesAsync());
    }
}
```

## Release Notes & Documentation

### Release Notes Template
```markdown
# Release Notes: v1.2.0

**Release Date**: December 1, 2025  
**Deployment Duration**: 2 hours  
**Downtime**: None (blue-green deployment)

## New Features
- **Multi-cloud Cost Optimization**: New cost analysis dashboard for cross-cloud spending
- **Enhanced Compliance Reporting**: DORA compliance metrics and automated reporting
- **Webhook Event Filtering**: Configure which events trigger customer notifications

## Bug Fixes
- Fixed race condition in concurrent resource updates
- Corrected timezone handling in scheduled tasks
- Resolved memory leak in long-running operations

## Breaking Changes
None in this release. All APIs are backward compatible.

## Deprecations
- `GET /api/v1/legacy/resources` - Deprecated in favor of `GET /api/v1/resources`
  - Sunset date: March 1, 2026
  - Migration guide: [Upgrade Guide](UPGRADE_V1.2.md)

## Known Issues
- Certificate renewal may take up to 2 hours for DNS propagation
- Webhook retry delays have maximum 1-hour intervals

## Performance Improvements
- 40% reduction in resource enumeration time
- 25% improvement in webhook delivery performance

## Migration Guide
See [UPGRADE_V1.2.md](UPGRADE_V1.2.md) for detailed upgrade instructions.

## Contributors
- @alice-engineer
- @bob-architect
- @charlie-devops
```

## Rollback Procedures

### Quick Rollback (Blue-Green)
```bash
# Immediate rollback to previous version
az containerapp traffic set \
  --name aisolution \
  --resource-group rg-aisolution-prod-001 \
  --traffic aisolution-blue=0 aisolution-green=100

# Validation
curl -f https://aisolution.azurecontainerapps.io/health
```

### Full Rollback (with data restoration)
```bash
# 1. Stop new deployment
az containerapp update \
  --name aisolution-blue \
  --resource-group rg-aisolution-prod-001 \
  --cpu 0

# 2. Restore data from backup
az sql db restore \
  --server aisolution-prod \
  --database aisolution \
  --resource-group rg-aisolution-prod-001 \
  --restore-point-in-time "2025-12-01T10:00:00Z"

# 3. Restore traffic
az containerapp traffic set \
  --name aisolution \
  --resource-group rg-aisolution-prod-001 \
  --traffic aisolution-green=100

# 4. Verify
curl -f https://aisolution.azurecontainerapps.io/health
```

## Release Quality Metrics

### Definition of Done
- ✅ All unit tests passing (>80% coverage)
- ✅ All integration tests passing
- ✅ Security scans passing (no high/critical findings)
- ✅ Performance benchmarks within SLA
- ✅ Code review approved (2 reviewers)
- ✅ Release notes completed
- ✅ Documentation updated
- ✅ Backward compatibility validated
- ✅ Deployment plan reviewed
- ✅ Rollback procedure tested

### Post-Deployment Validation
```
Immediate (0-15 min):
├── Health check endpoints responding
├── Critical business flows working
├── Error rates normal
└── Resource utilization expected

Short-term (15 min - 2 hours):
├── No increase in error rate
├── Performance metrics stable
├── User-reported issues minimal
└── Webhook deliveries functioning

Long-term (2-24 hours):
├── Database integrity verified
├── Backup jobs successful
├── Cost metrics stable
└── No latent issues reported
```

## Version Management

### NuGet Package Versioning
```xml
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    <TargetFramework>net9.0</TargetFramework>
    <PackageId>AISolution.Client</PackageId>
    <Version>1.2.0</Version>
    <Authors>AISolution Team</Authors>
    <Description>Client SDK for AISolution Control Plane</Description>
    <PackageProjectUrl>https://github.com/aevenoperation/ai-control-plane</PackageProjectUrl>
    <PackageLicense>MIT</PackageLicense>
    <RepositoryUrl>https://github.com/aevenoperation/ai-control-plane</RepositoryUrl>
    <RepositoryType>git</RepositoryType>
  </PropertyGroup>
</Project>
```

### Container Image Versioning
```dockerfile
# Tag with multiple labels
# latest, 1.2.0, 1.2, 1

FROM mcr.microsoft.com/dotnet/aspnet:9 AS final
# ... application code ...
LABEL version="1.2.0" \
      description="AISolution Control Plane v1.2.0" \
      maintainer="platform@aevenoperation.com"
```

## Branching & Environment Standards

Follow the release branching model:
- `main`: Production releases (locked, requires approval)
- `release/v*`: Release candidate branches (stabilization, bug fixes)
- `dev`: Development (continuous integration)
- `test`: Testing branch
- `stage`: Staging branch

### Release Branch Workflow
```
dev (latest development)
  ↓
git checkout -b release/v1.2.0
  ↓
  - Version bumps
  - Release notes
  - Bug fixes only
  ↓
PR: release/v1.2.0 → main
  - Code review (2 approvers)
  - Quality validation
  - 4-hour timer for prod
  ↓
Merge and tag
  - git tag v1.2.0
  - git push origin v1.2.0
  ↓
Deploy to production
```

## Contribution & Review

- All release changes require approval from release team leads
- Use GitHub MCP to create release issues and deployment tracking
- Submit release PRs with version bumps, release notes, and deployment plan
- Validate all tests pass and quality metrics are met before releasing
- Coordinate multi-service releases with dependency sequencing
- Maintain detailed release notes and upgrade guides
- Monitor post-deployment metrics and incident response

## References

- [AI Control Plane Project Requirements](../../docs/AI_CONTROL_PLANE_PROJECT_REQUIREMENTS.md)
- [AI Control Plane Instructions](../instructions/ai-control-plane.instructions.md)
- [Semantic Versioning](https://semver.org/)
- [GitHub Actions Documentation](https://docs.github.com/en/actions)
- [Azure Container Apps Documentation](https://docs.microsoft.com/en-us/azure/container-apps/)
- [GitHub MCP Server Documentation](https://github.com/modelcontextprotocol/servers/tree/main/src/github)
- [Release Engineering Best Practices](https://www.atlassian.com/continuous-delivery/release-management/)

---

_This file is intended for use by GitHub Copilot and other code agents to automate release management, deployment automation, and release quality validation across all aevenoperation repositories._

```
