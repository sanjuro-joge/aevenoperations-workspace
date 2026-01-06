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

## See Also

- [API Contract Registry](../Reference/API-Contracts) - Detailed API specifications
- [Integration Patterns](Integration-Patterns) - Communication patterns
- [Version Compatibility](../Reference/Version-Compatibility) - Version matrix
- [Deployment Orchestration](../Operations/Runbooks/Deployment-Orchestration) - Deployment procedures
- [System Overview](System-Overview) - High-level architecture

---

**Last Updated**: January 5, 2026  
**Owner**: Architecture Team  
**Status**: ✅ BA-004 Compliant
