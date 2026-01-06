# API Documentation Directory

This directory contains API documentation, contracts, and inventories for the AI Control Plane workspace projects.

## Directory Contents

### API Inventory (Phase 1 - BA-004)

- **[API-INVENTORY-PHASE1.md](API-INVENTORY-PHASE1.md)** - Comprehensive Phase 1 API inventory summary
  - Executive summary of all 23 APIs across 5 projects
  - Classification by type (REST, WebSocket, Events, Queues)
  - Documentation status and gaps analysis
  - Integration patterns and recommendations
  - Phase 2 priorities

- **[api-inventory.json](api-inventory.json)** - Machine-readable structured inventory
  - Complete API catalog in JSON format
  - Includes all endpoints, authentication, consumers
  - Event and queue definitions
  - Integration patterns and gaps
  - Suitable for automation and tooling

### OpenAPI Specifications

- **[policy-api-v1.yaml](policy-api-v1.yaml)** - Policy Management API (ai-control-plane)
- **[orchestration-api-v1.yaml](orchestration-api-v1.yaml)** - Orchestration API (ai-control-plane)
- **[dashboard-api-v1.yaml](dashboard-api-v1.yaml)** - Dashboard API (ai-control-plane-ui)

## Quick Start

### For Developers

1. **Browse API Inventory**: Start with [API-INVENTORY-PHASE1.md](API-INVENTORY-PHASE1.md) for a complete overview
2. **Find Specific API**: Use [api-inventory.json](api-inventory.json) for programmatic access
3. **Review OpenAPI Specs**: Check individual YAML files for detailed API contracts

### For Integration Engineers

1. Review the integration patterns section in [API-INVENTORY-PHASE1.md](API-INVENTORY-PHASE1.md)
2. Check authentication requirements in the inventory
3. Validate against OpenAPI specs where available

### For Project Managers

1. Check the summary statistics in [API-INVENTORY-PHASE1.md](API-INVENTORY-PHASE1.md)
2. Review gaps and recommendations for Phase 2 planning
3. Monitor progress against acceptance criteria

## Related Documentation

### Wiki Documentation
- **[API Contracts (Wiki)](../../wiki/Reference/API-Contracts.md)** - Detailed API contracts with examples
- **[Integration Patterns (Wiki)](../../wiki/Architecture/Integration-Patterns.md)** - Common integration patterns
- **[Dependency Matrix (Wiki)](../../wiki/Architecture/Dependency-Matrix.md)** - Runtime dependencies

### Architecture Documentation
- **[ARCHITECTURE.md](../ARCHITECTURE.md)** - System architecture overview
- **[REPOSITORY_GUIDELINES.md](../REPOSITORY_GUIDELINES.md)** - Repository coordination

## API Documentation Standards

All API documentation should follow these standards:

### OpenAPI Specifications (REST APIs)
- Use OpenAPI 3.0 format
- Include authentication requirements
- Document all request/response schemas
- Provide example requests and responses
- Specify error codes and responses

### Event Documentation (Event Grid/Service Bus)
- Document event types and schemas
- Include JSON schema validation
- Specify publishers and subscribers
- Provide example event payloads

### WebSocket Documentation
- Document connection protocols
- Specify authentication mechanisms
- Define message formats
- Include reconnection strategies

## Contributing

### Adding New API Documentation

1. Create OpenAPI spec in this directory (for REST APIs)
2. Update [api-inventory.json](api-inventory.json) with the new API
3. Document in [wiki/Reference/API-Contracts.md](../../wiki/Reference/API-Contracts.md)
4. Follow the established patterns and structure

### Updating Existing Documentation

1. Update the OpenAPI spec file
2. Update [api-inventory.json](api-inventory.json)
3. Update the wiki documentation
4. Increment version numbers appropriately

## API Versioning Policy

- **URL-based versioning**: `/api/v1/`, `/api/v2/`, etc.
- **Backward compatibility**: Maintain previous version for 12 months after new version release
- **Breaking changes**: Require new major version
- **Deprecation policy**: 6-month notice for version sunset

## API Inventory Statistics

Last updated: January 6, 2026

```
Total APIs:                22
├── REST APIs:             16 (72.7%)
├── WebSocket APIs:         1 (4.5%)
├── Event Grid Topics:      3 (13.6%)
└── Service Bus Queues:     2 (9.1%)

Documentation Status:
├── Fully documented:       8 (36.4%)
├── Partially documented:  14 (63.6%)
└── Missing:                0 (0%)

OpenAPI Specs:
├── Available:              3 (18.8%)
└── Missing:               13 (81.3%)
```

## Phase 2 Priorities

Based on Phase 1 findings, these are the priorities for Phase 2:

1. **High Priority**: Create 13 missing OpenAPI specifications
2. **Medium Priority**: Document complete event schemas
3. **Medium Priority**: Document rate limits for all APIs
4. **Low Priority**: Add health check endpoint details

See [API-INVENTORY-PHASE1.md](API-INVENTORY-PHASE1.md) for detailed Phase 2 recommendations.

## Support

For questions or issues:
- **General API Questions**: #api-support (Slack)
- **Documentation Issues**: [Create GitHub Issue](https://github.com/aevenoperation/ai-control-plane-workspace/issues)
- **Platform Team**: @platform-team

---

**Last Updated**: January 6, 2026  
**Maintained By**: Platform Engineering Team  
**Status**: Active
