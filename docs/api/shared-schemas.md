# Shared Data Models and Schemas

**Version**: 1.0.0  
**Last Updated**: January 6, 2026  
**Status**: Phase 2 Deliverable

## Overview

This document defines common data models and schemas shared across AI Control Plane APIs. Using shared schemas promotes consistency, reduces duplication, and simplifies client integration.

---

## Core Data Models

### Policy

Governance policy shared across `ai-control-plane` APIs.

```yaml
Policy:
  type: object
  required:
    - id
    - name
    - scope
    - status
  properties:
    id:
      type: string
      description: Unique policy identifier
      pattern: '^[a-z0-9-]+$'
      example: "security-tls-requirement"
    name:
      type: string
      maxLength: 200
      description: Human-readable policy name
      example: "Require TLS 1.3"
    description:
      type: string
      maxLength: 1000
      description: Policy description
    scope:
      type: string
      enum: [workspace, project, resource]
      description: Policy scope level
    status:
      type: string
      enum: [active, draft, archived]
      description: Policy status
    severity:
      type: string
      enum: [critical, high, medium, low]
      description: Violation severity
    rules:
      type: array
      items:
        $ref: '#/components/schemas/PolicyRule'
    createdAt:
      type: string
      format: date-time
    updatedAt:
      type: string
      format: date-time
    createdBy:
      type: string
    version:
      type: string
      pattern: '^\d+\.\d+\.\d+$'
      example: "1.0.0"
```

### PolicyRule

Individual policy rule definition.

```yaml
PolicyRule:
  type: object
  required:
    - condition
    - effect
  properties:
    condition:
      type: string
      description: Rule condition expression
      example: "resource.type == 'Microsoft.Web/sites' && resource.properties.tlsVersion < '1.3'"
    effect:
      type: string
      enum: [allow, deny, audit, enforce]
    parameters:
      type: object
      additionalProperties: true
```

### Resource

Cloud resource representation shared across multi-cloud APIs.

```yaml
Resource:
  type: object
  required:
    - id
    - type
    - cloudProvider
  properties:
    id:
      type: string
      description: Unique resource identifier (cloud provider specific)
      example: "/subscriptions/xxx/resourceGroups/rg-prod/providers/Microsoft.Compute/virtualMachines/vm-prod-001"
    name:
      type: string
      description: Resource name
    type:
      type: string
      description: Resource type
      example: "Microsoft.Compute/virtualMachines"
    cloudProvider:
      type: string
      enum: [azure, aws, gcp]
    region:
      type: string
      description: Cloud region
      example: "eastus"
    status:
      type: string
      enum: [active, provisioning, deprovisioning, failed, stopped]
    tags:
      type: object
      additionalProperties:
        type: string
      example:
        environment: "production"
        owner: "platform-team"
        cost-center: "engineering"
    metadata:
      type: object
      additionalProperties: true
    createdAt:
      type: string
      format: date-time
    updatedAt:
      type: string
      format: date-time
```

### Event (Base Event Schema)

Base schema for all Event Grid events following CloudEvents v1.0 specification.

```yaml
Event:
  type: object
  required:
    - eventType
    - subject
    - eventTime
    - id
    - data
    - dataVersion
  properties:
    eventType:
      type: string
      description: Event type identifier
      example: "Microsoft.ACP.PolicyViolation"
    subject:
      type: string
      description: Context path for the event
      example: "/policies/security-001/violations/12345"
    eventTime:
      type: string
      format: date-time
      description: Time event was generated (ISO 8601)
    id:
      type: string
      format: uuid
      description: Unique event identifier
    data:
      type: object
      description: Event-specific payload
    dataVersion:
      type: string
      description: Schema version of the data object
      pattern: '^\d+\.\d+$'
      example: "1.0"
    metadataVersion:
      type: string
      description: Schema version of the event metadata
      default: "1"
```

### Error

Standard error response format for all APIs.

```yaml
Error:
  type: object
  required:
    - code
    - message
  properties:
    code:
      type: string
      description: Machine-readable error code
      pattern: '^[A-Z_]+$'
      example: "POLICY_VIOLATION"
    message:
      type: string
      description: Human-readable error message
      example: "Policy violation detected"
    details:
      type: string
      description: Additional error details
    traceId:
      type: string
      description: Distributed trace ID for debugging
      pattern: '^[0-9]{2}-[a-f0-9]{32}-[a-f0-9]{16}-[0-9]{2}$'
      example: "00-1234567890abcdef1234567890abcdef-1234567890abcdef-01"
    target:
      type: string
      description: Error target (field, parameter, etc.)
    innerError:
      $ref: '#/components/schemas/InnerError'

InnerError:
  type: object
  properties:
    code:
      type: string
    message:
      type: string
    innerError:
      $ref: '#/components/schemas/InnerError'
```

### PaginatedResponse

Standard pagination wrapper for list responses.

```yaml
PaginatedResponse:
  type: object
  required:
    - items
    - page
    - pageSize
    - totalCount
  properties:
    items:
      type: array
      items:
        type: object
      description: Array of result items
    page:
      type: integer
      minimum: 1
      description: Current page number
    pageSize:
      type: integer
      minimum: 1
      maximum: 100
      description: Number of items per page
    totalCount:
      type: integer
      minimum: 0
      description: Total number of items across all pages
    nextLink:
      type: string
      format: uri
      description: Link to next page (if available)
    previousLink:
      type: string
      format: uri
      description: Link to previous page (if available)
```

### Metadata

Common metadata fields for resources.

```yaml
Metadata:
  type: object
  properties:
    createdAt:
      type: string
      format: date-time
      description: Resource creation timestamp
    updatedAt:
      type: string
      format: date-time
      description: Last update timestamp
    createdBy:
      type: string
      description: Creator user/service identifier
    updatedBy:
      type: string
      description: Last updater user/service identifier
    version:
      type: string
      description: Resource version
    etag:
      type: string
      description: Entity tag for optimistic concurrency
```

---

## Common Enumerations

### CloudProvider

```yaml
CloudProvider:
  type: string
  enum:
    - azure
    - aws
    - gcp
  description: Cloud provider identifier
```

### Environment

```yaml
Environment:
  type: string
  enum:
    - development
    - staging
    - production
  description: Environment identifier
```

### Severity

```yaml
Severity:
  type: string
  enum:
    - critical
    - high
    - medium
    - low
  description: Severity level for violations, alerts, etc.
```

### Status

Generic status for asynchronous operations.

```yaml
OperationStatus:
  type: string
  enum:
    - queued
    - running
    - completed
    - failed
    - cancelled
  description: Asynchronous operation status
```

### ComplianceStatus

```yaml
ComplianceStatus:
  type: string
  enum:
    - compliant
    - non-compliant
    - unknown
  description: Compliance status
```

---

## Shared Patterns

### Filter Pattern

Standard filter format for list operations.

```yaml
Filter:
  type: object
  required:
    - field
    - operator
    - value
  properties:
    field:
      type: string
      description: Field name to filter on
      example: "status"
    operator:
      type: string
      enum: [eq, ne, gt, gte, lt, lte, in, contains, startsWith, endsWith]
      description: Comparison operator
    value:
      oneOf:
        - type: string
        - type: number
        - type: boolean
        - type: array
          items: {}
      description: Filter value
```

### Sort Pattern

Standard sort format for list operations.

```yaml
Sort:
  type: object
  required:
    - field
  properties:
    field:
      type: string
      description: Field name to sort by
      example: "createdAt"
    order:
      type: string
      enum: [asc, desc]
      default: asc
      description: Sort order
```

---

## Data Validation Rules

### Common Constraints

| Field Type | Constraints | Example |
|------------|-------------|---------|
| **ID** | Pattern: `^[a-z0-9-]+$`, Length: 3-50 | `my-resource-id` |
| **Name** | Length: 3-200, No special chars except `-` and `_` | `My Resource Name` |
| **Email** | Format: RFC 5322 | `user@example.com` |
| **URL** | Format: RFC 3986 | `https://example.com/path` |
| **Version** | Semantic versioning: `major.minor.patch` | `1.0.0` |
| **Date-Time** | ISO 8601 format | `2026-01-06T10:30:00Z` |
| **UUID** | RFC 4122 format | `550e8400-e29b-41d4-a716-446655440000` |

### Required vs Optional

**Required fields** (must always be present):
- Resource identifiers (`id`, `type`)
- Timestamps (`createdAt`)
- Status fields (`status`)

**Optional fields** (may be omitted):
- Descriptions
- Metadata
- Tags
- Display names

---

## Schema Versioning

### Version Format

All schemas use semantic versioning: `MAJOR.MINOR.PATCH`

- **MAJOR**: Breaking changes (incompatible API changes)
- **MINOR**: New features (backward-compatible)
- **PATCH**: Bug fixes (backward-compatible)

### Compatibility Rules

**Backward Compatible Changes** (MINOR or PATCH):
- Adding new optional fields
- Adding new enum values (when fallback is defined)
- Relaxing validation constraints
- Adding new API endpoints

**Breaking Changes** (MAJOR):
- Removing fields
- Renaming fields
- Changing field types
- Adding required fields
- Removing enum values
- Tightening validation constraints

### Schema Evolution Example

```yaml
# Version 1.0.0 (Original)
Policy_v1:
  properties:
    id: string
    name: string
    status: string

# Version 1.1.0 (Added optional field - MINOR)
Policy_v1_1:
  properties:
    id: string
    name: string
    status: string
    description: string  # New optional field

# Version 2.0.0 (Changed status to enum - MAJOR)
Policy_v2:
  properties:
    id: string
    name: string
    status:
      enum: [active, draft, archived]  # Breaking change
    description: string
```

---

## Common HTTP Response Codes

| Code | Name | Usage |
|------|------|-------|
| 200 | OK | Successful GET, PUT, PATCH |
| 201 | Created | Successful POST (resource created) |
| 202 | Accepted | Async operation initiated |
| 204 | No Content | Successful DELETE |
| 400 | Bad Request | Invalid request parameters |
| 401 | Unauthorized | Missing or invalid authentication |
| 403 | Forbidden | Insufficient permissions |
| 404 | Not Found | Resource not found |
| 409 | Conflict | Resource conflict (e.g., duplicate) |
| 429 | Too Many Requests | Rate limit exceeded |
| 500 | Internal Server Error | Server error |
| 503 | Service Unavailable | Service temporarily unavailable |

---

## JSON Schema Examples

### Complete Policy Example

```json
{
  "id": "security-tls-requirement",
  "name": "Require TLS 1.3",
  "description": "All web applications must use TLS 1.3 or higher",
  "scope": "workspace",
  "status": "active",
  "severity": "high",
  "rules": [
    {
      "condition": "resource.type == 'Microsoft.Web/sites' && resource.properties.tlsVersion < '1.3'",
      "effect": "deny",
      "parameters": {
        "minTlsVersion": "1.3"
      }
    }
  ],
  "createdAt": "2026-01-01T00:00:00Z",
  "updatedAt": "2026-01-06T10:00:00Z",
  "createdBy": "admin@aevenoperation.com",
  "version": "1.0.0"
}
```

### Complete Event Example

```json
{
  "eventType": "Microsoft.ACP.PolicyViolation",
  "subject": "/policies/security-tls-requirement/violations/12345",
  "eventTime": "2026-01-06T10:30:00Z",
  "id": "550e8400-e29b-41d4-a716-446655440000",
  "data": {
    "policyId": "security-tls-requirement",
    "policyName": "Require TLS 1.3",
    "violationId": "12345",
    "resourceId": "/subscriptions/xxx/resourceGroups/rg-prod/providers/Microsoft.Web/sites/app1",
    "resourceType": "Microsoft.Web/sites",
    "severity": "high",
    "description": "Resource is using TLS 1.2 instead of required TLS 1.3",
    "detectedAt": "2026-01-06T10:30:00Z",
    "environment": "production"
  },
  "dataVersion": "1.0",
  "metadataVersion": "1"
}
```

### Complete Error Example

```json
{
  "code": "POLICY_VIOLATION",
  "message": "Policy violation detected: Resource does not meet security requirements",
  "details": "TLS version 1.2 is below required minimum of 1.3",
  "traceId": "00-1234567890abcdef1234567890abcdef-1234567890abcdef-01",
  "target": "resource.properties.tlsVersion",
  "innerError": {
    "code": "TLS_VERSION_TOO_LOW",
    "message": "TLS 1.3 or higher is required"
  }
}
```

---

## Schema Registry Location

All schemas are defined in:
- **OpenAPI Specs**: `/docs/api/*-api-v1.yaml` (components/schemas)
- **AsyncAPI Specs**: `/docs/api/*-events.asyncapi.yaml` (components/schemas)
- **This Document**: Central reference for shared schemas

---

## Validation Tools

### Recommended Validators

**OpenAPI**:
- Swagger Editor: https://editor.swagger.io/
- Stoplight Studio: https://stoplight.io/studio
- openapi-cli: `npm install -g @redocly/openapi-cli`

**AsyncAPI**:
- AsyncAPI Studio: https://studio.asyncapi.com/
- asyncapi-cli: `npm install -g @asyncapi/cli`

**JSON Schema**:
- ajv: `npm install ajv`
- jsonschema: `pip install jsonschema`

---

## References

- [OpenAPI 3.0 Specification](https://swagger.io/specification/)
- [AsyncAPI 2.6 Specification](https://www.asyncapi.com/docs/reference/specification/v2.6.0)
- [JSON Schema](https://json-schema.org/)
- [CloudEvents v1.0](https://cloudevents.io/)
- [Semantic Versioning](https://semver.org/)

---

**Document Owner**: Platform Engineering Team  
**Last Reviewed**: January 6, 2026  
**Next Review**: April 6, 2026
