# Schema Registry and Versioning Strategy

**Version**: 1.0.0  
**Last Updated**: January 6, 2026  
**Status**: Phase 2 Deliverable

## Overview

This document defines the schema registry structure, versioning strategy, and validation rules for all AI Control Plane APIs. It ensures consistency, backward compatibility, and smooth evolution of API contracts.

---

## Schema Registry Structure

### Registry Organization

```
docs/api/
├── README.md                                    # Registry overview
├── api-inventory.json                           # Machine-readable inventory
├── API-INVENTORY-PHASE1.md                      # Phase 1 summary
│
├── OpenAPI Specifications (REST APIs)
├── policy-api-v1.yaml                          # ai-control-plane
├── orchestration-api-v1.yaml                   # ai-control-plane
├── dashboard-api-v1.yaml                       # ai-control-plane-ui
├── configuration-api-v1.yaml                   # ai-control-plane
├── governance-boards-api-v1.yaml               # ai-control-plane-ui
├── ai-model-api-v1.yaml                        # AISolution
├── inference-api-v1.yaml                       # AISolution
├── multicloud-resources-api-v1.yaml            # AISolution
├── sap-automation-api-v1.yaml                  # vmpatching
├── patch-status-api-v1.yaml                    # vmpatching
├── runbook-execution-api-v1.yaml               # vmpatching
├── docs-query-api-v1.yaml                      # control-plane-docs-service
├── search-api-v1.yaml                          # control-plane-docs-service
│
├── AsyncAPI Specifications (Events/Messages)
├── acp-governance-events.asyncapi.yaml         # Event Grid
├── aisolution-compliance-events.asyncapi.yaml  # Event Grid
├── vmpatching-status-events.asyncapi.yaml      # Event Grid
├── acp-orchestration-commands.asyncapi.yaml    # Service Bus
│
└── Documentation
    ├── authentication-patterns.md              # Auth/authz patterns
    ├── shared-schemas.md                       # Common data models
    └── schema-registry.md                      # This document
```

---

## Versioning Strategy

### Semantic Versioning

All APIs follow semantic versioning: **MAJOR.MINOR.PATCH**

**Format**: `vMAJOR.MINOR.PATCH`
- Example: `v1.0.0`, `v1.2.3`, `v2.0.0`

**Version Components**:
- **MAJOR**: Breaking changes requiring client updates
- **MINOR**: New features, backward-compatible
- **PATCH**: Bug fixes, backward-compatible

### Version Lifecycle

```
Draft → Alpha → Beta → Stable → Deprecated → Retired
```

| Stage | Stability | Support | Usage |
|-------|-----------|---------|-------|
| **Draft** | Unstable | None | Internal development only |
| **Alpha** | Unstable | Best effort | Early testing |
| **Beta** | Stable features | Full support | Pre-production testing |
| **Stable** | Fully stable | Full support + SLA | Production use |
| **Deprecated** | Stable | Maintenance only | Migration period (6 months) |
| **Retired** | N/A | None | No longer available |

---

## Breaking vs Non-Breaking Changes

### Breaking Changes (Require MAJOR Version Bump)

**API Structure**:
- Removing or renaming endpoints
- Changing HTTP methods
- Removing or renaming request/response fields
- Changing field data types
- Adding required fields without default values
- Removing enum values
- Changing authentication requirements

**Behavior**:
- Changing error codes
- Modifying default values
- Changing rate limits (more restrictive)
- Altering resource identifiers

**Example**:
```yaml
# Version 1.x (status is string)
status: string

# Version 2.0 (status is enum - BREAKING)
status:
  type: string
  enum: [active, draft, archived]
```

### Non-Breaking Changes (MINOR or PATCH Version Bump)

**MINOR (New Features)**:
- Adding new endpoints
- Adding optional fields
- Adding new enum values (with fallback)
- Relaxing validation constraints
- Adding new error codes (without removing old ones)

**PATCH (Bug Fixes)**:
- Fixing incorrect documentation
- Correcting response examples
- Fixing validation bugs
- Performance improvements

**Example**:
```yaml
# Version 1.0 (Original)
properties:
  id: string
  name: string

# Version 1.1 (Added optional field - NON-BREAKING)
properties:
  id: string
  name: string
  description: string  # New optional field
```

---

## URL Versioning

### REST API Versioning

**Format**: `/api/v{MAJOR}/resource`

**Examples**:
- `https://api.azurewebsites.net/api/v1/policies`
- `https://api.azurewebsites.net/api/v2/policies`

**Benefits**:
- Clear version in URL
- Easy to route and cache
- Simple for clients to understand

**Version Header Support** (optional):
```http
GET /api/policies
Accept: application/vnd.acp.v1+json
```

### Event Schema Versioning

Event schemas include version in `dataVersion` field:

```json
{
  "eventType": "Microsoft.ACP.PolicyViolation",
  "dataVersion": "1.0",
  "data": { ... }
}
```

**Version Evolution**:
- `1.0` → Original schema
- `1.1` → Added optional fields
- `2.0` → Breaking changes to data structure

---

## Deprecation Policy

### Deprecation Timeline

```
Announcement → 90 days → Deprecation Warning → 90 days → Retirement
```

**Total**: 180 days (6 months) from announcement to retirement

### Deprecation Process

**1. Announcement (T-180 days)**:
- Update API documentation with deprecation notice
- Add deprecation notice to README
- Communicate via email and Slack

**2. Warning Period (T-90 days)**:
- Add deprecation warnings to API responses
- Begin logging usage of deprecated features
- Provide migration guide

**Example Response Header**:
```http
Deprecation: @1735689600
Sunset: @1743552000
Link: </api/v2/policies>; rel="successor-version"
Warning: 299 - "API version 1.0 is deprecated. Please migrate to v2.0"
```

**3. Retirement (T-0)**:
- Remove deprecated endpoint
- Return 410 Gone for deprecated endpoints

**Example Response**:
```http
HTTP/1.1 410 Gone

{
  "code": "API_RETIRED",
  "message": "API version 1.0 has been retired. Please use v2.0",
  "successorVersion": "v2.0",
  "migrationGuide": "https://docs.aevenoperation.com/migration/v1-to-v2"
}
```

---

## Schema Validation Rules

### Validation Levels

**Level 1: Syntax Validation**
- Valid YAML/JSON format
- Conforms to OpenAPI 3.0 or AsyncAPI 2.6 specification

**Level 2: Schema Validation**
- All required fields present
- Correct data types
- Valid enum values
- Pattern matching for strings

**Level 3: Business Logic Validation**
- Cross-field validation
- Referential integrity
- Business rule compliance

**Level 4: Integration Validation**
- Backward compatibility checks
- Breaking change detection
- Consumer impact analysis

### Automated Validation

**Pre-commit Hooks**:
```bash
# Validate OpenAPI specs
openapi-cli lint docs/api/*-api-v1.yaml

# Validate AsyncAPI specs
asyncapi validate docs/api/*-events.asyncapi.yaml
```

**CI/CD Pipeline**:
```yaml
# .github/workflows/validate-specs.yml
name: Validate API Specifications

on: [push, pull_request]

jobs:
  validate:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Validate OpenAPI specs
        run: |
          npm install -g @redocly/openapi-cli
          openapi-cli lint docs/api/*-api-v1.yaml
      
      - name: Validate AsyncAPI specs
        run: |
          npm install -g @asyncapi/cli
          asyncapi validate docs/api/*-events.asyncapi.yaml
      
      - name: Check for breaking changes
        run: |
          openapi-cli diff \
            origin/main:docs/api/policy-api-v1.yaml \
            docs/api/policy-api-v1.yaml
```

---

## Compatibility Testing

### Backward Compatibility Tests

**Test Matrix**:
| Client Version | API v1.0 | API v1.1 | API v2.0 |
|----------------|----------|----------|----------|
| Client v1.0    | ✅ Pass  | ✅ Pass  | ❌ Fail  |
| Client v1.1    | ✅ Pass  | ✅ Pass  | ❌ Fail  |
| Client v2.0    | ❌ Fail  | ❌ Fail  | ✅ Pass  |

**Automated Testing**:
```bash
# Contract testing with Pact
pact-broker can-i-deploy \
  --pacticipant ai-control-plane-api \
  --version 1.1.0 \
  --to-environment production
```

---

## Schema Documentation Standards

### Required Documentation

Every API specification must include:

**1. API Metadata**:
- Title and description
- Version number
- Contact information
- License

**2. Server Configuration**:
- Development, staging, production URLs
- Protocol (HTTPS, AMQP, etc.)

**3. Security Schemes**:
- Authentication methods
- Required scopes/permissions

**4. Endpoints/Channels**:
- Complete path definitions
- HTTP methods
- Request/response schemas
- Examples

**5. Data Models**:
- All schema definitions
- Required vs optional fields
- Validation rules
- Examples

**6. Error Responses**:
- Standard error format
- Error codes
- Example error responses

### Documentation Template

```yaml
openapi: 3.0.0
info:
  title: [API Name]
  version: [MAJOR.MINOR.PATCH]
  description: |
    [Multi-line description]
    
    Features:
    - [Feature 1]
    - [Feature 2]
    
  contact:
    name: [Team Name]
    email: [team@aevenoperation.com]
  license:
    name: Proprietary
    url: https://aevenoperation.com/license

servers:
  - url: https://dev-[service].azurewebsites.net/api/v1
    description: Development environment
  # ... more servers

security:
  - AzureAD: []

tags:
  - name: [Category]
    description: [Category description]

paths:
  /resource:
    get:
      summary: [One-line summary]
      description: [Detailed description]
      operationId: [uniqueOperationId]
      tags: [Category]
      # ... parameters, responses, examples

components:
  securitySchemes:
    # ... security definitions
  
  schemas:
    # ... data model definitions
  
  responses:
    # ... reusable response definitions
```

---

## Change Management Process

### Proposing Schema Changes

**1. Create RFC (Request for Comments)**:
```markdown
# RFC: Add Optional Description Field to Policy API

## Motivation
Users have requested the ability to add detailed descriptions to policies.

## Proposed Changes
- Add optional `description` field to Policy schema
- Max length: 1000 characters
- Field type: string

## Impact Analysis
- Breaking: No (optional field)
- Version bump: MINOR (1.0 → 1.1)
- Client impact: None (optional field)

## Migration Plan
N/A (backward compatible)
```

**2. Review Process**:
- Technical review by API team
- Security review if authentication changes
- Stakeholder approval for breaking changes

**3. Implementation**:
- Update OpenAPI/AsyncAPI specification
- Update implementation
- Update documentation
- Add to changelog

**4. Communication**:
- Announce via email/Slack
- Update API changelog
- Add migration guide (if breaking)

### Changelog Format

**Location**: Each API spec directory should have `CHANGELOG.md`

```markdown
# Changelog

## [1.1.0] - 2026-01-06

### Added
- Optional `description` field to Policy schema
- New endpoint `/policies/{id}/validate`

### Changed
- Increased default page size from 20 to 50

### Fixed
- Fixed incorrect error code for duplicate policies

## [1.0.0] - 2026-01-01

### Added
- Initial release
- Policy CRUD operations
- Policy validation
```

---

## Monitoring and Analytics

### Schema Usage Metrics

Track the following metrics:

**API Version Usage**:
- Requests per version per day
- Unique clients per version
- Version adoption rate

**Deprecated API Usage**:
- Track usage of deprecated features
- Identify slow-migrating clients
- Alert on continued usage after sunset

**Error Metrics**:
- 400 Bad Request (validation failures)
- 410 Gone (retired APIs)
- Schema validation errors

### Dashboard Metrics

```
API Version Distribution
├── v1.0: 15% (deprecated)
├── v1.1: 30%
├── v2.0: 55% (current)

Deprecated API Usage
├── Total requests: 1,250/day
├── Unique clients: 8
├── Days until sunset: 45

Schema Validation Errors
├── Missing required fields: 42%
├── Invalid data types: 28%
├── Invalid enum values: 18%
├── Other: 12%
```

---

## Tools and Resources

### Recommended Tools

**Schema Editors**:
- [Swagger Editor](https://editor.swagger.io/) - OpenAPI editor
- [Stoplight Studio](https://stoplight.io/studio) - API design platform
- [AsyncAPI Studio](https://studio.asyncapi.com/) - AsyncAPI editor

**Validators**:
- `@redocly/openapi-cli` - OpenAPI linter and validator
- `@asyncapi/cli` - AsyncAPI validator
- `spectral` - Customizable API linter

**Documentation Generators**:
- [Redoc](https://redocly.com/redoc/) - OpenAPI documentation
- [AsyncAPI Generator](https://github.com/asyncapi/generator) - AsyncAPI docs

**Testing Tools**:
- [Postman](https://www.postman.com/) - API testing
- [Pact](https://pact.io/) - Contract testing
- [Dredd](https://dredd.org/) - API testing against specs

---

## Best Practices

### Schema Design

1. **Be Consistent**: Use shared schemas and naming conventions
2. **Be Explicit**: Document all fields, even obvious ones
3. **Provide Examples**: Include realistic examples for all schemas
4. **Use Constraints**: Define min/max, patterns, enums
5. **Version Everything**: Every schema should have a version

### Versioning

1. **Start with v1.0.0**: Begin with a stable version
2. **Document Changes**: Maintain detailed changelogs
3. **Communicate Early**: Announce changes well in advance
4. **Support Multiple Versions**: Allow gradual migration
5. **Retire Gracefully**: Follow deprecation timeline

### Documentation

1. **Write for Humans**: Clear, concise descriptions
2. **Include Examples**: Show real-world usage
3. **Link to Guides**: Reference migration guides
4. **Keep Updated**: Documentation matches implementation
5. **Automate**: Generate docs from specs

---

## References

- [OpenAPI Specification 3.0](https://swagger.io/specification/)
- [AsyncAPI Specification 2.6](https://www.asyncapi.com/docs/reference/specification/v2.6.0)
- [Semantic Versioning 2.0](https://semver.org/)
- [API Versioning Best Practices](https://www.vinaysahni.com/best-practices-for-a-pragmatic-restful-api#versioning)
- [JSON Schema](https://json-schema.org/)

---

**Document Owner**: Platform Engineering Team  
**Last Reviewed**: January 6, 2026  
**Next Review**: April 6, 2026
