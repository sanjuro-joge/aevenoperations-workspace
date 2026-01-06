# API Contract Registry

**Navigation**: [Home](../Home) > [Reference](../Reference) > API Contracts

## Overview

This document provides a comprehensive registry of all API contracts across the AI Control Plane workspace projects. It serves as the single source of truth for integration patterns, data flows, and dependencies between all 5 workspace projects.

**Purpose**: Satisfy Business Requirement BA-004 (Cross-Project Integration Transparency)

---

## 1. ai-control-plane (Core Platform)

### Overview
The core governance platform providing AI-powered policy enforcement, multi-cloud orchestration, and compliance monitoring.

**Type**: Core Platform  
**Technology Stack**: .NET 9, Azure SQL, Azure Key Vault  
**Authentication**: Azure AD OAuth 2.0 + RBAC (Managed Identity)

---

### 1.1 Policy Management API v1

**Base URL**: `https://{env}-acp.azurewebsites.net/api/v1/policies`  
**Authentication**: Azure AD OAuth 2.0 + RBAC  
**OpenAPI Spec**: [policy-api-v1.yaml](../../docs/api/policy-api-v1.yaml)  
**Status**: ✅ Stable  
**Consumers**: ai-control-plane-ui, AISolution, vmpatching

#### Endpoints

##### List Policies
```http
GET /api/v1/policies
Authorization: Bearer {azure-ad-token}
```

**Query Parameters**:
- `scope` (optional): Filter by scope (`workspace`, `project`, `resource`)
- `status` (optional): Filter by status (`active`, `draft`, `archived`)
- `page` (optional): Page number (default: 1)
- `pageSize` (optional): Items per page (default: 20, max: 100)

**Response** (200 OK):
```json
{
  "policies": [
    {
      "id": "pol-12345",
      "name": "require-encryption",
      "description": "All data must be encrypted at rest",
      "scope": "workspace",
      "status": "active",
      "rules": [...],
      "createdAt": "2025-12-01T10:00:00Z",
      "updatedAt": "2025-12-15T14:30:00Z",
      "version": "1.2.0"
    }
  ],
  "pagination": {
    "page": 1,
    "pageSize": 20,
    "totalPages": 3,
    "totalCount": 52
  }
}
```

##### Get Policy
```http
GET /api/v1/policies/{id}
Authorization: Bearer {azure-ad-token}
```

**Response** (200 OK):
```json
{
  "id": "pol-12345",
  "name": "require-encryption",
  "description": "All data must be encrypted at rest",
  "scope": "workspace",
  "status": "active",
  "rules": [
    {
      "id": "rule-001",
      "type": "compliance",
      "condition": "storage.encryption == 'AES256'",
      "action": "deny",
      "severity": "critical"
    }
  ],
  "metadata": {
    "compliance": ["GDPR", "DORA", "NIS2"],
    "tags": ["security", "encryption"]
  },
  "version": "1.2.0"
}
```

##### Create Policy
```http
POST /api/v1/policies
Authorization: Bearer {azure-ad-token}
Content-Type: application/json
```

**Request Body**:
```json
{
  "name": "require-private-endpoints",
  "description": "Production resources must use private endpoints",
  "scope": "project",
  "rules": [
    {
      "type": "networking",
      "condition": "resource.environment == 'production' && resource.publicAccess == true",
      "action": "deny",
      "severity": "high"
    }
  ]
}
```

**Response** (201 Created):
```json
{
  "id": "pol-67890",
  "name": "require-private-endpoints",
  "status": "active",
  "version": "1.0.0",
  "createdAt": "2026-01-05T19:15:00Z"
}
```

##### Update Policy
```http
PUT /api/v1/policies/{id}
Authorization: Bearer {azure-ad-token}
Content-Type: application/json
```

##### Delete Policy
```http
DELETE /api/v1/policies/{id}
Authorization: Bearer {azure-ad-token}
```

**Response** (204 No Content)

---

### 1.2 Orchestration API v1

**Base URL**: `https://{env}-acp.azurewebsites.net/api/v1/orchestration`  
**Authentication**: Azure AD OAuth 2.0 + RBAC  
**OpenAPI Spec**: [orchestration-api-v1.yaml](../../docs/api/orchestration-api-v1.yaml)  
**Status**: ✅ Stable  
**Consumers**: vmpatching, AISolution

#### Endpoints

##### Trigger Workflow
```http
POST /api/v1/orchestration/workflows
Authorization: Bearer {azure-ad-token}
Content-Type: application/json
```

**Request Body**:
```json
{
  "workflowType": "patch-deployment",
  "target": {
    "projectId": "vmpatching",
    "environment": "dev",
    "resources": ["vm-001", "vm-002"]
  },
  "parameters": {
    "maintenanceWindow": "2026-01-06T02:00:00Z",
    "rollbackOnFailure": true
  }
}
```

**Response** (202 Accepted):
```json
{
  "workflowId": "wf-abc123",
  "status": "queued",
  "estimatedDuration": "PT30M",
  "statusUrl": "/api/v1/orchestration/workflows/wf-abc123"
}
```

##### Get Workflow Status
```http
GET /api/v1/orchestration/workflows/{workflowId}
Authorization: Bearer {azure-ad-token}
```

**Response** (200 OK):
```json
{
  "workflowId": "wf-abc123",
  "status": "in_progress",
  "progress": 45,
  "startedAt": "2026-01-06T02:00:00Z",
  "steps": [
    {
      "name": "pre-validation",
      "status": "completed",
      "duration": "PT2M"
    },
    {
      "name": "patch-deployment",
      "status": "in_progress",
      "progress": 50
    }
  ]
}
```

##### Cancel Workflow
```http
DELETE /api/v1/orchestration/workflows/{workflowId}
Authorization: Bearer {azure-ad-token}
```

---

### 1.3 Configuration API v1

**Base URL**: `https://{env}-acp.azurewebsites.net/api/v1/config`  
**Authentication**: Azure AD OAuth 2.0 + RBAC  
**Status**: ✅ Stable  
**Consumers**: All projects (configuration management)

#### Endpoints

##### Get Configuration
```http
GET /api/v1/config/{projectId}
Authorization: Bearer {azure-ad-token}
```

**Response** (200 OK):
```json
{
  "projectId": "vmpatching",
  "environment": "production",
  "configuration": {
    "endpoints": {
      "orchestrator": "https://prod-acp.azurewebsites.net/api/v1/orchestration"
    },
    "features": {
      "autoPatching": true,
      "complianceMonitoring": true
    },
    "limits": {
      "maxConcurrentPatches": 10,
      "timeoutMinutes": 30
    }
  },
  "version": "2.1.0"
}
```

---

### 1.4 Event Grid Topics (Published)

**Topic Name**: `acp-governance-events`  
**Type**: Event Grid Custom Topic  
**Subscribers**: AISolution, vmpatching, ai-control-plane-ui

#### Event Types

##### Policy Violation Event
```json
{
  "eventType": "PolicyViolation",
  "subject": "/projects/vmpatching/resources/vm-001",
  "data": {
    "policyId": "pol-12345",
    "policyName": "require-encryption",
    "violationType": "compliance",
    "severity": "critical",
    "resourceId": "vm-001",
    "projectId": "vmpatching",
    "timestamp": "2026-01-05T19:20:00Z",
    "remediation": {
      "required": true,
      "deadline": "2026-01-06T19:20:00Z"
    }
  }
}
```

##### Deployment Completed Event
```json
{
  "eventType": "DeploymentCompleted",
  "subject": "/deployments/deploy-abc123",
  "data": {
    "deploymentId": "deploy-abc123",
    "projectId": "ai-control-plane-ui",
    "environment": "production",
    "status": "success",
    "version": "1.5.0",
    "duration": "PT15M",
    "timestamp": "2026-01-05T19:25:00Z"
  }
}
```

---

### 1.5 Service Bus Queues (Consumed)

**Queue Name**: `acp-orchestration-commands`  
**Type**: Azure Service Bus Queue  
**Publishers**: vmpatching, AISolution

#### Message Format

##### Orchestration Command
```json
{
  "messageType": "OrchestrationCommand",
  "commandId": "cmd-xyz789",
  "workflowType": "patch-deployment",
  "priority": "high",
  "target": {
    "projectId": "vmpatching",
    "environment": "production"
  },
  "parameters": {...},
  "timestamp": "2026-01-05T19:30:00Z"
}
```

---

## 2. ai-control-plane-ui (Dashboard)

### Overview
User interface providing governance dashboards, real-time monitoring, and policy management capabilities.

**Type**: Service (Frontend)  
**Technology Stack**: React, TypeScript, WebSockets  
**Authentication**: Azure AD OAuth 2.0 (MSAL.js)

---

### 2.1 Dashboard API v1

**Base URL**: `https://{env}-acp-ui.azurewebsites.net/api/v1/dashboard`  
**Authentication**: Azure AD OAuth 2.0  
**OpenAPI Spec**: [dashboard-api-v1.yaml](../../docs/api/dashboard-api-v1.yaml)  
**Status**: ✅ Stable  
**Consumers**: Frontend application, External monitoring tools

#### Endpoints

##### Get Dashboard Data
```http
GET /api/v1/dashboard/overview
Authorization: Bearer {azure-ad-token}
```

**Response** (200 OK):
```json
{
  "timestamp": "2026-01-05T19:35:00Z",
  "projects": {
    "total": 5,
    "healthy": 4,
    "degraded": 1,
    "critical": 0
  },
  "policies": {
    "total": 52,
    "active": 48,
    "violations": 3
  },
  "deployments": {
    "inProgress": 2,
    "completed24h": 15,
    "failed24h": 1
  },
  "compliance": {
    "score": 98.5,
    "trends": [
      {"date": "2026-01-01", "score": 97.2},
      {"date": "2026-01-05", "score": 98.5}
    ]
  }
}
```

---

### 2.2 Governance Boards API

The UI provides 8 specialized governance boards:

1. **Strategic Governance Board** - `/api/v1/boards/strategic`
2. **Operational Governance Board** - `/api/v1/boards/operational`
3. **Risk & Compliance Board** - `/api/v1/boards/risk-compliance`
4. **Resource Optimization Board** - `/api/v1/boards/resource-optimization`
5. **Security Posture Board** - `/api/v1/boards/security`
6. **Innovation & AI Board** - `/api/v1/boards/innovation`
7. **Financial Governance Board** - `/api/v1/boards/financial`
8. **Integration Health Board** - `/api/v1/boards/integration`

#### Get Board Data
```http
GET /api/v1/boards/{boardType}
Authorization: Bearer {azure-ad-token}
```

**Response** (200 OK):
```json
{
  "boardType": "risk-compliance",
  "timestamp": "2026-01-05T19:40:00Z",
  "metrics": [
    {
      "id": "compliance-score",
      "name": "Compliance Score",
      "value": 98.5,
      "trend": "up",
      "threshold": 95.0
    },
    {
      "id": "open-violations",
      "name": "Open Violations",
      "value": 3,
      "trend": "down",
      "severity": "medium"
    }
  ],
  "alerts": [...]
}
```

---

### 2.3 WebSocket Connections

**Endpoint**: `wss://{env}-acp-ui.azurewebsites.net/ws`  
**Protocol**: WebSocket  
**Authentication**: Azure AD OAuth 2.0 bearer token provided via WebSocket subprotocol (not in query string to prevent token exposure in logs)

#### Real-Time Updates

The WebSocket connection provides real-time updates for:
- Policy violations
- Deployment status changes
- Compliance score changes
- System health alerts

**Message Format**:
```json
{
  "type": "PolicyViolation",
  "timestamp": "2026-01-05T19:45:00Z",
  "data": {
    "policyId": "pol-12345",
    "severity": "critical",
    "resourceId": "vm-001"
  }
}
```

---

### 2.4 Authentication Flow

The UI uses **MSAL.js** for Azure AD authentication:

1. User navigates to UI
2. MSAL.js initiates OAuth 2.0 authorization code flow
3. User authenticates with Azure AD
4. Access token obtained (scopes: `api://acp-ui/.default`)
5. Token used for all API calls and WebSocket connections
6. Token refresh handled automatically by MSAL.js

**WebSocket Authentication**:
For WebSocket connections, the bearer token is passed via the WebSocket subprotocol mechanism (second parameter of `new WebSocket()`), not as a query parameter, to prevent token exposure in HTTP logs and monitoring systems.

```typescript
// Secure WebSocket authentication
const wsUrl = `wss://${config.apiBaseUrl}/ws`;
const ws = new WebSocket(wsUrl, ['bearer', accessToken]);
```

**Required Scopes**:
- `api://acp-ui/Dashboard.Read`
- `api://acp-ui/Policy.Read`
- `api://acp-ui/Policy.Write` (admin only)

---

## 3. AISolution (AI Platform)

### Overview
Multi-cloud AI solution platform providing model management, inference capabilities, and compliance event publishing.

**Type**: Core Platform  
**Technology Stack**: .NET 9, Cosmos DB, Azure OpenAI  
**Authentication**: Azure AD OAuth 2.0 + Managed Identity

---

### 3.1 AI Model Management API v1

**Base URL**: `https://{env}-aisolution.azurewebsites.net/api/v1/models`  
**Authentication**: Azure AD OAuth 2.0 + RBAC  
**Status**: ✅ Stable  
**Consumers**: ai-control-plane-ui, External ML pipelines

#### Endpoints

##### List Models
```http
GET /api/v1/models
Authorization: Bearer {azure-ad-token}
```

**Response** (200 OK):
```json
{
  "models": [
    {
      "id": "model-gpt4",
      "name": "GPT-4 Governance Assistant",
      "type": "language-model",
      "status": "deployed",
      "version": "2024-11-20",
      "endpoint": "https://prod-openai.openai.azure.com/",
      "capabilities": ["policy-generation", "compliance-analysis"],
      "metadata": {
        "deployedAt": "2025-12-01T10:00:00Z",
        "lastUsed": "2026-01-05T19:50:00Z"
      }
    }
  ]
}
```

##### Deploy Model
```http
POST /api/v1/models/{id}/deploy
Authorization: Bearer {azure-ad-token}
Content-Type: application/json
```

**Request Body**:
```json
{
  "environment": "production",
  "configuration": {
    "maxTokens": 4096,
    "temperature": 0.7
  }
}
```

---

### 3.2 Inference API v1

**Base URL**: `https://{env}-aisolution.azurewebsites.net/api/v1/inference`  
**Authentication**: Azure AD OAuth 2.0 + RBAC  
**Rate Limits**: 1000 requests/hour  
**Status**: ✅ Stable

#### Endpoints

##### Generate Completion
```http
POST /api/v1/inference/completions
Authorization: Bearer {azure-ad-token}
Content-Type: application/json
```

**Request Body**:
```json
{
  "modelId": "model-gpt4",
  "prompt": "Analyze this infrastructure configuration for compliance issues...",
  "parameters": {
    "maxTokens": 2048,
    "temperature": 0.5
  }
}
```

**Response** (200 OK):
```json
{
  "completionId": "comp-abc123",
  "result": "Analysis: 3 compliance issues identified...",
  "tokensUsed": 1024,
  "processingTime": "PT2.5S",
  "metadata": {
    "modelVersion": "2024-11-20",
    "timestamp": "2026-01-05T19:55:00Z"
  }
}
```

---

### 3.3 Compliance Event Publishing

**Topic Name**: `aisolution-compliance-events`  
**Type**: Event Grid Custom Topic  
**Subscribers**: ai-control-plane

#### Event Types

##### Compliance Analysis Completed
```json
{
  "eventType": "ComplianceAnalysisCompleted",
  "subject": "/analysis/comp-abc123",
  "data": {
    "analysisId": "comp-abc123",
    "resourceId": "vm-001",
    "projectId": "vmpatching",
    "findings": [
      {
        "type": "violation",
        "severity": "medium",
        "policyId": "pol-12345",
        "description": "Encryption not enabled"
      }
    ],
    "timestamp": "2026-01-05T20:00:00Z"
  }
}
```

---

### 3.4 Multi-Cloud Resource APIs

**Base URL**: `https://{env}-aisolution.azurewebsites.net/api/v1/resources`  
**Authentication**: Azure AD OAuth 2.0 + RBAC  
**Status**: ✅ Stable

#### Endpoints

##### List Cloud Resources
```http
GET /api/v1/resources?cloudProvider={azure|aws|gcp}
Authorization: Bearer {azure-ad-token}
```

**Response** (200 OK):
```json
{
  "resources": [
    {
      "id": "res-001",
      "type": "virtual-machine",
      "cloudProvider": "azure",
      "region": "westeurope",
      "status": "running",
      "metadata": {
        "projectId": "vmpatching",
        "environment": "production"
      }
    }
  ]
}
```

---

## 4. vmpatching (SAP Automation & Operations)

### Overview
VM patching automation and SAP infrastructure operations platform.

**Type**: Operations  
**Technology Stack**: PowerShell 7, Python, Azure Automation  
**Authentication**: Managed Identity

---

### 4.1 SAP Automation Orchestration API v1

**Base URL**: `https://{env}-vmpatching.azurewebsites.net/api/v1/sap`  
**Authentication**: Azure AD OAuth 2.0 + RBAC  
**Status**: ✅ Stable  
**Consumers**: ai-control-plane (orchestration integration)

#### Endpoints

##### Trigger SAP Maintenance
```http
POST /api/v1/sap/maintenance
Authorization: Bearer {azure-ad-token}
Content-Type: application/json
```

**Request Body**:
```json
{
  "maintenanceType": "patching",
  "targetSystems": ["SAP-PRD-001", "SAP-PRD-002"],
  "schedule": {
    "startTime": "2026-01-06T02:00:00Z",
    "maintenanceWindow": "PT4H"
  },
  "options": {
    "preBackup": true,
    "rollbackOnFailure": true,
    "notifyOnCompletion": true
  }
}
```

**Response** (202 Accepted):
```json
{
  "maintenanceId": "maint-xyz789",
  "status": "scheduled",
  "estimatedDuration": "PT4H",
  "statusUrl": "/api/v1/sap/maintenance/maint-xyz789"
}
```

---

### 4.2 Patch Status API v1

**Base URL**: `https://{env}-vmpatching.azurewebsites.net/api/v1/patches`  
**Authentication**: Azure AD OAuth 2.0 + RBAC  
**Status**: ✅ Stable

#### Endpoints

##### Get Patch Status
```http
GET /api/v1/patches/status?systemId={systemId}
Authorization: Bearer {azure-ad-token}
```

**Response** (200 OK):
```json
{
  "systemId": "SAP-PRD-001",
  "lastPatchDate": "2025-12-15T02:00:00Z",
  "nextPatchDate": "2026-01-15T02:00:00Z",
  "patchCompliance": {
    "score": 95.5,
    "missingPatches": 2,
    "criticalPatches": 0
  },
  "history": [
    {
      "patchId": "patch-001",
      "date": "2025-12-15T02:00:00Z",
      "status": "success",
      "duration": "PT2H30M"
    }
  ]
}
```

---

### 4.3 Runbook Execution API v1

**Base URL**: `https://{env}-vmpatching.azurewebsites.net/api/v1/runbooks`  
**Authentication**: Azure AD OAuth 2.0 + RBAC  
**Status**: ✅ Stable  
**Consumers**: ai-control-plane (orchestration)

#### Endpoints

##### Execute Runbook
```http
POST /api/v1/runbooks/execute
Authorization: Bearer {azure-ad-token}
Content-Type: application/json
```

**Request Body**:
```json
{
  "runbookName": "vm-health-check",
  "parameters": {
    "vmIds": ["vm-001", "vm-002"],
    "checks": ["disk", "memory", "network"]
  }
}
```

**Response** (202 Accepted):
```json
{
  "executionId": "exec-abc123",
  "status": "running",
  "statusUrl": "/api/v1/runbooks/executions/exec-abc123"
}
```

---

### 4.4 Integration with ai-control-plane

vmpatching integrates with ai-control-plane through:

1. **Orchestration Commands** - Subscribes to `acp-orchestration-commands` Service Bus queue
2. **Status Events** - Publishes to `vmpatching-status-events` Event Grid topic
3. **Configuration** - Retrieves settings via ai-control-plane Configuration API

---

## 5. control-plane-docs-service (Documentation Service)

### Overview
Documentation microservice providing document conversion, query, and content synchronization capabilities.

**Type**: Service (Backend)  
**Technology Stack**: Python 3.11, FastAPI, MkDocs Material  
**Authentication**: API Key + Azure AD OAuth 2.0

---

### 5.1 Documentation Query API v1

**Base URL**: `https://{env}-docs-service.azurewebsites.net/api/v1/docs`  
**Authentication**: API Key (Header: `X-API-Key`) or Azure AD OAuth 2.0  
**Status**: ✅ Stable  
**Consumers**: ai-control-plane-ui, External documentation consumers

#### Endpoints

##### Search Documentation
```http
GET /api/v1/docs/search?q={query}
X-API-Key: {api-key}
```

**Query Parameters**:
- `q` (required): Search query
- `project` (optional): Filter by project (`ai-control-plane`, `vmpatching`, etc.)
- `type` (optional): Filter by document type (`runbook`, `api-doc`, `guide`)
- `limit` (optional): Max results (default: 10, max: 50)

**Response** (200 OK):
```json
{
  "results": [
    {
      "id": "doc-001",
      "title": "API Contract Registry",
      "excerpt": "Comprehensive registry of all API contracts...",
      "url": "/wiki/Reference/API-Contracts",
      "project": "workspace",
      "type": "api-doc",
      "score": 0.95,
      "lastUpdated": "2026-01-05T20:05:00Z"
    }
  ],
  "totalResults": 15,
  "queryTime": "PT0.15S"
}
```

##### Get Document
```http
GET /api/v1/docs/{docId}
X-API-Key: {api-key}
```

**Response** (200 OK):
```json
{
  "id": "doc-001",
  "title": "API Contract Registry",
  "content": "# API Contract Registry\n\n...",
  "format": "markdown",
  "metadata": {
    "project": "workspace",
    "type": "api-doc",
    "owner": "Platform Team",
    "lastUpdated": "2026-01-05T20:05:00Z"
  }
}
```

---

### 5.2 Content Sync API v1

**Base URL**: `https://{env}-docs-service.azurewebsites.net/api/v1/sync`  
**Authentication**: API Key (Admin) or Azure AD OAuth 2.0  
**Status**: ✅ Stable  
**Consumers**: Automation workflows

#### Endpoints

##### Trigger Documentation Sync
```http
POST /api/v1/sync/trigger
X-API-Key: {admin-api-key}
Content-Type: application/json
```

**Request Body**:
```json
{
  "source": "github-wiki",
  "target": "mkdocs-site",
  "options": {
    "dryRun": false,
    "notifyOnCompletion": true
  }
}
```

**Response** (202 Accepted):
```json
{
  "syncId": "sync-abc123",
  "status": "in_progress",
  "statusUrl": "/api/v1/sync/status/sync-abc123"
}
```

---

### 5.3 Document Conversion API v1

**Base URL**: `https://{env}-docs-service.azurewebsites.net/api/v1/convert`  
**Authentication**: API Key or Azure AD OAuth 2.0  
**Status**: ✅ Stable

#### Endpoints

##### Convert Document
```http
POST /api/v1/convert
X-API-Key: {api-key}
Content-Type: multipart/form-data
```

**Request**:
- `file`: Source document (Markdown)
- `format`: Target format (`pdf`, `docx`, `html`)

**Response** (200 OK):
- Content-Type: `application/pdf` or `application/vnd.openxmlformats-officedocument.wordprocessingml.document`
- Body: Converted document

---

### 5.4 Search API v1

**Base URL**: `https://{env}-docs-service.azurewebsites.net/api/v1/search`  
**Authentication**: API Key or Azure AD OAuth 2.0  
**Status**: ✅ Stable  
**Search Engine**: Elasticsearch (Azure Search)

#### Endpoints

##### Advanced Search
```http
POST /api/v1/search/advanced
X-API-Key: {api-key}
Content-Type: application/json
```

**Request Body**:
```json
{
  "query": "API authentication patterns",
  "filters": {
    "projects": ["ai-control-plane", "AISolution"],
    "types": ["api-doc", "guide"],
    "dateRange": {
      "from": "2025-12-01",
      "to": "2026-01-05"
    }
  },
  "options": {
    "fuzzy": true,
    "limit": 20
  }
}
```

---

### 5.5 MkDocs Material Integration

The service integrates with MkDocs Material for static site generation:

**Build Trigger**:
```http
POST /api/v1/mkdocs/build
X-API-Key: {admin-api-key}
```

**Deployment**:
- Static site deployed to Azure Storage (CDN-backed)
- URL: `https://docs.aicontrolplane.cloud`

---

## Cross-Project Integration Summary

### API Dependency Map

```
ai-control-plane (Core)
  ↓ provides APIs to
  ├── ai-control-plane-ui (Dashboard API)
  ├── AISolution (Orchestration API)
  └── vmpatching (Orchestration API)

AISolution (AI Platform)
  ↓ publishes events to
  └── ai-control-plane (Compliance Events)

vmpatching (Operations)
  ↓ publishes events to
  └── ai-control-plane (Status Events)

control-plane-docs-service (Docs)
  ↓ provides documentation to
  └── All projects (Search & Query)
```

### Event Flow

```
vmpatching → Event Grid → ai-control-plane → WebSocket → ai-control-plane-ui
AISolution → Event Grid → ai-control-plane → Service Bus → vmpatching
```

### Authentication Flow

All projects use **Azure AD OAuth 2.0** with **Managed Identity** for service-to-service communication:

```
User/Service → Azure AD → Access Token → API Gateway → Service (RBAC check)
```

---

## Versioning Strategy

### API Versioning

- **Approach**: URL-based versioning (`/api/v1/`, `/api/v2/`)
- **Backward Compatibility**: Maintain v1 for 12 months after v2 release
- **Breaking Changes**: Require new major version
- **Deprecation Policy**: 6-month notice for version sunset

### Version Lifecycle

| Version | Status | Release Date | Sunset Date |
|---------|--------|--------------|-------------|
| v1.0 | ✅ Stable | 2025-06-01 | 2026-06-01 |
| v1.1 | ✅ Stable | 2025-12-01 | TBD |
| v2.0 | 🚧 Beta | 2026-03-01 (planned) | TBD |

---

## Error Handling Standards

All APIs follow consistent error response format:

```json
{
  "error": {
    "code": "VALIDATION_FAILED",
    "message": "Policy validation failed",
    "details": [
      {
        "field": "rules[0].condition",
        "issue": "Invalid expression syntax"
      }
    ],
    "requestId": "req-xyz789",
    "timestamp": "2026-01-05T20:10:00Z",
    "documentation": "https://docs.aicontrolplane.cloud/errors/VALIDATION_FAILED"
  }
}
```

### Common Error Codes

| Code | HTTP Status | Description |
|------|-------------|-------------|
| `AUTHENTICATION_REQUIRED` | 401 | Missing or invalid authentication |
| `INSUFFICIENT_PERMISSIONS` | 403 | Insufficient RBAC permissions |
| `RESOURCE_NOT_FOUND` | 404 | Requested resource not found |
| `VALIDATION_FAILED` | 400 | Request validation failed |
| `RATE_LIMIT_EXCEEDED` | 429 | API rate limit exceeded |
| `INTERNAL_ERROR` | 500 | Internal server error |

---

## Rate Limiting

### Default Limits

| Project | Tier | Requests/Hour | Burst |
|---------|------|---------------|-------|
| ai-control-plane | Standard | 10,000 | 500 |
| ai-control-plane-ui | Standard | 5,000 | 250 |
| AISolution | Standard | 1,000 | 100 |
| vmpatching | Standard | 5,000 | 250 |
| control-plane-docs-service | Standard | 10,000 | 500 |

### Rate Limit Headers

```http
X-RateLimit-Limit: 10000
X-RateLimit-Remaining: 9500
X-RateLimit-Reset: 1736106000
Retry-After: 3600
```

---

## Security Standards

### Authentication Methods

1. **Azure AD OAuth 2.0** - Primary authentication method
2. **Managed Identity** - Service-to-service authentication
3. **API Keys** - control-plane-docs-service only (legacy support)

### Required Security Headers

```http
Strict-Transport-Security: max-age=31536000; includeSubDomains
X-Content-Type-Options: nosniff
X-Frame-Options: DENY
Content-Security-Policy: default-src 'self'
```

### Encryption

- **In Transit**: TLS 1.3 required for all API endpoints
- **At Rest**: AES-256 encryption for all stored data
- **Key Management**: Azure Key Vault for all secrets

---

## Monitoring & Observability

### Application Insights Integration

All APIs send telemetry to Azure Application Insights:

- **Request tracking**: All HTTP requests logged
- **Dependency tracking**: External API calls tracked
- **Exception tracking**: All exceptions logged
- **Custom metrics**: Business KPIs tracked

### Health Check Endpoints

All services expose health check endpoints:

```http
GET /health
```

**Response** (200 OK):
```json
{
  "status": "healthy",
  "version": "1.5.0",
  "timestamp": "2026-01-05T20:15:00Z",
  "checks": {
    "database": "healthy",
    "cache": "healthy",
    "dependencies": "healthy"
  }
}
```

---

## Support & Contact

### API Owners

| Project | Owner | Contact |
|---------|-------|---------|
| ai-control-plane | Platform Engineering | @platform-team |
| ai-control-plane-ui | UI/UX Engineering | @frontend-team |
| AISolution | Cloud Architecture | @architecture-team |
| vmpatching | Operations Engineering | @operations-team |
| control-plane-docs-service | Documentation Team | @docs-team |

### Getting Help

- **Documentation**: [docs.aicontrolplane.cloud](https://docs.aicontrolplane.cloud)
- **Issues**: [GitHub Issues](https://github.com/aevenoperation/ai-control-plane-workspace/issues)
- **Slack**: #api-support

---

## See Also

- [Integration Patterns](../Architecture/Integration-Patterns) - Common integration patterns
- [Dependency Matrix](../Architecture/Dependency-Matrix) - Runtime dependencies
- [Version Compatibility](Version-Compatibility) - API version compatibility
- [Authentication Guide](../Getting-Started/Authentication) - Authentication setup
- [API Reference](API-Reference) - Legacy API documentation

---

**Last Updated**: January 5, 2026  
**Owner**: Platform Team  
**Status**: ✅ BA-004 Compliant
