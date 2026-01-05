# Repository Ecosystem

**Navigation**: [Home](../Home) > [Overview](../Overview) > Repository Ecosystem

This page explores the multi-repository architecture and how different components work together in a hub-spoke model.

---

## Overview

The AI Control Plane platform uses a **multi-repository architecture** to organize components, promote modularity, and enable independent development and deployment cycles. This architecture is based on a **hub-spoke model** where the central workspace acts as the orchestration hub.

---

## Repository Tiers

### Tier 0: Central Hub
**Purpose**: Orchestration and coordination

- **ai-control-plane-workspace** - Central workspace hub
  - Automation and orchestration scripts
  - Centralized documentation and wiki
  - Repository management and validation
  - CI/CD workflow coordination

### Tier 1: Core Platform
**Purpose**: Foundational governance and AI capabilities

- **ai-control-plane** - AI governance engine
  - Policy management and enforcement
  - Governance workflows
  - Core platform services
  
- **AISolution** - AI solution implementation
  - AI/ML models and algorithms
  - Intelligent decision-making
  - Automation intelligence

### Tier 2: Services
**Purpose**: User-facing and supporting services

- **ai-control-plane-ui** - Web interface and dashboards
  - User interface
  - Monitoring dashboards
  - Visualization and reporting
  
- **control-plane-docs-service** - Documentation services
  - Documentation generation
  - API documentation
  - Service documentation

### Tier 3: Operations
**Purpose**: Infrastructure operations and management

- **vmpatching** - VM patching and operations
  - Infrastructure operations
  - Patch management
  - System maintenance

---

## Hub-Spoke Model

### Central Workspace Hub

The **ai-control-plane-workspace** repository serves as the central hub that:

- **Orchestrates** multi-repository operations
- **Validates** repository configurations and dependencies
- **Synchronizes** documentation across repositories
- **Coordinates** deployments and releases
- **Manages** GitHub Actions workflows
- **Maintains** the single source of truth (`repos.json`)

### Managed Repository Spokes

Each managed repository is a spoke that:

- **Operates independently** with its own codebase
- **Follows** centralized standards and policies
- **Receives** automation from the central hub
- **Reports** status back to the hub
- **Participates** in orchestrated workflows

---

## Repository Manifest

The `repos.json` file in the central workspace defines all managed repositories:

```json
{
  "version": "1.0",
  "repositories": [
    {
      "id": "ai-control-plane",
      "name": "ai-control-plane",
      "type": "core",
      "owner": "Platform Team",
      "purpose": "Core governance engine",
      "dependencies": [],
      "automationEnabled": true
    }
  ]
}
```

---

## Communication Patterns

### Hub to Spoke
- Configuration synchronization
- Policy distribution
- Workflow orchestration
- Validation enforcement

### Spoke to Hub
- Status reporting
- Metrics collection
- Event notifications
- Dependency updates

### Spoke to Spoke
- API integrations
- Service dependencies
- Event-driven communication
- Shared resources

---

## Dependency Management

### Dependency Types

1. **Build Dependencies** - Required at build time
2. **Runtime Dependencies** - Required at runtime
3. **Deployment Dependencies** - Deployment order requirements
4. **Logical Dependencies** - Conceptual relationships

### Dependency Resolution

The central hub analyzes dependencies to:
- Determine deployment order
- Validate circular dependencies
- Ensure version compatibility
- Coordinate releases

---

## Benefits of Multi-Repository Architecture

### Modularity
- Clear boundaries between components
- Independent codebases
- Separate concerns
- Easier to understand and maintain

### Scalability
- Teams can work independently
- Parallel development
- Independent scaling
- Flexible deployment

### Flexibility
- Technology choice per repository
- Independent release cycles
- Gradual migrations
- Experimentation opportunities

### Governance
- Centralized policies
- Consistent automation
- Unified documentation
- Coordinated operations

---

## Best Practices

### Repository Organization
- Clear naming conventions
- Consistent directory structure
- Standard documentation
- Automated validation

### Dependency Management
- Explicit dependencies in `repos.json`
- Version pinning where needed
- Regular dependency updates
- Security scanning

### Communication
- Well-defined APIs
- Event-driven integration
- Service contracts
- Documentation

---

## See Also

- [Architecture Overview](../Architecture/System-Overview) - Technical architecture
- [Hub-Spoke Topology](../Architecture/Hub-Spoke-Topology) - Detailed topology
- [Component Model](../Architecture/Component-Model) - Component details
- [Contribution Guide](../Governance/Contribution-Guide) - How to contribute

---

**Last Updated**: January 5, 2026  
**Section Owner**: Platform Team  
**Review Cycle**: Quarterly
