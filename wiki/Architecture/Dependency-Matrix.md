# Dependency Matrix

**Navigation**: [Home](Home) > [Architecture](Architecture) > Dependency Matrix

This page documents all dependencies between the 5 platform projects, including runtime dependencies, build/deployment dependencies, shared infrastructure, and version compatibility requirements.

---

## Overview

The AI Control Plane Workspace uses a tiered dependency model to minimize coupling while enabling effective collaboration between projects. Dependencies are explicitly managed in the central `repos.json` manifest.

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

## Runtime Dependencies

### ai-control-plane (Governance Engine)

**Direct Dependencies**: None (foundational service)

**Consumers (Projects that depend on this)**:
- **ai-control-plane-ui**: Requires ai-control-plane APIs for all dashboard data
- **vmpatching**: Reports status back to governance engine (optional)

**External Dependencies**:
- Azure AD (authentication)
- Azure Key Vault (secrets management)
- Azure Service Bus (event messaging)
- Azure SQL Database (policy storage)
- Application Insights (telemetry)

**Minimum Version Requirements**:
- .NET Runtime: 9.0.0+
- Azure SDK for .NET: 1.40.0+
- Entity Framework Core: 9.0.0+

---

### AISolution (AI/ML Platform)

**Direct Dependencies**: None (foundational service)

**Consumers**:
- **ai-control-plane**: Calls compliance scoring APIs
- **ai-control-plane-ui**: Calls analytics and metrics APIs

**External Dependencies**:
- Azure AD (authentication)
- Azure Key Vault (secrets management)
- Azure Cosmos DB (AI model data)
- Azure Machine Learning (model hosting)
- Application Insights (telemetry)

**Minimum Version Requirements**:
- .NET Runtime: 9.0.0+
- Azure ML SDK: 1.56.0+
- Cosmos DB SDK: 3.41.0+

---

### ai-control-plane-ui (Dashboard)

**Direct Dependencies**:
- **ai-control-plane** (v1.4.0+): Primary data source
  - Policy APIs
  - Governance events
  - Configuration endpoints

**Optional Dependencies**:
- **AISolution** (v2.0.0+): Analytics and metrics
  - Compliance scoring
  - AI-powered recommendations
- **control-plane-docs-service** (v1.0.0+): Documentation embedding
  - API documentation
  - Help content

**External Dependencies**:
- Azure AD (authentication)
- Azure Key Vault (configuration)
- Azure CDN (static asset delivery)
- Application Insights (telemetry)

**Minimum Version Requirements**:
- Node.js: 20.x LTS
- React: 18.2.0+
- TypeScript: 5.3.0+

**Breaking Change Impact**:
- If ai-control-plane upgrades to v2.0.0, UI requires code changes
- If AISolution changes compliance API schema, UI dashboards break

---

### vmpatching (SAP Automation & Operations)

**Direct Dependencies**: None (independent operations)

**Optional Dependencies**:
- **ai-control-plane** (v1.0.0+): Status reporting and orchestration
  - Reports patching status
  - Receives orchestration commands
  - Updates compliance state

**Informational Relationship**:
- **ai-control-plane**: Operational learnings inform governance policies

**External Dependencies**:
- Azure AD (authentication)
- Azure Key Vault (secrets)
- Azure Automation (runbook execution)
- Azure VMs (patching targets)
- Application Insights (telemetry)

**Minimum Version Requirements**:
- PowerShell: 7.4.0+
- Azure PowerShell: 11.0.0+
- Terraform: 1.6.0+

---

### control-plane-docs-service (Documentation Service)

**Direct Dependencies**: None (independent service)

**Consumers**:
- **ai-control-plane-ui**: Embeds documentation
- **ai-control-plane**: Syncs configuration documentation
- All projects: API documentation generation

**External Dependencies**:
- Azure AD (authentication)
- Azure Key Vault (configuration)
- Azure Blob Storage (document storage)
- Application Insights (telemetry)

**Minimum Version Requirements**:
- Python: 3.11+
- Pandoc: 3.1+
- WeasyPrint: 60.0+

---

## Build Dependencies

### Build Tool Requirements

| Project | Build Tool | Version | Build Time Dependencies |
|---------|-----------|---------|------------------------|
| **ai-control-plane** | dotnet | 9.0.0+ | MSBuild, NuGet packages |
| **AISolution** | dotnet | 9.0.0+ | MSBuild, NuGet packages, Azure ML SDK |
| **ai-control-plane-ui** | npm | 10.x+ | webpack, babel, typescript compiler |
| **vmpatching** | N/A | - | PowerShell modules, Terraform |
| **control-plane-docs-service** | pip | 23.x+ | Python packages, system libraries |

### Cross-Project Build Dependencies

**None** - All projects can be built independently. The workspace hub orchestrates builds but does not create build-time coupling.

### Build Artifact Dependencies

| Project | Produces | Consumed By | Format |
|---------|----------|-------------|--------|
| **ai-control-plane** | Docker image | Azure Container Apps | `acr.io/ai-control-plane:tag` |
| **AISolution** | Docker image | Azure Container Apps | `acr.io/aisolution:tag` |
| **ai-control-plane-ui** | Static assets + Docker image | Azure CDN, Container Apps | `acr.io/ai-control-plane-ui:tag` |
| **vmpatching** | PowerShell modules | Azure Automation | `.psm1` files |
| **control-plane-docs-service** | Docker image | Azure Container Apps | `acr.io/docs-service:tag` |

---

## Deployment Dependencies

### Deployment Order

Deployments must follow this order to maintain system consistency:

```mermaid
graph TD
    Start([Deployment Start]) --> Phase1
    
    Phase1[Phase 1: Infrastructure]
    Phase1 --> Infra1[Azure Resources]
    Phase1 --> Infra2[Network Infrastructure]
    Phase1 --> Infra3[Key Vault, Storage]
    
    Infra1 --> Phase2
    Infra2 --> Phase2
    Infra3 --> Phase2
    
    Phase2[Phase 2: Core Services - Parallel]
    Phase2 --> Core1[ai-control-plane]
    Phase2 --> Core2[AISolution]
    
    Core1 --> Health1{Health Check}
    Core2 --> Health2{Health Check}
    
    Health1 -->|Pass| Phase3
    Health2 -->|Pass| Phase3
    
    Health1 -->|Fail| Rollback1[Rollback Phase 2]
    Health2 -->|Fail| Rollback1
    
    Phase3[Phase 3: Service Layer - Parallel]
    Phase3 --> Svc1[ai-control-plane-ui]
    Phase3 --> Svc2[control-plane-docs-service]
    Phase3 --> Svc3[vmpatching]
    
    Svc1 --> Health3{Health Check}
    Svc2 --> Health4{Health Check}
    Svc3 --> Health5{Health Check}
    
    Health3 -->|Pass| Complete([Deployment Complete])
    Health4 -->|Pass| Complete
    Health5 -->|Pass| Complete
    
    Health3 -->|Fail| Rollback2[Rollback Phase 3]
    Health4 -->|Fail| Rollback2
    Health5 -->|Fail| Rollback2
    
    Rollback1 --> FailureReport[Report Failure]
    Rollback2 --> FailureReport
    FailureReport --> End([Deployment Failed])
    
    style Phase1 fill:#d3d3d3
    style Phase2 fill:#e1f5ff
    style Phase3 fill:#fff4e1
    style Complete fill:#90EE90
    style End fill:#FFB6C1
```

### Deployment Phase Details

#### Phase 1: Infrastructure (Sequential)
**Duration**: ~10-15 minutes

1. **Azure Resource Groups**
2. **Virtual Networks and Subnets**
3. **Azure Key Vault**
4. **Azure SQL Database / Cosmos DB**
5. **Azure Storage Accounts**
6. **Application Insights / Log Analytics**
7. **Azure Service Bus / Event Grid**

**Health Check**: Infrastructure resources provisioned and accessible

---

#### Phase 2: Core Services (Parallel)
**Duration**: ~5-10 minutes

Deploy in parallel (no interdependency at deploy time):
- **ai-control-plane**: Governance engine
- **AISolution**: AI/ML platform

**Health Check**:
- HTTP 200 from `/health` endpoint
- Database connections successful
- Key Vault access verified
- Service Bus connectivity confirmed

**Rollback Trigger**:
- Health check fails for any core service
- Deployment timeout (>15 minutes)
- Critical error in logs

---

#### Phase 3: Service Layer (Parallel)
**Duration**: ~5-8 minutes

Deploy in parallel:
- **ai-control-plane-ui**: Depends on ai-control-plane being healthy
- **control-plane-docs-service**: Independent
- **vmpatching**: Independent

**Health Check**:
- UI can connect to ai-control-plane APIs
- Documentation service responsive
- VM patching automation accessible

**Rollback Trigger**:
- Health check fails
- API integration tests fail
- Authentication failures

---

### Environment-Specific Deployment

| Environment | Deployment Strategy | Approval Required | Deployment Window |
|-------------|-------------------|-------------------|-------------------|
| **Development** | Direct deployment | No | Anytime |
| **Test** | Blue-green | No | Anytime |
| **Staging** | Blue-green | Team lead | Business hours |
| **Production** | Blue-green with canary | Change board | Maintenance window |

---

## Shared Infrastructure Components

### 1. Azure Key Vault

**Name Pattern**: `kv-aicp-{env}-{region}-001`

**Access Pattern**:
- All services use managed identities
- RBAC roles assigned per service
- Private endpoint in production

**Dependency Impact**:
- **Critical**: All services require Key Vault access at startup
- **Failure Mode**: Services fail to start without Key Vault access
- **Mitigation**: Retry logic with exponential backoff

**Secrets Stored**:
- Database connection strings
- API keys for external services
- Service-to-service authentication secrets
- Certificate references

---

### 2. Application Insights

**Name Pattern**: `appi-aicp-{env}-{region}-001`

**Access Pattern**:
- Instrumentation key injected at deployment
- All services send telemetry
- Correlation ID propagation across services

**Dependency Impact**:
- **Non-critical**: Services function without telemetry
- **Degraded**: Observability lost if Application Insights unavailable
- **Mitigation**: Local logging fallback

**Data Collected**:
- Request/response telemetry
- Exception tracking
- Performance metrics
- Custom events and metrics
- Distributed traces

---

### 3. Log Analytics Workspace

**Name Pattern**: `law-aicp-{env}-{region}-001`

**Access Pattern**:
- Diagnostic settings route logs
- KQL queries for analysis
- 90-day retention (compliance)

**Dependency Impact**:
- **Non-critical**: Services function without logging
- **Compliance Risk**: Audit requirements may not be met
- **Mitigation**: Ensure diagnostic settings configured

---

### 4. Azure Service Bus

**Name Pattern**: `sb-aicp-{env}-{region}-001`

**Topology**:
```
Service Bus Namespace
├── Topics
│   ├── policy-events
│   │   ├── Subscription: ai-control-plane-ui
│   │   └── Subscription: AISolution
│   ├── compliance-events
│   │   ├── Subscription: ai-control-plane
│   │   └── Subscription: ai-control-plane-ui
│   └── operations-events
│       ├── Subscription: ai-control-plane
│       └── Subscription: vmpatching
└── Queues
    ├── orchestration-commands
    └── webhook-callbacks
```

**Access Pattern**:
- Managed identities with "Send" and/or "Listen" roles
- At-least-once delivery semantics
- Dead letter queues for failed messages

**Dependency Impact**:
- **Critical for async operations**: Event-driven features depend on Service Bus
- **Graceful degradation**: Services can function without events (polling mode)
- **Mitigation**: Health checks monitor message backlog

---

### 5. Azure Container Registry

**Name Pattern**: `acr{orgname}{env}{region}001` (alphanumeric, no hyphens)

**Access Pattern**:
- Managed identities with "AcrPull" role
- Geo-replication for DR
- Vulnerability scanning enabled

**Images Stored**:
- `ai-control-plane:latest`, `ai-control-plane:v1.4.0`
- `aisolution:latest`, `aisolution:v2.1.0`
- `ai-control-plane-ui:latest`, `ai-control-plane-ui:v1.2.0`
- `control-plane-docs-service:latest`, `control-plane-docs-service:v1.1.0`

**Dependency Impact**:
- **Critical for deployment**: Cannot deploy without access to images
- **Failure Mode**: Deployment fails if image pull fails
- **Mitigation**: Multi-region replication, local caching

---

## Version Compatibility Matrix

### Current Production Versions (as of 2026-01-05)

| Project | Version | .NET | Node.js | Python | Azure SDK | Status |
|---------|---------|------|---------|--------|-----------|--------|
| **ai-control-plane** | v1.4.0 | 9.0.0 | - | - | 1.40.0 | ✅ Stable |
| **AISolution** | v2.1.0 | 9.0.0 | - | - | 1.40.0 | ✅ Stable |
| **ai-control-plane-ui** | v1.2.0 | - | 20.11.0 | - | - | ✅ Stable |
| **vmpatching** | v1.3.0 | - | - | - | PowerShell Az 11.0 | ✅ Stable |
| **control-plane-docs-service** | v1.1.0 | - | - | 3.11 | 1.40.0 (Python) | ✅ Stable |

---

### API Compatibility

| Client Project | Target Project | Min Required Version | Current Version | Compatible | Notes |
|----------------|----------------|---------------------|-----------------|------------|-------|
| **ai-control-plane-ui** | **ai-control-plane** | v1.4.0 | v1.4.0 | ✅ | Requires v1.4+ for new dashboard features |
| **ai-control-plane-ui** | **AISolution** | v2.0.0 | v2.1.0 | ✅ | Analytics APIs stable |
| **ai-control-plane-ui** | **control-plane-docs-service** | v1.0.0 | v1.1.0 | ✅ | Documentation embedding |
| **ai-control-plane** | **AISolution** | v2.0.0 | v2.1.0 | ✅ | Compliance scoring APIs |
| **ai-control-plane** | **vmpatching** | v1.0.0 | v1.3.0 | ✅ | Optional orchestration |
| **vmpatching** | **ai-control-plane** | v1.0.0 | v1.4.0 | ✅ | Status reporting |

---

### Runtime Framework Compatibility

#### .NET Runtime
- **Required**: .NET 9.0.0+
- **Projects**: ai-control-plane, AISolution
- **Breaking Changes**: None expected until .NET 10 (Nov 2026)

#### Node.js Runtime
- **Required**: Node.js 20.x LTS
- **Projects**: ai-control-plane-ui
- **Breaking Changes**: Node.js 22.x migration planned for Q2 2026

#### Python Runtime
- **Required**: Python 3.11+
- **Projects**: control-plane-docs-service
- **Breaking Changes**: Python 3.12 migration planned for Q3 2026

#### PowerShell
- **Required**: PowerShell 7.4.0+
- **Projects**: vmpatching
- **Breaking Changes**: None expected

---

### Azure SDK Compatibility

| SDK | Version | Used By | Compatibility Window |
|-----|---------|---------|---------------------|
| Azure SDK for .NET | 1.40.0+ | ai-control-plane, AISolution | 1.x series (stable) |
| Azure SDK for Python | 1.40.0+ | control-plane-docs-service | 1.x series (stable) |
| Azure PowerShell | 11.0.0+ | vmpatching | 11.x series (stable) |

---

## Dependency Change Management

### Process for Adding New Dependencies

1. **Proposal**: Create issue documenting new dependency and rationale
2. **Security Review**: Check for known vulnerabilities using `gh-advisory-database` tool
3. **License Review**: Verify license compatibility
4. **Version Selection**: Choose stable, supported version
5. **Testing**: Validate in development and test environments
6. **Documentation**: Update this matrix and project documentation
7. **Deployment**: Roll out to staging, then production

---

### Process for Updating Dependencies

1. **Impact Analysis**: Identify all consumers of the dependency
2. **Breaking Change Check**: Review changelog for breaking changes
3. **Compatibility Testing**: Test all dependent services
4. **Staged Rollout**: Update dev → test → staging → production
5. **Rollback Plan**: Document rollback procedure
6. **Monitoring**: Enhanced monitoring during rollout
7. **Documentation**: Update version matrix

---

### Process for Removing Dependencies

1. **Dependency Scan**: Identify all references to dependency
2. **Replacement Plan**: Document alternative approach
3. **Migration**: Update all consuming code
4. **Deprecation Notice**: Announce deprecation with timeline
5. **Grace Period**: Minimum 90 days before removal
6. **Removal**: Remove dependency from builds and deployments
7. **Verification**: Confirm no references remain

---

## Circular Dependency Prevention

The architecture explicitly prevents circular dependencies through tiered design:

### Allowed Dependency Directions
```
Tier 0 (Workspace Hub)
    ↓ (orchestrates)
Tier 1 (Core: ai-control-plane, AISolution)
    ↓ (provides services to)
Tier 2 (Services: UI, docs-service)
    ↓ (supports)
Tier 3 (Operations: vmpatching)
```

### Prohibited Patterns
- ❌ Tier 1 → Tier 2 (core services depending on UI)
- ❌ Tier 2 → Tier 0 (services depending on workspace hub)
- ❌ Any circular reference between same-tier projects

### Validation
- Automated checks in CI/CD pipeline
- `validate-repos.ps1` script checks dependency graph
- Build fails if circular dependency detected

---

## Monitoring Dependency Health

### Health Check Endpoints

All services expose health checks for dependency monitoring:

```http
GET /health
```

**Response**:
```json
{
  "status": "healthy",
  "version": "1.4.0",
  "dependencies": {
    "database": {
      "status": "healthy",
      "latency": "15ms"
    },
    "keyVault": {
      "status": "healthy",
      "latency": "45ms"
    },
    "serviceBus": {
      "status": "healthy",
      "queueDepth": 12
    },
    "externalAPIs": {
      "ai-control-plane": {
        "status": "healthy",
        "latency": "120ms",
        "version": "1.4.0"
      }
    }
  },
  "timestamp": "2026-01-05T18:56:11Z"
}
```

### Dependency Dashboard

The workspace hub maintains a real-time dependency health dashboard:
- **Green**: All dependencies healthy
- **Yellow**: Degraded performance (>500ms latency)
- **Red**: Dependency unavailable

---

## Disaster Recovery Dependencies

### Recovery Time Objective (RTO)

| Component | RTO | Dependencies |
|-----------|-----|--------------|
| **Infrastructure** | 4 hours | Azure region availability |
| **ai-control-plane** | 1 hour | Infrastructure + Key Vault + Database |
| **AISolution** | 1 hour | Infrastructure + Key Vault + Cosmos DB |
| **ai-control-plane-ui** | 30 minutes | CDN + ai-control-plane APIs |
| **vmpatching** | 2 hours | Infrastructure + Azure Automation |
| **control-plane-docs-service** | 1 hour | Infrastructure + Blob Storage |

### Recovery Point Objective (RPO)

| Data Store | RPO | Backup Strategy |
|------------|-----|-----------------|
| **Azure SQL Database** | 5 minutes | Geo-replicated with automatic failover |
| **Cosmos DB** | 5 minutes | Multi-region write with automatic failover |
| **Blob Storage** | 15 minutes | RA-GRS with read access from secondary |
| **Key Vault** | 0 (replicated) | Automatic replication across regions |

---

## See Also

- [Integration Overview](Architecture-Integration-Overview) - Cross-project integration patterns
- [API Contracts](Architecture-API-Contracts) - API specifications and versioning
- [System Overview](Architecture-System-Overview) - High-level architecture
- [Repository Ecosystem](Overview-Repository-Ecosystem) - Repository relationships

---

**Last Updated**: January 5, 2026  
**Section Owner**: Architecture Team & DevOps Team  
**Review Cycle**: Monthly  
**Related Epic**: [aevenoperation/ai-control-plane-workspace#7](https://github.com/aevenoperation/ai-control-plane-workspace/issues/7)
