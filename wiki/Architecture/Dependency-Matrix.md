# Dependency Matrix

**Navigation**: [Home](../Home) > [Architecture](../Architecture) > Dependency Matrix

## Overview

This document provides a comprehensive view of runtime dependencies, API dependencies, and shared resources across all 5 workspace projects. Understanding these dependencies is critical for:
- Deployment ordering and orchestration
- Impact analysis for changes
- Incident troubleshooting
- Capacity planning

**Purpose**: Satisfy BA-004 (Cross-Project Integration Transparency) with dependency transparency

---

## Dependency Visualization

### Project Dependency Graph

```mermaid
graph TB
    subgraph "Tier 0: Central Hub"
        WS[ai-control-plane-workspace<br/>Orchestration Hub]
    end
    
    subgraph "Tier 1: Core Platform"
        ACP[ai-control-plane<br/>Governance Engine]
        AIS[AISolution<br/>AI Platform]
    end
    
    subgraph "Tier 2: Services"
        UI[ai-control-plane-ui<br/>Dashboard]
        DOCS[control-plane-docs-service<br/>Documentation Service]
    end
    
    subgraph "Tier 3: Operations"
        VM[vmpatching<br/>SAP Automation]
    end
    
    WS -.->|orchestrates| ACP
    WS -.->|orchestrates| AIS
    WS -.->|orchestrates| UI
    WS -.->|orchestrates| VM
    WS -.->|orchestrates| DOCS
    
    UI -->|depends on| ACP
    UI -->|uses| AIS
    UI -->|embeds| DOCS
    
    VM -.->|informs| ACP
    
    AIS -.->|architectural parent| ACP
    
    style ACP fill:#e1f5ff
    style AIS fill:#f0e1ff
    style UI fill:#fff4e1
    style VM fill:#e1ffe1
    style DOCS fill:#ffe1e1
    style WS fill:#d3d3d3
```

**Legend**:
- **Solid arrow** (→): Hard runtime dependency
- **Dashed arrow** (-.->): Soft/informational relationship
- **Two-way dashed**: Bidirectional communication

---

## Quick Reference

### Dependency Tiers

```
Tier 0: Infrastructure Services (Azure Platform)
  ↓
Tier 1: Core Platform (ai-control-plane, AISolution)
  ↓
Tier 2: Services (ai-control-plane-ui, control-plane-docs-service)
  ↓
Tier 3: Operations (vmpatching)
```

### Critical Paths

**Most Critical**: ai-control-plane → affects all other projects  
**Deployment Order**: ai-control-plane → AISolution/vmpatching → ai-control-plane-ui/docs-service

---

## Complete Dependency Matrix

| Project | Runtime Dependencies | API Dependencies | Shared Resources | Deployment Order |
|---------|---------------------|------------------|------------------|------------------|
| **ai-control-plane** | Azure SQL, Azure Key Vault, Event Grid, Service Bus | None (foundational) | App Insights, Event Grid topic, Service Bus queue | 1st (foundational) |
| **ai-control-plane-ui** | Node.js 20, React 18, CDN | ai-control-plane API v1 (REST + WebSocket) | CDN, Storage Account, App Insights | 4th (depends on ai-cp) |
| **AISolution** | .NET 9, Cosmos DB, Azure OpenAI, Key Vault | ai-control-plane Events (Event Grid subscriber) | Key Vault, App Insights, Event Grid topic | 2nd (parallel with vmpatching) |
| **vmpatching** | PowerShell 7, Python 3.11, Azure Automation | ai-control-plane Orchestration API | Automation Account, App Insights, Event Grid topic | 2nd (parallel with AISolution) |
| **control-plane-docs-service** | Python 3.11, FastAPI, MkDocs, Elasticsearch | ai-control-plane Config API (optional) | Storage Account, CDN, App Insights | 4th (independent) |

---

## Project 1: ai-control-plane (Core Platform)

### Overview
- **Type**: Core Platform
- **Technology**: .NET 9, Azure SQL, Azure Key Vault
- **Tier**: 1 (Foundational)
- **Deployment Priority**: Highest (must deploy first)

### Runtime Dependencies

| Dependency | Type | Purpose | Criticality | Fallback Strategy |
|------------|------|---------|-------------|-------------------|
| **Azure SQL Database** | Database | Policy storage, configuration | Critical | Read-only mode |
| **Azure Key Vault** | Secrets Management | API keys, connection strings | Critical | Cached secrets (10min TTL) |
| **Azure Event Grid** | Event Bus | Event publishing | High | Queue locally, retry |
| **Azure Service Bus** | Message Queue | Command processing | High | In-memory queue, replay |
| **Azure Application Insights** | Telemetry | Logging, metrics, traces | Medium | Local logs |
| **Azure AD** | Authentication | OAuth 2.0, RBAC | Critical | No fallback (fail closed) |
| **.NET 9 Runtime** | Application Runtime | Code execution | Critical | No fallback |

### API Dependencies
**None** - This is the foundational service that other projects depend on.

### Provides APIs To
- ai-control-plane-ui (Dashboard API consumer)
- AISolution (Event Grid subscriber)
- vmpatching (Orchestration API consumer)
- control-plane-docs-service (Config API consumer)

### Shared Resources (Owned)
- **Event Grid Topic**: `acp-governance-events`
  - Publishers: ai-control-plane
  - Subscribers: ai-control-plane-ui, AISolution, vmpatching
- **Service Bus Queue**: `acp-orchestration-commands`
  - Publishers: AISolution, vmpatching
  - Consumers: ai-control-plane
- **Application Insights**: `acp-insights-prod`
  - Used by: All projects for telemetry

### Configuration
```json
{
  "ConnectionStrings": {
    "AzureSql": "Server=tcp:acp-sql-prod.database.windows.net;Database=acp-policies;",
    "ServiceBus": "acp-servicebus-prod.servicebus.windows.net"
  },
  "EventGrid": {
    "TopicEndpoint": "https://acp-eventgrid-prod.westeurope-1.eventgrid.azure.net/api/events"
  },
  "KeyVault": {
    "VaultUri": "https://acp-kv-prod.vault.azure.net/"
  }
}
```

### Health Check Dependencies
```http
GET /health
{
  "status": "healthy",
  "dependencies": {
    "azureSql": { "status": "healthy", "responseTime": "15ms" },
    "keyVault": { "status": "healthy", "responseTime": "45ms" },
    "eventGrid": { "status": "healthy", "responseTime": "30ms" },
    "serviceBus": { "status": "healthy", "responseTime": "25ms" }
  }
}
```

---

## Project 2: ai-control-plane-ui (Dashboard)

### Overview
- **Type**: Service (Frontend)
- **Technology**: React 18, TypeScript, Node.js 20
- **Tier**: 2 (Depends on ai-control-plane)
- **Deployment Priority**: Medium (deploy after ai-control-plane)

### Runtime Dependencies

| Dependency | Type | Purpose | Criticality | Fallback Strategy |
|------------|------|---------|-------------|-------------------|
| **Node.js 20** | Runtime | JavaScript execution | Critical | No fallback |
| **Azure CDN** | Content Delivery | Static asset serving | High | Origin server fallback |
| **Azure Storage** | Static Storage | Build artifacts | High | Cached version |
| **Azure AD (MSAL.js)** | Authentication | User authentication | Critical | No fallback |
| **Application Insights** | Telemetry | Browser telemetry | Medium | Local console logs |

### API Dependencies

| API | Version | Purpose | Endpoints Used | Criticality |
|-----|---------|---------|----------------|-------------|
| **ai-control-plane Policy API** | v1 | Policy management | GET/POST/PUT /api/v1/policies | Critical |
| **ai-control-plane Orchestration API** | v1 | Workflow triggering | POST /api/v1/orchestration/workflows | High |
| **ai-control-plane Dashboard API** | v1 | Dashboard data | GET /api/v1/dashboard/* | Critical |
| **ai-control-plane WebSocket** | - | Real-time updates | wss://.../ws | Medium |

### WebSocket Dependency

```typescript
// Real-time connection to ai-control-plane
// Note: Authentication via subprotocol to avoid token exposure in URLs
const wsUrl = `wss://${config.apiBaseUrl}/ws`;
const ws = new WebSocket(wsUrl, ['bearer', accessToken]);

ws.onmessage = (event) => {
  const update = JSON.parse(event.data);
  // Handle PolicyViolation, DeploymentCompleted, etc.
};
```

### Shared Resources (Consumer)
- **CDN**: `acp-ui-cdn-prod` (Azure Front Door)
- **Storage Account**: `acpuistorageprod` (static website hosting)
- **Application Insights**: `acp-insights-prod` (shared telemetry)

### Configuration
```json
{
  "apiBaseUrl": "https://prod-acp.azurewebsites.net",
  "auth": {
    "clientId": "your-client-id",
    "tenantId": "your-tenant-id",
    "redirectUri": "https://ui.aicontrolplane.cloud",
    "scopes": ["api://acp/Dashboard.Read", "api://acp/Policy.Read"]
  },
  "websocket": {
    "url": "wss://prod-acp.azurewebsites.net/ws",
    "reconnectInterval": 5000
  }
}
```

### Fallback Behavior
- **API Unavailable**: Show cached data + offline banner
- **WebSocket Disconnect**: Fall back to polling (30s interval)
- **CDN Failure**: Serve from origin (Azure Storage)

---

## Project 3: AISolution (AI Platform)

### Overview
- **Type**: Core Platform
- **Technology**: .NET 9, Cosmos DB, Azure OpenAI
- **Tier**: 1 (Parallel with vmpatching)
- **Deployment Priority**: High (deploy early, parallel with vmpatching)

### Runtime Dependencies

| Dependency | Type | Purpose | Criticality | Fallback Strategy |
|------------|------|---------|-------------|-------------------|
| **.NET 9 Runtime** | Runtime | Code execution | Critical | No fallback |
| **Cosmos DB** | NoSQL Database | AI model metadata, results | Critical | Read-only mode |
| **Azure OpenAI** | AI Service | Model inference | Critical | Cached responses (limited) |
| **Azure Key Vault** | Secrets | API keys, connection strings | Critical | Cached secrets |
| **Azure Event Grid** | Event Bus | Compliance event publishing | High | Queue + retry |
| **Application Insights** | Telemetry | Logging, metrics | Medium | Local logs |

### API Dependencies

| API | Version | Purpose | Type | Criticality |
|-----|---------|---------|------|-------------|
| **ai-control-plane Events** | - | Compliance events | Event Grid Subscription | Medium |
| **ai-control-plane Config API** | v1 | Configuration retrieval | REST | Low |

### Event Grid Integration

```csharp
// Subscribe to ai-control-plane governance events
{
  "eventSubscriptionName": "aisolution-compliance-subscription",
  "eventTypes": ["PolicyViolation", "DeploymentCompleted"],
  "endpoint": "https://aisolution-prod.azurewebsites.net/api/webhooks/eventgrid"
}
```

### Publishes Events To

| Event Type | Topic | Subscribers | Purpose |
|------------|-------|-------------|---------|
| **ComplianceAnalysisCompleted** | `aisolution-compliance-events` | ai-control-plane | Notify compliance scan results |
| **ModelDeploymentCompleted** | `aisolution-compliance-events` | ai-control-plane | Notify model deployment status |

### Sends Commands To

| Queue | Command Type | Purpose |
|-------|--------------|---------|
| `acp-orchestration-commands` | OrchestrationCommand | Trigger workflows in ai-control-plane |

### Shared Resources (Consumer)
- **Key Vault**: `acp-kv-prod` (shared secrets)
- **Application Insights**: `acp-insights-prod` (shared telemetry)

### Shared Resources (Owned)
- **Event Grid Topic**: `aisolution-compliance-events`
- **Cosmos DB**: `aisolution-cosmos-prod` (independent)

### Configuration
```json
{
  "CosmosDb": {
    "EndpointUri": "https://aisolution-cosmos-prod.documents.azure.com:443/",
    "DatabaseId": "aisolution",
    "ContainerId": "models"
  },
  "AzureOpenAI": {
    "Endpoint": "https://prod-openai.openai.azure.com/",
    "DeploymentName": "gpt-4"
  },
  "ControlPlane": {
    "EventGridTopic": "https://acp-eventgrid-prod.westeurope-1.eventgrid.azure.net/api/events",
    "ServiceBusQueue": "acp-orchestration-commands"
  }
}
```

---

## Project 4: vmpatching (Operations)

### Overview
- **Type**: Operations
- **Technology**: PowerShell 7, Python 3.11, Azure Automation
- **Tier**: 1 (Parallel with AISolution)
- **Deployment Priority**: High (deploy early, parallel with AISolution)

### Runtime Dependencies

| Dependency | Type | Purpose | Criticality | Fallback Strategy |
|------------|------|---------|-------------|-------------------|
| **PowerShell 7** | Runtime | Automation scripts | Critical | No fallback |
| **Python 3.11** | Runtime | Advanced orchestration | High | PowerShell fallback |
| **Azure Automation** | Orchestration | Runbook execution | Critical | Manual execution |
| **Azure Key Vault** | Secrets | Credentials, keys | Critical | Cached credentials |
| **Azure Event Grid** | Event Bus | Status event publishing | High | Queue + retry |
| **Application Insights** | Telemetry | Logging, metrics | Medium | Local logs |

### API Dependencies

| API | Version | Purpose | Type | Criticality |
|-----|---------|---------|------|-------------|
| **ai-control-plane Orchestration API** | v1 | Workflow coordination | REST | High |
| **ai-control-plane Config API** | v1 | Retrieve configuration | REST | Medium |

### Integration Example

```powershell
# Call ai-control-plane Orchestration API
$token = Get-AzAccessToken -ResourceUrl "api://acp/.default"
$headers = @{
    "Authorization" = "Bearer $($token.Token)"
    "Content-Type" = "application/json"
}

$body = @{
    workflowId = $workflowId
    status = "completed"
    patchesApplied = 15
} | ConvertTo-Json

Invoke-RestMethod `
    -Uri "https://prod-acp.azurewebsites.net/api/v1/orchestration/workflows/$workflowId/status" `
    -Method PUT `
    -Headers $headers `
    -Body $body
```

### Publishes Events To

| Event Type | Topic | Subscribers | Purpose |
|------------|-------|-------------|---------|
| **PatchCompleted** | `vmpatching-status-events` | ai-control-plane | Notify patch completion |
| **MaintenanceScheduled** | `vmpatching-status-events` | ai-control-plane, ai-control-plane-ui | Notify maintenance window |
| **ComplianceCheck** | `vmpatching-status-events` | ai-control-plane | Report compliance status |

### Consumes Messages From

| Queue | Message Type | Purpose |
|-------|--------------|---------|
| `acp-orchestration-commands` | OrchestrationCommand | Receive workflow commands from ai-control-plane |

### Shared Resources (Consumer)
- **Application Insights**: `acp-insights-prod`
- **Key Vault**: `acp-kv-prod`

### Shared Resources (Owned)
- **Event Grid Topic**: `vmpatching-status-events`
- **Automation Account**: `vmpatching-automation-prod`
- **Storage Account**: `vmpatchingstorageprod` (runbook storage)

### Configuration
```json
{
  "ControlPlane": {
    "BaseUrl": "https://prod-acp.azurewebsites.net",
    "OrchestrationApiPath": "/api/v1/orchestration",
    "EventGridTopic": "https://acp-eventgrid-prod.westeurope-1.eventgrid.azure.net/api/events"
  },
  "Automation": {
    "AccountName": "vmpatching-automation-prod",
    "ResourceGroup": "rg-vmpatching-prod"
  }
}
```

---

## Project 5: control-plane-docs-service (Documentation)

### Overview
- **Type**: Service (Backend)
- **Technology**: Python 3.11, FastAPI, MkDocs Material, Elasticsearch
- **Tier**: 2 (Independent)
- **Deployment Priority**: Low (can deploy independently)

### Runtime Dependencies

| Dependency | Type | Purpose | Criticality | Fallback Strategy |
|------------|------|---------|-------------|-------------------|
| **Python 3.11** | Runtime | Code execution | Critical | No fallback |
| **FastAPI** | Framework | REST API | Critical | No fallback |
| **MkDocs Material** | Static Generator | Documentation site | High | Pre-built fallback |
| **Elasticsearch** | Search Engine | Full-text search | High | Basic string search |
| **Azure Storage** | Storage | Static site hosting | High | CDN cache |
| **Azure CDN** | Content Delivery | Global distribution | Medium | Origin fallback |
| **Application Insights** | Telemetry | Logging, metrics | Medium | Local logs |

### API Dependencies

| API | Version | Purpose | Type | Criticality |
|-----|---------|---------|------|-------------|
| **ai-control-plane Config API** | v1 | Optional configuration | REST | Low (optional) |

### Configuration
```json
{
  "elasticsearch": {
    "hosts": ["https://docs-search-prod.search.windows.net"],
    "index": "documentation"
  },
  "storage": {
    "accountName": "docsstorageprod",
    "containerName": "docs-static"
  },
  "cdn": {
    "endpoint": "https://docs.aicontrolplane.cloud"
  },
  "controlPlane": {
    "configApiUrl": "https://prod-acp.azurewebsites.net/api/v1/config/docs-service"
  }
}
```

### Shared Resources (Consumer)
- **Application Insights**: `acp-insights-prod`

### Shared Resources (Owned)
- **Storage Account**: `docsstorageprod` (independent)
- **CDN Profile**: `docs-cdn-prod` (independent)
- **Search Service**: `docs-search-prod` (independent)

### Independence Note
This service has **minimal dependencies** on other projects and can be deployed/updated independently. It's designed to continue operating even if ai-control-plane is unavailable.

---

## Cross-Project Resource Usage

### Shared Azure Resources

| Resource | Type | Owner | Consumers | Purpose |
|----------|------|-------|-----------|---------|
| **acp-insights-prod** | Application Insights | ai-control-plane | All projects | Unified telemetry |
| **acp-kv-prod** | Key Vault | ai-control-plane | ai-control-plane, AISolution, vmpatching | Shared secrets |
| **acp-eventgrid-prod** | Event Grid | Platform | ai-control-plane, AISolution, vmpatching | Event routing |
| **acp-servicebus-prod** | Service Bus | ai-control-plane | ai-control-plane, AISolution, vmpatching | Message queuing |

### Network Resources

| Resource | Type | Purpose | Projects |
|----------|------|---------|----------|
| **VNet: acp-vnet-prod** | Virtual Network | Network isolation | All projects |
| **Subnet: acp-subnet-services** | Subnet | Service hosting | ai-control-plane, AISolution, vmpatching |
| **Subnet: acp-subnet-data** | Subnet | Data services | Azure SQL, Cosmos DB |
| **Private Endpoints** | Network | Secure connectivity | All data services |
| **NSG: acp-nsg-prod** | Network Security Group | Traffic filtering | All subnets |

### Identity & Access

| Resource | Purpose | Projects |
|----------|---------|----------|
| **Managed Identity: acp-mi-prod** | Service-to-service auth | All projects |
| **App Registration: acp-app-prod** | User authentication | ai-control-plane, ai-control-plane-ui |
| **RBAC: Policy.Read** | Read policies | All projects |
| **RBAC: Policy.Write** | Modify policies | ai-control-plane, ai-control-plane-ui |

---

## Deployment Order & Strategy

### Sequential Deployment (Production)

```
Phase 1: Infrastructure
  └─> Azure SQL, Cosmos DB, Key Vault, Event Grid, Service Bus

Phase 2: Core Platform (Parallel)
  ├─> ai-control-plane (15-20 minutes)
  └─> AISolution (10-15 minutes)
      └─> vmpatching (10-15 minutes)

Phase 3: Services (Parallel)
  ├─> ai-control-plane-ui (5-10 minutes)
  └─> control-plane-docs-service (5-10 minutes)

Phase 4: Verification
  └─> Health checks, smoke tests, integration tests
```

### Development Deployment (Fast Track)

All projects can be deployed in parallel for development environments since dependencies are more relaxed.

### Rollback Strategy

| Project | Rollback Complexity | Impact Radius | Rollback Time |
|---------|---------------------|---------------|---------------|
| **ai-control-plane** | High | All projects | 15-20 minutes |
| **ai-control-plane-ui** | Low | UI only | 2-3 minutes |
| **AISolution** | Medium | ai-control-plane integration | 10-15 minutes |
| **vmpatching** | Medium | Operations workflows | 10-15 minutes |
| **docs-service** | Low | Documentation only | 2-3 minutes |

---

## Dependency Health Monitoring

### Critical Metrics

```yaml
# Application Insights Queries
DependencyHealth:
  - name: "ai-control-plane API Availability"
    query: "requests | where name contains '/api/v1/' | summarize availability=avg(success)"
    threshold: 99.9%
    alert: Critical

  - name: "Event Grid Delivery Rate"
    query: "customEvents | where name == 'EventPublished' | summarize rate=count()"
    threshold: "> 0"
    alert: High

  - name: "Service Bus Queue Depth"
    query: "customMetrics | where name == 'ServiceBus.QueueDepth'"
    threshold: "< 1000"
    alert: High
```

### Dependency Dashboard

```
┌─────────────────────────────────────────────────────────────┐
│ Dependency Health Dashboard                                 │
├─────────────────────────────────────────────────────────────┤
│ ✅ ai-control-plane API        │ 99.98% │ 25ms p95         │
│ ✅ Azure SQL                    │ 100%   │ 15ms p95         │
│ ✅ Azure Event Grid             │ 99.95% │ 150ms p95        │
│ ⚠️  Cosmos DB                   │ 99.50% │ 350ms p95        │
│ ✅ Service Bus                  │ 99.99% │ 30ms p95         │
│ ✅ Key Vault                    │ 100%   │ 45ms p95         │
└─────────────────────────────────────────────────────────────┘
```

---

## Version Compatibility Requirements

### Minimum Compatible Versions

| Project | Current Version | Min ai-control-plane API | Min .NET/Node/Python |
|---------|----------------|--------------------------|----------------------|
| **ai-control-plane** | v1.5.0 | - | .NET 9.0 |
| **ai-control-plane-ui** | v1.3.0 | v1.0 | Node.js 20.x |
| **AISolution** | v2.1.0 | v1.0 (events) | .NET 9.0 |
| **vmpatching** | v1.8.0 | v1.1 (orchestration) | PowerShell 7.x, Python 3.11 |
| **docs-service** | v1.2.0 | v1.0 (optional) | Python 3.11 |

See [Version Compatibility](../Reference/Version-Compatibility) for detailed compatibility matrix.

---

## Breaking Change Impact Analysis

### If ai-control-plane API v2 is Released

| Project | Impact | Migration Required | Estimated Effort |
|---------|--------|-------------------|------------------|
| **ai-control-plane-ui** | High | Yes | 2-3 days |
| **AISolution** | Medium | Event schema update | 1 day |
| **vmpatching** | High | API client update | 2 days |
| **docs-service** | Low | Optional | 0.5 days |

### If Azure SQL Schema Changes

| Project | Impact | Migration Required | Estimated Effort |
|---------|--------|-------------------|------------------|
| **ai-control-plane** | Critical | Yes (EF migrations) | 1-2 days + testing |
| **Other projects** | None | No | 0 |

---

## Disaster Recovery Dependencies

### RTO (Recovery Time Objective) by Service

| Project | RTO | Blocking Dependencies | DR Priority |
|---------|-----|----------------------|-------------|
| **ai-control-plane** | 1 hour | Azure SQL, Key Vault | P0 (Critical) |
| **ai-control-plane-ui** | 30 minutes | ai-control-plane API, CDN | P1 (High) |
| **AISolution** | 2 hours | Cosmos DB, Azure OpenAI | P1 (High) |
| **vmpatching** | 4 hours | Azure Automation | P2 (Medium) |
| **docs-service** | 24 hours | Storage, Search | P3 (Low) |

### RPO (Recovery Point Objective)

| Data Store | RPO | Backup Strategy |
|------------|-----|----------------|
| **Azure SQL** | 5 minutes | Point-in-time restore (35 days) |
| **Cosmos DB** | 15 minutes | Continuous backup (30 days) |
| **Storage Accounts** | 1 hour | Geo-redundant storage (GRS) |
| **Event Grid** | N/A | Stateless (no backup needed) |
| **Service Bus** | 1 minute | Geo-disaster recovery pairing |

---

## Troubleshooting Guide

### Common Dependency Issues

#### Issue: ai-control-plane API Returning 503
**Symptoms**: All dependent services failing  
**Check**:
1. Azure SQL connectivity (`SELECT 1`)
2. Key Vault accessibility
3. Application Insights showing errors

**Impact**:
- ❌ ai-control-plane-ui: Cannot load dashboard
- ❌ vmpatching: Cannot receive orchestration commands
- ⚠️ AISolution: Event publishing delayed

#### Issue: Event Grid Delivery Failures
**Symptoms**: Events not reaching subscribers  
**Check**:
1. Event Grid topic health
2. Webhook endpoint accessibility
3. Subscriber authentication

**Impact**:
- ⚠️ Real-time updates delayed
- ⚠️ Compliance events queued

#### Issue: Service Bus Queue Depth Growing
**Symptoms**: Messages not being processed  
**Check**:
1. Consumer service health (ai-control-plane)
2. Message lock duration
3. Dead-letter queue count

**Impact**:
- ⚠️ Orchestration commands delayed
- ⚠️ Workflow execution backlog

---

## Circular Dependency Analysis

### Analysis Results

**Status**: ✅ No circular dependencies detected

After comprehensive analysis of all runtime, API, and event-based dependencies across all 5 workspace projects, **no circular dependencies** exist in the current architecture.

### Dependency Flow Validation

```
Tier 0: Infrastructure (Azure Services)
  ↓
Tier 1: Core Platform
  ├─> ai-control-plane (foundational)
  └─> AISolution (foundational, parent of ai-control-plane)
  ↓
Tier 2: Services & Operations (Parallel)
  ├─> ai-control-plane-ui (depends on ai-control-plane)
  ├─> vmpatching (depends on ai-control-plane)
  └─> control-plane-docs-service (independent)
```

### Dependency Graph Analysis

| Project | Direct Dependencies | Indirect Dependencies | Risk Level |
|---------|---------------------|----------------------|------------|
| **ai-control-plane** | None | None | ✅ Low (foundational) |
| **AISolution** | None | None | ✅ Low (foundational) |
| **ai-control-plane-ui** | ai-control-plane | Azure AD, CDN | ✅ Low |
| **vmpatching** | ai-control-plane | Azure Automation | ✅ Low |
| **control-plane-docs-service** | ai-control-plane (optional) | Elasticsearch | ✅ Low |

### Event-Driven Communication

While no **direct circular dependencies** exist, there is **bidirectional event-based communication**:

```
ai-control-plane ──(events)──> AISolution
                               │
                               └──(events)──> ai-control-plane

ai-control-plane ──(events)──> vmpatching
                               │
                               └──(commands)──> ai-control-plane
```

**Why This is Safe**:
- Events are **asynchronous** and **loosely coupled**
- No synchronous request-response cycles between these services
- Event Grid provides natural decoupling and retry mechanisms
- Services can be deployed/restarted independently

### Potential Risk Scenarios

#### Scenario 1: Event Loop
**Risk**: Infinite event loop if ai-control-plane processes an event from AISolution and triggers a new event that causes AISolution to publish again.

**Mitigation**:
- ✅ Event deduplication using event IDs
- ✅ Event processing idempotency
- ✅ Maximum retry limits (3 attempts)
- ✅ Dead-letter queue for failed events

#### Scenario 2: Deployment Deadlock
**Risk**: Services waiting for each other during startup.

**Mitigation**:
- ✅ Health check retry with exponential backoff
- ✅ Graceful degradation when dependencies unavailable
- ✅ Clear deployment order documented (see Deployment Order section)

### Monitoring for Circular Dependencies

**Automated Checks**:
- Weekly dependency graph validation
- Event flow analysis (looking for loops)
- Deployment order validation

**Tools**:
```powershell
# Validate dependency graph from repos.json
.\scripts\validate-dependencies.ps1

# Expected output: "No circular dependencies detected"
```

---

## Breaking Change Policy

### Overview

This policy defines how breaking changes are managed across all workspace projects to ensure smooth upgrades and minimize disruption.

**Policy Version**: 1.0  
**Effective Date**: January 6, 2026  
**Review Cycle**: Quarterly

### Definition of Breaking Changes

A **breaking change** is any modification that requires consumers to update their code or configuration to maintain functionality. Examples include:

#### API Breaking Changes
- ❌ Removing or renaming API endpoints
- ❌ Removing or renaming request/response fields
- ❌ Changing field data types (e.g., string to number)
- ❌ Adding required request parameters
- ❌ Changing authentication mechanisms
- ❌ Modifying error response formats
- ❌ Changing URL structure or versioning scheme

#### Event Schema Breaking Changes
- ❌ Removing event types
- ❌ Removing required fields from event data
- ❌ Changing field data types
- ❌ Modifying event routing or subscription requirements

#### Runtime Dependency Breaking Changes
- ❌ Upgrading to incompatible runtime versions (e.g., .NET 8 → .NET 9)
- ❌ Removing support for older API versions
- ❌ Changing shared resource access patterns

### Non-Breaking Changes

The following are **NOT considered breaking changes**:
- ✅ Adding new optional API endpoints
- ✅ Adding new optional request parameters
- ✅ Adding new fields to response payloads
- ✅ Adding new event types
- ✅ Adding new optional fields to existing events
- ✅ Bug fixes that restore documented behavior
- ✅ Performance improvements
- ✅ Internal refactoring

### Change Classification

| Change Type | Version Bump | Notice Period | Support Duration |
|-------------|--------------|---------------|------------------|
| **Breaking** | Major (v1 → v2) | 6 months | 12 months for old version |
| **New Feature** | Minor (v1.1 → v1.2) | None required | N/A |
| **Bug Fix** | Patch (v1.1.0 → v1.1.1) | None required | N/A |

### Breaking Change Process

#### 1. Proposal Phase (T-6 months)
- Document breaking change in GitHub issue
- Include:
  - Rationale for the change
  - Impact analysis (which projects affected)
  - Migration path
  - Timeline
- Get approval from Architecture Team

#### 2. Announcement Phase (T-6 months)
- Announce in:
  - Release notes
  - Slack (#api-changes)
  - Email to all team leads
  - Documentation updates
- Publish migration guide

#### 3. Deprecation Phase (T-3 months)
- Add deprecation warnings:
  ```http
  HTTP/1.1 200 OK
  X-Deprecated: true
  X-Sunset: "2026-07-06T00:00:00Z"
  X-Deprecation-Notice: "This endpoint will be removed in v2.0. See migration guide."
  Link: <https://docs.aicontrolplane.cloud/migration/v2-0>; rel="migration-guide"
  ```
- Log deprecation warnings in Application Insights
- Update documentation with deprecation notices

#### 4. Migration Support Phase (T-1 month → Sunset)
- Provide migration assistance
- Monitor API usage to identify slow adopters
- Send targeted notifications to teams still using deprecated APIs

#### 5. Sunset Phase
- Remove deprecated functionality
- Release new major version
- Maintain old version in maintenance mode (bug fixes only) for 12 months

### API Versioning Strategy

#### URL-Based Versioning (Current)
```
/api/v1/policies  ← Version 1
/api/v2/policies  ← Version 2
```

**Rules**:
- Major version in URL (`v1`, `v2`)
- Minor versions are backward compatible (no URL change)
- Both versions run simultaneously during migration period

#### Version Support Matrix

| Version | Status | New Features | Bug Fixes | Security Patches |
|---------|--------|--------------|-----------|------------------|
| **Current** (v1.5) | ✅ Full Support | Yes | Yes | Yes |
| **Previous** (v1.4) | ⚠️ Maintenance | No | Yes | Yes |
| **Deprecated** (v1.0-v1.3) | ❌ Sunset | No | No | Critical Only |

### Migration Requirements

For any breaking change, the team must provide:

1. **Migration Guide** - Step-by-step instructions
2. **Code Examples** - Before/after code samples
3. **Testing Tools** - Scripts to validate migration
4. **Rollback Plan** - How to revert if needed
5. **Support Resources** - Slack channel, office hours

### Example Migration Timeline

**Scenario**: Upgrade Policy API from v1 to v2

```
January 2026:   v2.0 proposal and approval
February 2026:  Announce breaking changes
March 2026:     Release v2.0-beta for testing
April 2026:     Add deprecation warnings to v1.0
May 2026:       Release v2.0 stable, v1.0 in maintenance
June 2026:      Monitor adoption, provide migration support
July 2026:      Final migration deadline
August 2026:    v1.0 sunset (remove endpoints)
July 2027:      v1.0 fully end-of-life
```

### Breaking Change Checklist

Before releasing a breaking change:

- [ ] Architecture Team approval obtained
- [ ] Migration guide published
- [ ] 6-month notice provided
- [ ] Deprecation warnings implemented
- [ ] Both versions tested in parallel
- [ ] Monitoring dashboards updated
- [ ] Team training completed
- [ ] Support resources available
- [ ] Rollback plan documented
- [ ] Communication plan executed

### Emergency Breaking Changes

In rare cases (e.g., critical security vulnerabilities), breaking changes may be expedited:

1. **Security Team approval required**
2. **Minimum 48-hour notice** (vs. 6 months)
3. **Immediate deprecation** of insecure functionality
4. **Priority migration support** from all teams
5. **Post-mortem required** to prevent future occurrences

### Exceptions

Some changes may be exempt from this policy:
- Internal APIs (not used by other projects)
- Alpha/Beta features clearly marked as unstable
- Changes required by regulatory compliance
- Critical security fixes

All exceptions require **Architecture Team approval**.

---

## Runtime Dependency Version Constraints

### Detailed Version Requirements

This section specifies exact version constraints for all runtime dependencies to ensure compatibility and reproducibility.

#### .NET Projects

##### ai-control-plane
```xml
<!-- Runtime -->
<TargetFramework>net9.0</TargetFramework>
<RuntimeFrameworkVersion>9.0.0</RuntimeFrameworkVersion>

<!-- Azure SDK Dependencies -->
<PackageReference Include="Microsoft.Data.SqlClient" Version="5.1.5" />
<PackageReference Include="Azure.Identity" Version="1.10.4" />
<PackageReference Include="Azure.Security.KeyVault.Secrets" Version="4.5.0" />
<PackageReference Include="Azure.Messaging.EventGrid" Version="4.20.0" />
<PackageReference Include="Azure.Messaging.ServiceBus" Version="7.17.0" />
<PackageReference Include="Microsoft.ApplicationInsights.AspNetCore" Version="2.21.0" />

<!-- Framework Dependencies -->
<PackageReference Include="Microsoft.AspNetCore.Authentication.JwtBearer" Version="9.0.0" />
<PackageReference Include="Microsoft.EntityFrameworkCore.SqlServer" Version="9.0.0" />
<PackageReference Include="Swashbuckle.AspNetCore" Version="6.5.0" />
```

**Compatibility**:
- Minimum .NET Runtime: `9.0.0`
- Maximum .NET Runtime: `9.x.x` (any 9.x version)
- **Not compatible** with .NET 8.0 or .NET 10.0 (when released)

##### AISolution
```xml
<!-- Runtime -->
<TargetFramework>net9.0</TargetFramework>

<!-- Azure SDK Dependencies -->
<PackageReference Include="Microsoft.Azure.Cosmos" Version="3.38.1" />
<PackageReference Include="Azure.AI.OpenAI" Version="1.0.0-beta.12" />
<PackageReference Include="Azure.Identity" Version="1.10.4" />
<PackageReference Include="Azure.Messaging.EventGrid" Version="4.20.0" />

<!-- ML Dependencies -->
<PackageReference Include="ML.NET" Version="3.0.1" />
```

**Compatibility**:
- Minimum .NET Runtime: `9.0.0`
- Azure OpenAI SDK: Beta version (stable 1.0 expected Q2 2026)

#### Node.js Projects

##### ai-control-plane-ui
```json
{
  "engines": {
    "node": ">=20.9.0 <21.0.0",
    "npm": ">=10.0.0"
  },
  "dependencies": {
    "react": "^18.2.0",
    "react-dom": "^18.2.0",
    "typescript": "^5.3.3",
    "@azure/msal-browser": "^3.7.1",
    "@azure/msal-react": "^2.0.10",
    "axios": "^1.6.5",
    "react-router-dom": "^6.21.1",
    "recharts": "^2.10.3",
    "@mui/material": "^5.15.3",
    "@mui/icons-material": "^5.15.3",
    "date-fns": "^3.0.6"
  },
  "devDependencies": {
    "vite": "^5.0.11",
    "@vitejs/plugin-react": "^4.2.1",
    "eslint": "^8.56.0",
    "@typescript-eslint/eslint-plugin": "^6.18.1",
    "prettier": "^3.1.1"
  }
}
```

**Compatibility**:
- **Required**: Node.js 20.x (LTS)
- **Not compatible**: Node.js 18.x, 21.x, 22.x
- React: 18.x required (no React 17 or 19 support)

#### Python Projects

##### vmpatching
```ini
# Python 3.11 required
python_requires = ">=3.11,<3.12"

[dependencies]
azure-identity==1.15.0
azure-mgmt-compute==30.5.0
azure-mgmt-automation==1.1.0
azure-storage-blob==12.19.0
requests==2.31.0
pyyaml==6.0.1
jinja2==3.1.3
click==8.1.7
python-dateutil==2.8.2
```

**Compatibility**:
- **Required**: Python 3.11.x only (not 3.10 or 3.12)
- **Not compatible**: Python 3.10.x or 3.12.x
- All Azure SDK versions pinned for stability

##### control-plane-docs-service
```ini
# Python 3.11 or 3.12
python_requires = ">=3.11,<3.13"

[dependencies]
fastapi==0.109.0
uvicorn[standard]==0.26.0
mkdocs-material==9.5.3
pydantic==2.5.3
azure-identity==1.15.0
azure-storage-blob==12.19.0
elasticsearch==8.11.1
python-multipart==0.0.6
aiofiles==23.2.1
```

**Compatibility**:
- **Compatible**: Python 3.11.x or 3.12.x
- Elasticsearch 8.x required (not compatible with 7.x)

#### PowerShell

##### vmpatching
```powershell
# Requires PowerShell 7.3 or higher
#Requires -Version 7.3

# Module Dependencies
@{
    "Az.Accounts" = "2.15.1"
    "Az.Compute" = "7.1.1"
    "Az.Automation" = "1.9.1"
    "Az.KeyVault" = "5.2.0"
    "Az.Storage" = "6.1.0"
}
```

**Compatibility**:
- **Required**: PowerShell 7.3+ (PowerShell Core)
- **Not compatible**: Windows PowerShell 5.1
- Az modules: v2.x minimum

### Azure Service API Versions

| Service | API Version | Stability | Upgrade Path |
|---------|-------------|-----------|--------------|
| **Event Grid** | `2023-12-15-preview` | Preview | Monitor for GA release |
| **Service Bus** | `2022-10-01-preview` | Preview | Monitor for GA release |
| **Cosmos DB** | `2023-11-15` | ✅ GA | Stable |
| **Azure SQL** | `2021-11-01` | ✅ GA | Stable |
| **Key Vault** | `7.4` | ✅ GA | Stable |
| **Storage** | `2023-01-03` | ✅ GA | Stable |

### Container Base Images

| Project | Base Image | Version | Update Frequency |
|---------|-----------|---------|------------------|
| **ai-control-plane** | `mcr.microsoft.com/dotnet/aspnet` | `9.0-alpine` | Monthly security updates |
| **AISolution** | `mcr.microsoft.com/dotnet/aspnet` | `9.0-alpine` | Monthly security updates |
| **ai-control-plane-ui** | `node` | `20-alpine` | Monthly security updates |
| **docs-service** | `python` | `3.11-slim` | Monthly security updates |

### Version Update Strategy

| Dependency Type | Update Frequency | Testing Required |
|----------------|------------------|------------------|
| **Security patches** | Immediate | Smoke tests |
| **Minor versions** | Monthly | Full regression |
| **Major versions** | Quarterly (or as needed) | Full regression + migration testing |
| **Preview APIs** | When stable GA released | Full integration testing |

---

## API Version Dependencies

### API Consumer Requirements

This table specifies which API versions each project requires:

| Consumer Project | Provider Project | API | Min Version | Max Version | Required | Fallback |
|-----------------|------------------|-----|-------------|-------------|----------|----------|
| **ai-control-plane-ui** | ai-control-plane | Policy API | v1.0 | v1.x | ✅ Yes | Cache |
| **ai-control-plane-ui** | ai-control-plane | Dashboard API | v1.0 | v1.x | ✅ Yes | Cache |
| **ai-control-plane-ui** | ai-control-plane | WebSocket | - | - | ⚠️ Optional | Polling |
| **AISolution** | ai-control-plane | Config API | v1.0 | v1.x | ⚠️ Optional | Defaults |
| **AISolution** | ai-control-plane | Event Grid | - | - | ✅ Yes | Queue |
| **vmpatching** | ai-control-plane | Orchestration API | v1.1 | v1.x | ✅ Yes | None |
| **vmpatching** | ai-control-plane | Config API | v1.0 | v1.x | ⚠️ Optional | Defaults |
| **docs-service** | ai-control-plane | Config API | v1.0 | v1.x | ❌ No | Independent |

### Event Schema Dependencies

| Event Type | Publisher | Subscribers | Schema Version | Breaking Changes |
|------------|-----------|-------------|----------------|------------------|
| **PolicyViolation** | ai-control-plane | All | v1.0 | None planned |
| **DeploymentCompleted** | ai-control-plane | All | v1.0 | None planned |
| **ComplianceAnalysisCompleted** | AISolution | ai-control-plane | v1.1 | v1.0 → v1.1 additive only |
| **PatchCompleted** | vmpatching | ai-control-plane | v1.0 | None planned |

### Version Constraint Enforcement

**Automated Checks**:
```yaml
# GitHub Actions check
- name: Validate API Version Constraints
  run: |
    # Check that consumers specify compatible API versions
    # Fail build if incompatible versions detected
    ./scripts/validate-api-versions.ps1
```

**Runtime Checks**:
```csharp
// API client version validation
public class PolicyApiClient
{
    private const string MinApiVersion = "1.0";
    private const string MaxApiVersion = "1.99";
    
    public PolicyApiClient(string baseUrl)
    {
        // Validate API version at runtime
        var serverVersion = GetServerVersion(baseUrl);
        if (!IsCompatible(serverVersion))
        {
            throw new VersionIncompatibleException(
                $"Server version {serverVersion} not compatible. " +
                $"Requires {MinApiVersion} - {MaxApiVersion}");
        }
    }
}
```

---

## See Also

- [API Contract Registry](../Reference/API-Contracts) - Detailed API specifications
- [Integration Patterns](Integration-Patterns) - Communication patterns
- [Version Compatibility](../Reference/Version-Compatibility) - Version matrix
- [Deployment Orchestration](../Operations/Runbooks/Deployment-Orchestration) - Deployment procedures
- [System Overview](System-Overview) - High-level architecture

---

**Last Updated**: January 6, 2026  
**Owner**: Architecture Team  
**Status**: ✅ BA-004 Compliant - Phase 3 Complete
