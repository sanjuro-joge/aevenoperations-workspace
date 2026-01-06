# Version Compatibility Matrix

**Navigation**: [Home](../Home) > [Reference](../Reference) > Version Compatibility

## Overview

This document defines version compatibility requirements across all workspace projects and APIs. It provides clear guidance on:
- Which API versions work together
- Breaking changes and migration paths
- Deprecation timelines
- Backward compatibility guarantees

**Purpose**: Ensure smooth upgrades and prevent compatibility issues (BA-004 compliance)

---

## Compatibility Policy

### Semantic Versioning

All projects follow [Semantic Versioning 2.0.0](https://semver.org/):
- **MAJOR** (v2.0.0): Breaking changes, incompatible API changes
- **MINOR** (v1.1.0): New features, backward compatible
- **PATCH** (v1.0.1): Bug fixes, backward compatible

### API Versioning Strategy

APIs use **URL-based versioning**:
```
https://api.aicontrolplane.cloud/api/v1/policies  ← Version 1
https://api.aicontrolplane.cloud/api/v2/policies  ← Version 2
```

### Support Lifecycle

| Status | Description | Support Duration |
|--------|-------------|------------------|
| **Current** | Latest stable version | Indefinite |
| **Maintenance** | Previous major version | 12 months after new major release |
| **Deprecated** | Scheduled for removal | 6 months notice minimum |
| **Sunset** | No longer supported | End of life |

---

## Current Version Status

### API Versions (as of January 2026)

| API | Current Version | Status | Released | Sunset Date |
|-----|----------------|--------|----------|-------------|
| **Policy Management API** | v1.0 | ✅ Current | 2025-06-01 | TBD |
| **Orchestration API** | v1.1 | ✅ Current | 2025-12-01 | TBD |
| **Dashboard API** | v1.0 | ✅ Current | 2025-09-01 | TBD |
| **AI Model API** | v1.2 | ✅ Current | 2025-10-01 | TBD |
| **Patch Management API** | v1.0 | ✅ Current | 2025-07-01 | TBD |
| **Documentation API** | v1.0 | ✅ Current | 2025-08-01 | TBD |

### Application Versions

| Project | Current Version | Released | Min API Version Required |
|---------|----------------|----------|--------------------------|
| **ai-control-plane** | v1.5.0 | 2026-01-01 | - (provides APIs) |
| **ai-control-plane-ui** | v1.3.0 | 2025-12-15 | Policy v1.0, Dashboard v1.0 |
| **AISolution** | v2.1.0 | 2025-12-20 | Events (no version) |
| **vmpatching** | v1.8.0 | 2025-12-10 | Orchestration v1.1 |
| **control-plane-docs-service** | v1.2.0 | 2025-11-15 | Config v1.0 (optional) |

---

## Compatibility Matrix

### ai-control-plane API Compatibility

#### Policy Management API

| API Version | ai-control-plane | ai-control-plane-ui | AISolution | vmpatching | Status |
|-------------|------------------|---------------------|------------|------------|--------|
| **v1.0** | v1.0+ | v1.0+ | v2.0+ | v1.5+ | ✅ Current |
| **v1.1** | v1.3+ | v1.2+ | v2.1+ | - | ✅ Current |
| **v2.0-beta** | v1.5+ | - | - | - | 🚧 Preview |

**Breaking Changes in v2.0**:
- Policy schema restructured (rules array → rules object)
- Pagination format changed (cursor-based vs. page-based)
- Authentication scope renamed (`Policy.Read` → `Policies.Read`)

**Migration Path**: See [Policy API v2 Migration Guide](#policy-api-v2-migration)

#### Orchestration API

| API Version | ai-control-plane | AISolution | vmpatching | Status |
|-------------|------------------|------------|------------|--------|
| **v1.0** | v1.0-v1.2 | v2.0+ | v1.5-v1.7 | ⚠️ Deprecated (sunset 2026-06-01) |
| **v1.1** | v1.3+ | v2.1+ | v1.8+ | ✅ Current |

**Changes in v1.1**:
- Added workflow priority field
- Added scheduled workflow support
- Enhanced error details
- **Backward compatible** with v1.0 clients

**Deprecation Notice**: v1.0 will be sunset on **June 1, 2026**. Migrate to v1.1 by April 2026.

#### Dashboard API

| API Version | ai-control-plane | ai-control-plane-ui | External Consumers | Status |
|-------------|------------------|---------------------|-------------------|--------|
| **v1.0** | v1.0+ | v1.0+ | Any | ✅ Current |

**Stability**: No breaking changes planned. v1.0 is stable and will be maintained long-term.

---

### Event Grid Event Compatibility

Event Grid events use CloudEvents schema with semantic versioning in the event type:

| Event Type | Version | Publishers | Subscribers | Schema Change |
|------------|---------|------------|-------------|---------------|
| **PolicyViolation** | - | ai-control-plane | All | None (stable) |
| **DeploymentCompleted** | - | ai-control-plane | All | None (stable) |
| **PatchCompleted** | - | vmpatching | ai-control-plane | None (stable) |
| **ComplianceAnalysisCompleted** | v1 | AISolution | ai-control-plane | Added `findings` array (v1.1) |

**Event Compatibility**: Events are additive-only (new fields added, old fields never removed).

---

### Service Bus Message Compatibility

| Message Type | Version | Senders | Receivers | Schema |
|--------------|---------|---------|-----------|--------|
| **OrchestrationCommand** | v1 | AISolution, vmpatching | ai-control-plane | Stable |

**Message Versioning**: Messages include `messageVersion` property for future evolution.

---

## Cross-Project Compatibility

### ai-control-plane ↔ ai-control-plane-ui

| ai-control-plane | ai-control-plane-ui | Compatibility | Notes |
|------------------|---------------------|---------------|-------|
| **v1.0-v1.2** | v1.0 | ✅ Full | Policy API v1.0 |
| **v1.3-v1.4** | v1.0-v1.1 | ✅ Full | Policy API v1.1 backward compatible |
| **v1.5** | v1.3 | ✅ Full | Current production versions |
| **v2.0** | v1.3 | ⚠️ Partial | UI must upgrade to v2.0 for full features |
| **v2.0** | v2.0 | ✅ Full | Future versions |

**Recommendation**: Keep UI within 1 major version of backend.

### ai-control-plane ↔ AISolution

| ai-control-plane | AISolution | Compatibility | Notes |
|------------------|------------|---------------|-------|
| **v1.0+** | v2.0-v2.0.5 | ✅ Full | Event Grid only |
| **v1.3+** | v2.1+ | ✅ Full | Current production versions |
| **v2.0** | v2.1 | ✅ Full | Event schema unchanged |

**Recommendation**: AISolution has loose coupling (events only), so compatibility is high.

### ai-control-plane ↔ vmpatching

| ai-control-plane | vmpatching | Compatibility | Notes |
|------------------|------------|---------------|-------|
| **v1.0-v1.2** | v1.5-v1.7 | ⚠️ Limited | Orchestration API v1.0 (deprecated) |
| **v1.3+** | v1.8+ | ✅ Full | Orchestration API v1.1 (current) |
| **v2.0** | v1.8 | ⚠️ Partial | vmpatching must upgrade for full support |

**Recommendation**: Upgrade vmpatching to v1.8+ before ai-control-plane v2.0 deployment.

### ai-control-plane ↔ control-plane-docs-service

| ai-control-plane | docs-service | Compatibility | Notes |
|------------------|--------------|---------------|-------|
| **Any version** | Any version | ✅ Full | Loosely coupled (optional dependency) |

**Recommendation**: Fully independent deployment.

---

## Runtime Dependency Compatibility

### .NET Runtime

| Project | Required .NET Version | Compatible Versions |
|---------|----------------------|---------------------|
| **ai-control-plane** | .NET 9.0 | .NET 9.0+ |
| **AISolution** | .NET 9.0 | .NET 9.0+ |

**Important**: .NET 8.0 is **not compatible**. All .NET projects require .NET 9.0.

### Node.js Runtime

| Project | Required Node.js Version | Compatible Versions |
|---------|-------------------------|---------------------|
| **ai-control-plane-ui** | Node.js 20.x | 20.9.0 - 20.x.x |

**Important**: Node.js 18.x and 22.x are **not tested**. Use Node.js 20.x only.

### Python Runtime

| Project | Required Python Version | Compatible Versions |
|---------|------------------------|---------------------|
| **vmpatching** | Python 3.11 | 3.11.x only |
| **control-plane-docs-service** | Python 3.11 | 3.11.x, 3.12.x |

### PowerShell Runtime

| Project | Required PowerShell Version | Compatible Versions |
|---------|----------------------------|---------------------|
| **vmpatching** | PowerShell 7.x | 7.3+, 7.4.x |

---

## Azure Service Compatibility

### Azure SDK Versions

| Service | SDK | Required Version | Compatible Versions |
|---------|-----|------------------|---------------------|
| **Azure SQL** | Microsoft.Data.SqlClient | 5.1+ | 5.1.x - 5.2.x |
| **Cosmos DB** | Microsoft.Azure.Cosmos | 3.38+ | 3.38+ |
| **Event Grid** | Azure.Messaging.EventGrid | 4.20+ | 4.20+ |
| **Service Bus** | Azure.Messaging.ServiceBus | 7.17+ | 7.17+ |
| **Key Vault** | Azure.Security.KeyVault.Secrets | 4.5+ | 4.5+ |
| **Identity** | Azure.Identity | 1.10+ | 1.10+ |

### Azure Resource API Versions

| Resource | API Version | Status |
|----------|-------------|--------|
| **Event Grid** | 2023-12-15-preview | ✅ Supported |
| **Service Bus** | 2022-10-01-preview | ✅ Supported |
| **Cosmos DB** | 2023-11-15 | ✅ Supported |
| **Azure SQL** | 2021-11-01 | ✅ Supported |

---

## Breaking Change Examples & Migration

### Example 1: Policy API v1 → v2 Migration

#### v1.0 Request (Current)
```http
GET /api/v1/policies?page=2&pageSize=20
```

#### v1.0 Response
```json
{
  "policies": [...],
  "pagination": {
    "page": 2,
    "pageSize": 20,
    "totalPages": 5,
    "totalCount": 100
  }
}
```

#### v2.0 Request (Future)
```http
GET /api/v2/policies?cursor=eyJpZCI6IjEyMyJ9&limit=20
```

#### v2.0 Response
```json
{
  "policies": [...],
  "pagination": {
    "nextCursor": "eyJpZCI6IjE0MyJ9",
    "hasMore": true,
    "count": 20
  }
}
```

#### Migration Code (.NET)

```csharp
// Before (v1)
public async Task<PolicyListResponse> GetPoliciesV1Async(int page, int pageSize)
{
    var url = $"/api/v1/policies?page={page}&pageSize={pageSize}";
    return await _httpClient.GetFromJsonAsync<PolicyListResponse>(url);
}

// After (v2)
public async Task<PolicyListResponseV2> GetPoliciesV2Async(string? cursor, int limit)
{
    var url = $"/api/v2/policies?limit={limit}";
    if (!string.IsNullOrEmpty(cursor))
    {
        url += $"&cursor={cursor}";
    }
    return await _httpClient.GetFromJsonAsync<PolicyListResponseV2>(url);
}

// Migration helper - Use both during transition
public async Task<IEnumerable<Policy>> GetAllPoliciesAsync()
{
    // Try v2 first (cursor-based), fall back to v1 (page-based)
    try
    {
        return await GetAllPoliciesV2Async();
    }
    catch (HttpRequestException ex) when (ex.StatusCode == HttpStatusCode.NotFound)
    {
        // v2 not available, use v1
        return await GetAllPoliciesV1Async();
    }
}
```

---

### Example 2: Event Schema Evolution

#### ComplianceAnalysisCompleted v1.0 (Current)
```json
{
  "eventType": "ComplianceAnalysisCompleted",
  "subject": "/analysis/comp-abc123",
  "data": {
    "analysisId": "comp-abc123",
    "resourceId": "vm-001",
    "projectId": "vmpatching",
    "status": "completed"
  }
}
```

#### ComplianceAnalysisCompleted v1.1 (Enhanced - Backward Compatible)
```json
{
  "eventType": "ComplianceAnalysisCompleted",
  "subject": "/analysis/comp-abc123",
  "data": {
    "analysisId": "comp-abc123",
    "resourceId": "vm-001",
    "projectId": "vmpatching",
    "status": "completed",
    "findings": [                    // ← New field (optional)
      {
        "type": "violation",
        "severity": "high",
        "policyId": "pol-123"
      }
    ],
    "version": "1.1"                // ← Version indicator
  }
}
```

#### Handling in Consumer

```csharp
// Robust event handler supporting both v1.0 and v1.1
public async Task HandleComplianceEventAsync(EventGridEvent eventGridEvent)
{
    var data = eventGridEvent.Data.ToObjectFromJson<ComplianceEventData>();
    
    _logger.LogInformation(
        "Compliance analysis {AnalysisId} completed with status {Status}",
        data.AnalysisId,
        data.Status);
    
    // Check for v1.1 features
    if (data.Findings != null && data.Findings.Any())
    {
        _logger.LogInformation(
            "Processing {Count} findings from v1.1 event",
            data.Findings.Count);
        
        foreach (var finding in data.Findings)
        {
            await ProcessFindingAsync(finding);
        }
    }
    else
    {
        _logger.LogInformation("Event is v1.0 format (no findings)");
    }
}
```

---

## Deprecation Schedule

### Scheduled Deprecations

| API/Feature | Deprecated Date | Sunset Date | Replacement |
|-------------|----------------|-------------|-------------|
| **Orchestration API v1.0** | 2025-12-01 | 2026-06-01 | Orchestration API v1.1 |
| **Policy.Read scope** | - | 2026-12-01 | Policies.Read scope (v2.0) |

### Deprecation Process

**Note**: See the comprehensive [Breaking Change Policy](../Architecture/Dependency-Matrix#breaking-change-policy) for full details.

1. **Announcement** (T-6 months): Deprecation notice in release notes
2. **Warning Phase** (T-3 months): API returns `X-Deprecated: true` header
3. **Migration Period** (T-1 month): Migration guide published
4. **Sunset**: API/feature removed
5. **Maintenance Mode** (12 months): Old version receives security patches only

### Example Deprecation Header

```http
HTTP/1.1 200 OK
X-Deprecated: true
X-Sunset: "2026-06-01T00:00:00Z"
X-Deprecation-Notice: "Orchestration API v1.0 is deprecated. Migrate to v1.1 by June 2026."
Link: <https://docs.aicontrolplane.cloud/migration/orchestration-v1-1>; rel="migration-guide"
```

---

## Testing Compatibility

### Compatibility Test Matrix

We maintain automated compatibility tests between versions:

| Test Suite | Coverage | Frequency |
|------------|----------|-----------|
| **API Contract Tests** | All API versions | Every commit |
| **Event Schema Tests** | Event Grid, Service Bus | Daily |
| **Cross-Project Integration** | All project pairs | Weekly |
| **Runtime Compatibility** | .NET, Node.js, Python | On dependency updates |

### Test Example

```csharp
[Theory]
[InlineData("v1.0", "v1.3.0")] // ai-control-plane v1.3 with Policy API v1.0
[InlineData("v1.1", "v1.5.0")] // ai-control-plane v1.5 with Policy API v1.1
public async Task PolicyApi_CrossVersion_ShouldBeCompatible(string apiVersion, string backendVersion)
{
    // Arrange
    var client = CreatePolicyApiClient(apiVersion);
    
    // Act
    var policies = await client.GetPoliciesAsync();
    
    // Assert
    Assert.NotNull(policies);
    Assert.NotEmpty(policies.Policies);
}
```

---

## Version Upgrade Paths

### Safe Upgrade Sequences

#### Scenario 1: Upgrade ai-control-plane to v1.5

```
Current State:
  ai-control-plane: v1.3
  ai-control-plane-ui: v1.2
  AISolution: v2.1
  vmpatching: v1.7

Upgrade Sequence:
  1. ✅ Upgrade vmpatching to v1.8 (for Orchestration API v1.1)
  2. ✅ Upgrade ai-control-plane to v1.5
  3. ✅ Upgrade ai-control-plane-ui to v1.3 (optional, but recommended)
  4. ✅ AISolution v2.1 remains compatible (no action needed)
```

#### Scenario 2: Upgrade to ai-control-plane v2.0 (Future)

```
Current State:
  ai-control-plane: v1.5
  ai-control-plane-ui: v1.3
  AISolution: v2.1
  vmpatching: v1.8

Upgrade Sequence:
  1. ⚠️ Review breaking changes in v2.0 release notes
  2. ⚠️ Upgrade ai-control-plane-ui to v2.0 (breaking changes)
  3. ✅ Deploy ai-control-plane v2.0 (supports both v1 and v2 APIs temporarily)
  4. ✅ AISolution v2.1 remains compatible (events unchanged)
  5. ⚠️ Upgrade vmpatching to v2.0 (if new orchestration features needed)
  6. ✅ Deprecate v1 APIs after 12 months
```

---

## Rollback Compatibility

### Rollback Support

| From Version | To Version | Supported | Notes |
|--------------|------------|-----------|-------|
| v1.5 | v1.4 | ✅ Yes | No database schema changes |
| v1.5 | v1.3 | ⚠️ Conditional | Check for schema changes in release notes |
| v1.5 | v1.0 | ❌ No | Too many changes, data migration required |

### Rollback Checklist

Before rolling back:
1. ✅ Check database migrations (can they be reverted?)
2. ✅ Check Event Grid schema changes (are subscribers compatible?)
3. ✅ Verify dependent services are compatible with older version
4. ✅ Test rollback in staging environment

---

## Support & Contact

### Version Support Questions

For compatibility and version support questions:

- **Documentation**: [docs.aicontrolplane.cloud/compatibility](https://docs.aicontrolplane.cloud/compatibility)
- **Slack**: #api-compatibility
- **Email**: platform-support@aevenoperation.com

### Reporting Compatibility Issues

Create an issue with the `compatibility` label:
- Repository: [aevenoperation/ai-control-plane-workspace](https://github.com/aevenoperation/ai-control-plane-workspace/issues)
- Template: Use "Compatibility Issue" template
- Include: Versions involved, error messages, reproduction steps

---

## See Also

- [API Contract Registry](API-Contracts) - API specifications
- [Dependency Matrix](../Architecture/Dependency-Matrix) - Project dependencies and circular dependency analysis
- [Breaking Change Policy](../Architecture/Dependency-Matrix#breaking-change-policy) - **NEW**: Formal breaking change management
- [Runtime Dependency Versions](../Architecture/Dependency-Matrix#runtime-dependency-version-constraints) - **NEW**: Exact version constraints
- [Integration Patterns](../Architecture/Integration-Patterns) - Integration guides
- [Migration Guides](../Operations/Migration-Guides) - Version migration procedures

---

**Last Updated**: January 6, 2026  
**Owner**: Platform Team  
**Status**: ✅ BA-004 Compliant - Phase 3 Complete  
**Next Review**: April 1, 2026 (quarterly review)
