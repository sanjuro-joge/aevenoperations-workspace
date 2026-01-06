# Integration Overview

**Navigation**: [Home](Home) > [Architecture](Architecture) > Integration Overview

This page provides a comprehensive overview of how the 5 platform projects integrate and communicate within the AI Control Plane Workspace ecosystem.

---

## System Context

The AI Control Plane Workspace consists of 5 interconnected projects that work together to deliver comprehensive governance, automation, and operations capabilities across multi-cloud environments.

### High-Level System Architecture

```mermaid
graph TB
    subgraph "External Systems"
        Azure[Azure Services]
        AWS[AWS Services]
        GCP[GCP Services]
        Users[Users/Operators]
    end
    
    subgraph "AI Control Plane Workspace"
        ACP[ai-control-plane<br/>Governance & Policy Engine]
        UI[ai-control-plane-ui<br/>Dashboard & UI]
        AIS[AISolution<br/>AI/ML Platform]
        VM[vmpatching<br/>SAP Automation & Operations]
        DOCS[control-plane-docs-service<br/>Documentation Service]
    end
    
    Users -->|Access| UI
    UI -->|REST API| ACP
    ACP -->|Policies| AIS
    ACP -->|Orchestration Commands| VM
    ACP -->|Config Sync| DOCS
    DOCS -->|API Docs| UI
    
    ACP -->|Deploy/Manage| Azure
    ACP -->|Deploy/Manage| AWS
    ACP -->|Deploy/Manage| GCP
    
    VM -->|Operations| Azure
    VM -->|Status Updates| ACP
    
    AIS -->|Compliance Events| ACP
    AIS -->|Metrics| UI
    
    style ACP fill:#e1f5ff
    style UI fill:#fff4e1
    style AIS fill:#f0e1ff
    style VM fill:#e1ffe1
    style DOCS fill:#ffe1e1
```

---

## Project Roles and Responsibilities

### 1. ai-control-plane (Core Governance Engine)
**Type**: Core Platform (Tier 1)  
**Purpose**: Central governance, policy enforcement, and multi-cloud orchestration

**Key Responsibilities**:
- AI-powered governance decisions
- Policy management and enforcement
- Multi-cloud resource orchestration
- Compliance monitoring and reporting
- Event-driven automation workflows

**Exposes**:
- REST APIs for policy management
- Event streams for governance actions
- Configuration endpoints

**Depends On**: None (foundational)

---

### 2. AISolution (AI/ML Platform)
**Type**: Foundation Platform (Tier 1)  
**Purpose**: Foundational AI architecture and intelligent decision-making

**Key Responsibilities**:
- AI/ML model implementation
- Intelligent automation algorithms
- Research and proof-of-concepts
- Pattern recognition for operations

**Exposes**:
- AI inference APIs
- Compliance scoring services
- Analytics endpoints

**Depends On**: None (foundational)

**Relationship**: "Father of information and process" - architectural foundation that informed ai-control-plane design

---

### 3. ai-control-plane-ui (Dashboard & Interface)
**Type**: Service (Tier 2)  
**Purpose**: User interface and visualization layer

**Key Responsibilities**:
- User dashboard and management interface
- Real-time monitoring visualizations
- Policy configuration UI
- Compliance reporting dashboards
- Alert management interface

**Exposes**:
- Web application (React/TypeScript)
- Public-facing dashboard APIs

**Depends On**:
- ai-control-plane (primary data source)
- AISolution (metrics and analytics)
- control-plane-docs-service (embedded documentation)

---

### 4. vmpatching (SAP Automation & Operations)
**Type**: Operations (Tier 3)  
**Purpose**: Infrastructure operations and VM patch management

**Key Responsibilities**:
- Automated VM patching workflows
- SAP system operations automation
- Infrastructure maintenance runbooks
- Operational pattern discovery

**Exposes**:
- Patching status APIs
- Operations metrics
- Runbook execution endpoints

**Depends On**: None (independent operations)

**Informs**: ai-control-plane (operational learnings feed governance policies)

---

### 5. control-plane-docs-service (Documentation Service)
**Type**: Service (Tier 2)  
**Purpose**: Documentation generation and API documentation

**Key Responsibilities**:
- Document format conversion (MD to PDF/DOCX)
- API documentation generation
- Runbook documentation management
- Documentation API service

**Exposes**:
- Document conversion REST APIs
- Documentation query endpoints
- Format transformation services

**Depends On**: None (independent service)

---

## Integration Patterns

### Pattern 1: Synchronous REST API Communication

**Used For**: Request-response interactions requiring immediate feedback

**Example**: UI → ai-control-plane policy queries

```mermaid
sequenceDiagram
    participant UI as ai-control-plane-ui
    participant ACP as ai-control-plane
    participant DB as Policy Database
    
    UI->>ACP: GET /api/v1/policies
    ACP->>DB: Query policies
    DB-->>ACP: Policy data
    ACP-->>UI: JSON response
    
    Note over UI,ACP: Synchronous HTTP/REST
```

**Characteristics**:
- OpenAPI/Swagger specifications
- Azure AD authentication (Bearer tokens)
- Rate limiting: 10,000 req/hour (standard tier)
- Response time target: <200ms (p95)

---

### Pattern 2: Asynchronous Event-Driven Communication

**Used For**: Loose coupling and real-time notifications

**Example**: ai-control-plane → AISolution compliance events

```mermaid
sequenceDiagram
    participant ACP as ai-control-plane
    participant EB as Event Hub/Service Bus
    participant AIS as AISolution
    
    ACP->>EB: Publish PolicyViolationEvent
    Note over EB: Event queued
    EB->>AIS: Deliver event
    AIS->>AIS: Process violation
    AIS->>EB: Publish ComplianceScoreUpdated
    EB->>ACP: Deliver event
    
    Note over ACP,AIS: Asynchronous messaging
```

**Characteristics**:
- Azure Service Bus or Event Grid
- Event schema versioning
- At-least-once delivery guarantee
- Dead letter queue for failures

---

### Pattern 3: Shared Resource Access

**Used For**: Common infrastructure and secrets management

**Example**: All projects → Azure Key Vault

```mermaid
graph LR
    ACP[ai-control-plane]
    UI[ai-control-plane-ui]
    AIS[AISolution]
    VM[vmpatching]
    DOCS[control-plane-docs-service]
    
    KV[Azure Key Vault<br/>Shared Secrets]
    AI[Application Insights<br/>Shared Telemetry]
    LA[Log Analytics<br/>Shared Logging]
    
    ACP -->|Managed Identity| KV
    UI -->|Managed Identity| KV
    AIS -->|Managed Identity| KV
    VM -->|Managed Identity| KV
    DOCS -->|Managed Identity| KV
    
    ACP --> AI
    UI --> AI
    AIS --> AI
    VM --> AI
    DOCS --> AI
    
    ACP --> LA
    UI --> LA
    AIS --> LA
    VM --> LA
    DOCS --> LA
    
    style KV fill:#ffd700
    style AI fill:#87ceeb
    style LA fill:#98fb98
```

**Characteristics**:
- Managed identities (no service principal secrets)
- RBAC-based access control
- Private endpoints in production
- Centralized monitoring and logging

---

### Pattern 4: Orchestration and Command Pattern

**Used For**: Coordinated multi-step operations

**Example**: ai-control-plane → vmpatching orchestration

```mermaid
sequenceDiagram
    participant ACP as ai-control-plane
    participant VM as vmpatching
    participant Azure as Azure VMs
    
    ACP->>VM: POST /api/patch-orchestration
    Note over VM: Validate request
    VM-->>ACP: 202 Accepted (Job ID)
    
    loop Patching Process
        VM->>Azure: Patch VM batch
        VM->>ACP: PUT /api/status/{jobId}
        Note over ACP: Track progress
    end
    
    VM->>ACP: PUT /api/status/{jobId} (Complete)
    ACP->>ACP: Update compliance state
```

**Characteristics**:
- Long-running operation support
- Status polling or webhooks
- Idempotent operations
- Rollback capabilities

---

## Project Interaction Matrix

This matrix shows the primary integration touchpoints between projects:

| From → To | ai-control-plane | ai-control-plane-ui | AISolution | vmpatching | control-plane-docs-service |
|-----------|------------------|---------------------|------------|------------|----------------------------|
| **ai-control-plane** | - | Events (policy changes)<br/>REST API (policy data) | Policy evaluation requests<br/>Compliance events | Orchestration commands<br/>Status webhooks | Configuration sync |
| **ai-control-plane-ui** | REST API queries<br/>Dashboard data | - | Metrics API<br/>Status queries | N/A | Embedded docs API<br/>Documentation links |
| **AISolution** | Compliance events<br/>Score updates | Metrics feed | - | N/A | API documentation |
| **vmpatching** | Status updates<br/>Metrics feed | N/A | N/A | - | Runbook documentation |
| **control-plane-docs-service** | Content sync | Documentation embed | API specs | Procedure docs | - |

**Integration Types**:
- **REST API**: Synchronous HTTP/HTTPS calls
- **Events**: Asynchronous messages via Service Bus/Event Grid
- **Status webhooks**: HTTP callbacks for status updates
- **Content sync**: Automated documentation synchronization
- **N/A**: No direct integration

---

## Cross-Project Authentication

All inter-project communication uses **Azure AD managed identities** with RBAC:

```mermaid
graph TB
    subgraph "Authentication Flow"
        Caller[Calling Service]
        AAD[Azure AD]
        Target[Target Service]
        
        Caller -->|1. Request token| AAD
        AAD -->|2. Verify managed identity| AAD
        AAD -->|3. Issue token| Caller
        Caller -->|4. API call + Bearer token| Target
        Target -->|5. Validate token| AAD
        AAD -->|6. Confirm| Target
        Target -->|7. Response| Caller
    end
    
    style AAD fill:#00a4ef
```

**Security Features**:
- No long-lived secrets (OIDC/Managed Identity)
- Token expiration: 1 hour
- Automatic token refresh
- Role-based access control (RBAC)
- Audit logging of all access

---

## Common Integration Scenarios

### Scenario 1: User Views Compliance Dashboard

```mermaid
sequenceDiagram
    participant User
    participant UI as ai-control-plane-ui
    participant ACP as ai-control-plane
    participant AIS as AISolution
    
    User->>UI: Access /dashboard/compliance
    UI->>ACP: GET /api/v1/policies/summary
    ACP-->>UI: Policy summary data
    
    UI->>AIS: GET /api/v1/compliance/scores
    AIS-->>UI: Compliance scores
    
    UI->>UI: Aggregate data
    UI-->>User: Render dashboard
    
    Note over User,AIS: Total time: ~500ms
```

---

### Scenario 2: Policy Violation Event Flow

```mermaid
sequenceDiagram
    participant Azure
    participant ACP as ai-control-plane
    participant AIS as AISolution
    participant UI as ai-control-plane-ui
    participant SB as Service Bus
    
    Azure->>ACP: Resource created event
    ACP->>ACP: Evaluate policies
    
    alt Policy Violation
        ACP->>SB: Publish PolicyViolationEvent
        SB->>AIS: Event delivered
        AIS->>AIS: Calculate impact score
        AIS->>SB: Publish ComplianceScoreUpdated
        SB->>ACP: Event delivered
        ACP->>SB: Publish AlertEvent
        SB->>UI: Event delivered
        UI->>UI: Update dashboard (real-time)
    end
```

---

### Scenario 3: Automated VM Patching Orchestration

```mermaid
sequenceDiagram
    participant ACP as ai-control-plane
    participant VM as vmpatching
    participant Azure
    participant SB as Service Bus
    
    Note over ACP: Scheduled patch window
    ACP->>VM: POST /api/v1/patch-orchestration
    VM-->>ACP: 202 Accepted (jobId: 12345)
    
    loop For each VM batch
        VM->>Azure: Patch VMs
        VM->>SB: Publish PatchProgressEvent
        SB->>ACP: Event delivered
        ACP->>ACP: Update tracking
    end
    
    VM->>SB: Publish PatchCompletedEvent
    SB->>ACP: Event delivered
    ACP->>ACP: Update compliance state
```

---

## Shared Infrastructure Components

All projects share common infrastructure for consistency and cost optimization:

### 1. Azure Key Vault
- **Purpose**: Centralized secrets management
- **Access**: Managed identities with RBAC
- **Contents**: API keys, connection strings, certificates
- **Naming**: `kv-aicp-{env}-{region}-001`

### 2. Application Insights
- **Purpose**: Unified telemetry and monitoring
- **Instrumentation**: All services send telemetry
- **Dashboards**: Cross-project correlation
- **Alerts**: Shared alert definitions

### 3. Log Analytics Workspace
- **Purpose**: Centralized logging and querying
- **Retention**: 90 days (compliance requirement)
- **Queries**: KQL for cross-project analysis
- **Integration**: Azure Monitor integration

### 4. Azure Service Bus / Event Grid
- **Purpose**: Asynchronous messaging backbone
- **Topics**: Policy events, compliance events, operations events
- **Subscriptions**: Per-project filtered subscriptions
- **Dead Letter**: Automatic handling of failed deliveries

### 5. Azure Container Registry
- **Purpose**: Container image repository
- **Images**: All Docker images for services
- **Security**: Vulnerability scanning enabled
- **Replication**: Multi-region for DR

---

## Network Architecture

### Production Network Topology

```mermaid
graph TB
    subgraph "Public Access"
        Users[Users]
        Internet[Internet]
    end
    
    subgraph "Azure - Production VNet"
        subgraph "Frontend Subnet"
            UI[ai-control-plane-ui<br/>Container Apps]
        end
        
        subgraph "Backend Subnet"
            ACP[ai-control-plane<br/>Container Apps]
            AIS[AISolution<br/>Container Apps]
            DOCS[control-plane-docs-service<br/>Container Apps]
        end
        
        subgraph "Operations Subnet"
            VM[vmpatching<br/>VMs/Functions]
        end
        
        subgraph "Data Subnet"
            DB[(Azure SQL<br/>Cosmos DB)]
        end
        
        subgraph "Management Subnet"
            PE[Private Endpoints]
            KV[Key Vault]
        end
    end
    
    Users -->|HTTPS| Internet
    Internet -->|Azure Front Door| UI
    UI -->|Private Link| ACP
    UI -->|Private Link| DOCS
    ACP -->|Private Link| AIS
    ACP -->|Private Link| VM
    ACP -->|Private Link| DB
    AIS -->|Private Link| DB
    
    ACP -.->|Private Endpoint| PE
    UI -.->|Private Endpoint| PE
    PE -.->|Private Link| KV
    
    style Users fill:#ffd700
    style UI fill:#fff4e1
    style ACP fill:#e1f5ff
    style AIS fill:#f0e1ff
    style VM fill:#e1ffe1
    style DOCS fill:#ffe1e1
    style DB fill:#d3d3d3
    style KV fill:#ffd700
```

**Network Security**:
- Private endpoints for all services in production
- Network Security Groups (NSGs) for subnet isolation
- Azure Firewall for outbound traffic control
- DDoS protection enabled

---

## Data Flow Patterns

### Pattern 1: Request/Response (Synchronous)

```
User → UI → ai-control-plane → Database → ai-control-plane → UI → User
```

**Latency**: ~200-500ms end-to-end  
**Use Cases**: Dashboard queries, policy lookups, configuration reads

---

### Pattern 2: Event-Driven (Asynchronous)

```
Source → Event Hub/Service Bus → Subscriber(s) → Processing → Feedback Event
```

**Latency**: ~1-5 seconds end-to-end  
**Use Cases**: Policy violations, compliance updates, operational events

---

### Pattern 3: Batch Processing

```
Scheduler → ai-control-plane → vmpatching → Azure VMs → Status Updates → ai-control-plane
```

**Duration**: Minutes to hours (depends on batch size)  
**Use Cases**: VM patching, compliance scans, resource audits

---

## Monitoring and Observability

### Cross-Project Correlation

All services emit structured logs with correlation IDs for distributed tracing:

```json
{
  "timestamp": "2026-01-05T18:56:11Z",
  "correlationId": "abc-123-def-456",
  "service": "ai-control-plane",
  "operation": "EvaluatePolicy",
  "duration": 145,
  "status": "success",
  "target": "AISolution",
  "targetOperation": "GetComplianceScore"
}
```

### Monitoring Dashboard Views

1. **System Health**: Overall platform health across all projects
2. **Performance**: Latency, throughput, error rates per service
3. **Integration Health**: API call success rates between services
4. **Compliance**: Real-time compliance scores and violations
5. **Operations**: VM patching status, automation runs

---

## API Contract Registry

Comprehensive API documentation for each project is maintained separately. See:
- [API Contracts](Architecture-API-Contracts) - Detailed API specifications
- [API Reference](Reference-API-Reference) - REST API documentation

---

## Troubleshooting Integration Issues

### Common Issues and Resolutions

| Issue | Symptoms | Resolution |
|-------|----------|------------|
| **Authentication Failure** | 401 Unauthorized errors | Verify managed identity has correct RBAC roles |
| **Network Timeout** | 504 Gateway Timeout | Check private endpoint configuration and NSG rules |
| **Event Not Delivered** | Missing expected events | Check Service Bus subscription filters and DLQ |
| **Rate Limiting** | 429 Too Many Requests | Implement exponential backoff, request quota increase |
| **Version Mismatch** | API contract errors | Verify API version compatibility in [Dependency Matrix](Architecture-Dependency-Matrix) |

---

## See Also

- [API Contracts](Architecture-API-Contracts) - Detailed API specifications and versioning
- [Dependency Matrix](Architecture-Dependency-Matrix) - Runtime and build dependencies
- [Component Model](Architecture-Component-Model) - Component architecture details
- [System Overview](Architecture-System-Overview) - High-level system architecture

---

**Last Updated**: January 5, 2026  
**Section Owner**: Architecture Team  
**Review Cycle**: Quarterly  
**Related Epic**: [aevenoperation/ai-control-plane-workspace#7](https://github.com/aevenoperation/ai-control-plane-workspace/issues/7)
