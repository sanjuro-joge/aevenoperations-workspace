# Multi-Cloud Strategy

**Navigation**: [Home](../Home) > [Overview](../Overview) > Multi-Cloud Strategy

## Overview

The AI Control Plane supports Azure, AWS, and GCP through a unified abstraction layer that provides consistent governance and orchestration across all cloud providers.

## Supported Cloud Providers

### Microsoft Azure (Primary)
- **Status**: Production-ready
- **Coverage**: Complete platform support
- **Services**: Container Apps, Key Vault, Monitor, Storage

### Amazon Web Services (AWS)
- **Status**: In development
- **Coverage**: Core services
- **Services**: ECS, Secrets Manager, CloudWatch, S3

### Google Cloud Platform (GCP)
- **Status**: Planned
- **Coverage**: Roadmap for 2026
- **Services**: Cloud Run, Secret Manager, Monitoring, Storage

## Cloud Abstraction Approach

### Provider-Agnostic APIs
All cloud operations are exposed through provider-agnostic APIs that abstract cloud-specific implementations.

### Unified Resource Model
Resources are defined using a common schema that maps to provider-specific implementations.

### Consistent Operations
Deploy, monitor, and manage resources using the same workflows regardless of cloud provider.

## Cross-Cloud Orchestration

### Multi-Cloud Deployments
Deploy applications across multiple cloud providers with consistent configuration and policies.

### Unified Monitoring
Single dashboard for monitoring resources across all cloud providers.

### Centralized Governance
Apply consistent governance policies across all clouds.

## Cost Optimization Strategy

### Cross-Cloud Cost Analysis
Compare costs across providers to identify optimization opportunities.

### Automatic Rightsizing
AI-powered recommendations for optimal resource sizing.

### Reserved Capacity Planning
Optimize reserved instance and savings plan purchases.

## See Also

- [Platform Vision](Platform-Vision) - Strategic objectives
- [Multi-Cloud Architecture](../Architecture/Multi-Cloud-Architecture) - Technical details
- [Cost Monitoring](../Operations/Monitoring-Dashboards/Cost-Monitoring) - Cost dashboard
- [Long-Term Vision](../Roadmap/Long-Term-Vision) - Future plans

---

**Last Updated**: December 16, 2025  
**Owner**: Platform Team
