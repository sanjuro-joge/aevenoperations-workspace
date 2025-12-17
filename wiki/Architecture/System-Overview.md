# System Overview

**Navigation**: [Home](../Home) > [Architecture](../Architecture) > System Overview

## Overview

The AI Control Plane is a multi-repository, multi-cloud governance and orchestration platform built on a hub-spoke architecture with centralized automation and documentation.

## High-Level Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                  AI Control Plane Platform                      │
│                                                                 │
│  ┌─────────────────────────────────────────────────────────┐  │
│  │         Central Workspace Hub                            │  │
│  │  • Automation & Orchestration                           │  │
│  │  • Documentation & Wiki                                 │  │
│  │  • Repository Management                                │  │
│  │  • CI/CD Workflows                                      │  │
│  └─────────────────────────────────────────────────────────┘  │
│              ↓           ↓           ↓           ↓             │
│     ┌─────────────┐ ┌──────────┐ ┌──────┐ ┌─────────────┐    │
│     │   Control   │ │    AI    │ │  UI  │ │    Docs     │    │
│     │    Plane    │ │ Solution │ │      │ │   Service   │    │
│     │  (Govern)   │ │  (Core)  │ │(Web) │ │(Service)    │    │
│     └─────────────┘ └──────────┘ └──────┘ └─────────────┘    │
│            ↓                                                    │
│     ┌─────────────┐                                            │
│     │     VM      │                                            │
│     │  Patching   │                                            │
│     │  (Ops)      │                                            │
│     └─────────────┘                                            │
└─────────────────────────────────────────────────────────────────┘
                    ↓           ↓           ↓
            ┌───────────┐ ┌─────────┐ ┌─────────┐
            │   Azure   │ │   AWS   │ │   GCP   │
            └───────────┘ └─────────┘ └─────────┘
```

## Core Components

### Central Workspace Hub
**Repository**: ai-control-plane-workspace  
**Purpose**: Orchestration and automation hub

**Responsibilities:**
- Multi-repository orchestration
- Centralized documentation
- Automation workflows
- Repository synchronization

### Control Plane (Governance)
**Repository**: ai-control-plane  
**Purpose**: AI governance engine

**Responsibilities:**
- Policy management and enforcement
- Compliance monitoring
- Governance decision-making
- Multi-cloud orchestration

### AI Solution (Core)
**Repository**: AISolution  
**Purpose**: AI solution implementation

**Responsibilities:**
- AI model implementation
- Solution architecture
- Deployment automation

### Services
**Repositories**: ai-control-plane-ui, control-plane-docs-service  
**Purpose**: User-facing and supporting services

**Responsibilities:**
- Web interface and dashboards
- Documentation services
- User experience

### Operations
**Repository**: vmpatching  
**Purpose**: Infrastructure operations

**Responsibilities:**
- VM patching automation
- Infrastructure management
- Operational procedures

## Technology Stack

### Backend
- .NET 9, C#, ASP.NET Core
- Entity Framework Core

### Frontend
- TypeScript, React
- Modern web standards

### Infrastructure
- Terraform, Pulumi
- Azure Container Apps
- GitHub Actions

### Automation
- PowerShell 7+
- Python, C#

## See Also

- [Component Model](Component-Model) - Detailed component breakdown
- [Hub-Spoke Topology](Hub-Spoke-Topology) - Architecture pattern
- [Multi-Cloud Architecture](Multi-Cloud-Architecture) - Cloud strategy
- [Security Architecture](Security-Architecture) - Security design

---

**Last Updated**: December 16, 2025  
**Owner**: Architecture Team
