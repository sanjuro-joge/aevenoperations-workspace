# API Reference

**Navigation**: [Home](../Home) > [Reference](../Reference) > API Reference

## Overview

Complete REST API documentation for the AI Control Plane platform. All APIs use JSON for request/response and require Azure AD authentication.

## Base URL

```
Production: https://api.aicontrolplane.cloud
Staging: https://api-stage.aicontrolplane.cloud
Development: https://api-dev.aicontrolplane.cloud
```

## Authentication

All API requests require an Azure AD bearer token.

### Obtaining a Token

```bash
# Using Azure CLI
az account get-access-token --resource https://api.aicontrolplane.cloud --query accessToken -o tsv

# Using PowerShell
(Get-AzAccessToken -ResourceUrl "https://api.aicontrolplane.cloud").Token
```

### Using the Token

```http
GET /api/v1/repositories
Authorization: Bearer {your-token}
```

## API Endpoints

### Repositories

#### List Repositories
```http
GET /api/v1/repositories
```

**Response**:
```json
{
  "repositories": [
    {
      "id": "ai-control-plane",
      "name": "AI Control Plane",
      "type": "core",
      "owner": "Platform Team",
      "status": "active"
    }
  ],
  "count": 5
}
```

#### Get Repository
```http
GET /api/v1/repositories/{id}
```

**Response**:
```json
{
  "id": "ai-control-plane",
  "name": "AI Control Plane",
  "type": "core",
  "owner": "Platform Team",
  "dependencies": [],
  "status": "active",
  "lastValidated": "2025-12-16T10:00:00Z"
}
```

### Policies

#### List Policies
```http
GET /api/v1/policies
```

#### Get Policy
```http
GET /api/v1/policies/{id}
```

#### Create Policy
```http
POST /api/v1/policies
Content-Type: application/json

{
  "name": "require-encryption",
  "description": "All data must be encrypted at rest",
  "rules": [...]
}
```

### Deployments

#### Trigger Deployment
```http
POST /api/v1/deployments
Content-Type: application/json

{
  "repositoryId": "ai-control-plane-ui",
  "environment": "dev",
  "version": "1.2.0"
}
```

**Response**:
```json
{
  "id": "deploy-123456",
  "status": "in_progress",
  "repositoryId": "ai-control-plane-ui",
  "environment": "dev",
  "version": "1.2.0",
  "startTime": "2025-12-16T12:00:00Z"
}
```

#### Get Deployment Status
```http
GET /api/v1/deployments/{id}
```

### Health Check

#### Platform Health
```http
GET /api/v1/health
```

**Response**:
```json
{
  "status": "healthy",
  "version": "1.4.0",
  "components": {
    "database": "healthy",
    "cache": "healthy",
    "queue": "healthy"
  }
}
```

### Metrics

#### Platform Metrics
```http
GET /api/v1/metrics
```

**Response**:
```json
{
  "timestamp": "2025-12-16T12:00:00Z",
  "repositories": 5,
  "activeDeployments": 2,
  "policyCompliance": 98.5,
  "uptime": 99.9
}
```

## Error Handling

### Error Response Format

```json
{
  "error": {
    "code": "VALIDATION_FAILED",
    "message": "Repository validation failed",
    "details": [
      {
        "field": "dependencies",
        "issue": "Missing required dependency"
      }
    ],
    "requestId": "req-123456"
  }
}
```

### HTTP Status Codes

| Code | Meaning | Description |
|------|---------|-------------|
| **200** | OK | Request successful |
| **201** | Created | Resource created |
| **400** | Bad Request | Invalid request |
| **401** | Unauthorized | Authentication required |
| **403** | Forbidden | Insufficient permissions |
| **404** | Not Found | Resource not found |
| **429** | Too Many Requests | Rate limit exceeded |
| **500** | Internal Server Error | Server error |

### Common Error Codes

| Code | Description | Resolution |
|------|-------------|------------|
| `VALIDATION_FAILED` | Input validation failed | Check request format |
| `AUTHENTICATION_REQUIRED` | Missing auth token | Provide bearer token |
| `INSUFFICIENT_PERMISSIONS` | Access denied | Request permissions |
| `RESOURCE_NOT_FOUND` | Resource doesn't exist | Verify resource ID |
| `RATE_LIMIT_EXCEEDED` | Too many requests | Wait and retry |

## Rate Limiting

### Rate Limits

| Tier | Requests/Hour | Burst |
|------|--------------|-------|
| **Free** | 1,000 | 100 |
| **Standard** | 10,000 | 500 |
| **Premium** | 100,000 | 2,000 |

### Rate Limit Headers

```http
X-RateLimit-Limit: 10000
X-RateLimit-Remaining: 9500
X-RateLimit-Reset: 1639656000
```

## Pagination

For list endpoints:

```http
GET /api/v1/repositories?page=2&pageSize=20
```

**Response includes**:
```json
{
  "data": [...],
  "pagination": {
    "page": 2,
    "pageSize": 20,
    "totalPages": 5,
    "totalCount": 100
  }
}
```

## Filtering and Sorting

```http
# Filter by type
GET /api/v1/repositories?type=core

# Sort by name
GET /api/v1/repositories?sort=name&order=asc

# Combined
GET /api/v1/repositories?type=core&sort=name&order=desc
```

## Versioning

- **Current**: v1 (stable)
- **Beta**: v2-beta (preview)
- **Deprecated**: v0 (sunset June 2026)

### Version Header

```http
GET /api/v1/repositories
API-Version: 2025-12-01
```

## SDK Examples

### .NET
```csharp
using AISolution.ControlPlane.Client;

var client = new ControlPlaneClient(
    endpoint: "https://api.aicontrolplane.cloud",
    credential: new DefaultAzureCredential()
);

var repositories = await client.Repositories.ListAsync();
```

### Python
```python
from aicontrolplane import ControlPlaneClient

client = ControlPlaneClient(
    endpoint="https://api.aicontrolplane.cloud"
)

repositories = client.repositories.list()
```

## See Also

- [CLI Tools](CLI-Tools) - Command-line interface
- [Configuration Schemas](Configuration-Schemas) - Schema reference
- [GitHub Actions](GitHub-Actions) - CI/CD integration
- [Getting Started](../Getting-Started/Quick-Start-Guide) - Setup guide

---

**Last Updated**: December 16, 2025  
**Owner**: Platform Team
