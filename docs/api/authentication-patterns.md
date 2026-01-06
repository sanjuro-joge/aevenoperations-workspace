# Authentication and Authorization Patterns

**Version**: 1.0.0  
**Last Updated**: January 6, 2026  
**Status**: Phase 2 Deliverable

## Overview

This document describes the authentication and authorization patterns used across all AI Control Plane APIs. All services implement Zero Trust security principles with defense-in-depth strategies.

---

## Authentication Methods

### 1. Azure Active Directory OAuth 2.0

**Primary authentication method** for all user-facing APIs and most service-to-service communication.

#### Authorization Code Flow (User Authentication)

Used by: `ai-control-plane-ui`, external client applications

```
User → Login Page → Azure AD → Authorization Code → Token Endpoint → Access Token
```

**Configuration**:
- **Authorization Endpoint**: `https://login.microsoftonline.com/{tenant}/oauth2/v2.0/authorize`
- **Token Endpoint**: `https://login.microsoftonline.com/{tenant}/oauth2/v2.0/token`
- **Token Lifetime**: 1 hour (configurable)
- **Refresh Token**: Enabled, 90-day lifetime

**Example Request**:
```http
GET https://login.microsoftonline.com/{tenant}/oauth2/v2.0/authorize?
  client_id={client_id}
  &response_type=code
  &redirect_uri={redirect_uri}
  &scope=api://ai-control-plane/Policy.Read api://ai-control-plane/Policy.Write
  &state={state}
```

#### Client Credentials Flow (Service-to-Service)

Used by: Backend services, automation workflows, CI/CD pipelines

```
Service → Token Endpoint (with client_id + client_secret OR certificate) → Access Token
```

**Configuration**:
- **Token Endpoint**: `https://login.microsoftonline.com/{tenant}/oauth2/v2.0/token`
- **Token Lifetime**: 1 hour
- **Credential Type**: Client certificate (preferred) or client secret

**Example Request**:
```http
POST https://login.microsoftonline.com/{tenant}/oauth2/v2.0/token
Content-Type: application/x-www-form-urlencoded

grant_type=client_credentials
&client_id={client_id}
&client_secret={client_secret}
&scope=api://ai-control-plane/.default
```

---

### 2. Azure Managed Identity

**Preferred method** for Azure service-to-service authentication (no secrets required).

Used by: `vmpatching`, `AISolution`, `ai-control-plane` internal services

#### System-Assigned Managed Identity

```
Service (with MI) → Azure AD → Access Token → Target Service
```

**Benefits**:
- No credential management
- Automatic credential rotation
- Auditable through Azure AD

**Example (using Azure SDK)**:
```csharp
// .NET
var credential = new DefaultAzureCredential();
var token = await credential.GetTokenAsync(
    new TokenRequestContext(new[] { "api://ai-control-plane/.default" })
);
```

**Example (REST API)**:
```bash
# Get token from Azure IMDS endpoint
curl 'http://169.254.169.254/metadata/identity/oauth2/token?api-version=2018-02-01&resource=https://vault.azure.net/' \
  -H Metadata:true
```

---

### 3. API Key Authentication

**Legacy method**, used only by `control-plane-docs-service` for backward compatibility.

**⚠️ Deprecation Notice**: Will be phased out by Q2 2026 in favor of Azure AD authentication.

**Configuration**:
- Header: `X-API-Key`
- Key Rotation: Every 90 days
- Stored in: Azure Key Vault

**Example Request**:
```http
GET /api/v1/documents
Host: docs.azurewebsites.net
X-API-Key: your-api-key-here
```

---

## Authorization Patterns

### Role-Based Access Control (RBAC)

All APIs implement Azure AD RBAC for fine-grained authorization.

#### Standard Roles

| Role | Scope | Permissions | APIs |
|------|-------|-------------|------|
| **Reader** | Read-only access | Get, List | All APIs |
| **Contributor** | Read + Write | Get, List, Create, Update | Most APIs |
| **Owner** | Full access | All operations including Delete | All APIs |
| **Operator** | Operational tasks | Execute workflows, manage deployments | Orchestration, VMPatching |

#### Custom API Scopes

Each API defines specific scopes for granular access control:

**ai-control-plane Policy API**:
- `api://ai-control-plane/Policy.Read`
- `api://ai-control-plane/Policy.Write`
- `api://ai-control-plane/Policy.Delete`

**AISolution Model Management API**:
- `api://aisolution/Model.Read`
- `api://aisolution/Model.Write`
- `api://aisolution/Model.Deploy`

**AISolution Inference API**:
- `api://aisolution/Inference.Execute`

**vmpatching APIs**:
- `api://vmpatching/SAP.Read`
- `api://vmpatching/SAP.Operate`
- `api://vmpatching/Patch.Read`
- `api://vmpatching/Runbook.Execute`

**control-plane-docs-service**:
- `api://docs/Documentation.Read`
- `api://docs/Analytics.Read`

---

## Token Validation

All APIs must validate tokens according to these requirements:

### JWT Token Validation Checklist

- [ ] **Signature Validation**: Verify token signature using Azure AD public keys
- [ ] **Issuer Validation**: Verify `iss` claim matches expected Azure AD tenant
- [ ] **Audience Validation**: Verify `aud` claim matches API identifier
- [ ] **Expiration Validation**: Verify `exp` claim is not expired
- [ ] **Not Before Validation**: Verify `nbf` claim if present
- [ ] **Scope Validation**: Verify required scope(s) in `scp` or `roles` claim

### Example Token Structure

```json
{
  "typ": "JWT",
  "alg": "RS256",
  "kid": "key-id"
}
.
{
  "aud": "api://ai-control-plane",
  "iss": "https://login.microsoftonline.com/{tenant}/v2.0",
  "iat": 1704539400,
  "nbf": 1704539400,
  "exp": 1704543000,
  "sub": "user-object-id",
  "scp": "Policy.Read Policy.Write",
  "roles": ["Contributor"],
  "oid": "user-object-id",
  "tid": "tenant-id"
}
```

---

## Event Grid Authentication

Event Grid topics use Azure AD authentication for publishers and webhook authentication for subscribers.

### Publisher Authentication

**Method**: Managed Identity or Azure AD Service Principal

```http
POST https://{topic}.eventgrid.azure.net/api/events
Authorization: Bearer {access_token}
Content-Type: application/json

[
  {
    "id": "event-id",
    "eventType": "Microsoft.ACP.PolicyViolation",
    "subject": "/policies/security-001",
    "data": { ... }
  }
]
```

### Subscriber Authentication (Webhooks)

**Method**: Webhook validation + Azure AD Bearer Token

1. **Validation Handshake**: Event Grid sends validation event
2. **Token Authentication**: Include Azure AD token in webhook requests
3. **IP Filtering**: Optional IP allowlist for additional security

---

## Service Bus Authentication

Service Bus queues use Azure AD authentication with Managed Identity or connection strings (production only).

### Managed Identity (Preferred)

```csharp
var client = new ServiceBusClient(
    "{namespace}.servicebus.windows.net",
    new DefaultAzureCredential()
);
```

### Required Azure RBAC Roles

- **Azure Service Bus Data Sender**: Publish messages
- **Azure Service Bus Data Receiver**: Consume messages

---

## Security Best Practices

### Token Management

1. **Never log tokens**: Redact tokens from logs and error messages
2. **Use HTTPS only**: Never transmit tokens over unencrypted connections
3. **Token caching**: Cache tokens until near expiration (e.g., 5 minutes before)
4. **Refresh tokens**: Implement refresh token rotation for long-lived sessions

### Credential Management

1. **Use Managed Identity** wherever possible (Azure services)
2. **Store secrets in Key Vault**: Never hardcode credentials
3. **Rotate credentials regularly**: 90-day maximum for secrets
4. **Use certificates over secrets**: Prefer certificate-based authentication
5. **Least privilege**: Grant minimum required permissions

### API Security Headers

All APIs must return appropriate security headers:

```http
Strict-Transport-Security: max-age=31536000; includeSubDomains
X-Content-Type-Options: nosniff
X-Frame-Options: DENY
X-XSS-Protection: 1; mode=block
Content-Security-Policy: default-src 'self'
```

---

## Rate Limiting

APIs implement rate limiting to prevent abuse:

| API | Rate Limit | Burst Allowance |
|-----|------------|-----------------|
| AISolution Inference API | 1000 req/hour | 50 req/minute |
| All other APIs | 10000 req/hour | 200 req/minute |

**Rate Limit Headers**:
```http
X-RateLimit-Limit: 1000
X-RateLimit-Remaining: 850
X-RateLimit-Reset: 1704543000
```

**Rate Limit Exceeded Response**:
```http
HTTP/1.1 429 Too Many Requests
Retry-After: 3600

{
  "code": "RATE_LIMIT_EXCEEDED",
  "message": "Rate limit of 1000 requests per hour exceeded",
  "traceId": "00-1234567890abcdef-1234567890abcdef-01"
}
```

---

## CORS Configuration

For browser-based applications (e.g., `ai-control-plane-ui`):

```json
{
  "allowedOrigins": [
    "https://app.aevenoperation.com",
    "https://staging-app.aevenoperation.com",
    "https://localhost:3000"
  ],
  "allowedMethods": ["GET", "POST", "PUT", "DELETE", "PATCH"],
  "allowedHeaders": ["Authorization", "Content-Type"],
  "exposedHeaders": ["X-RateLimit-Limit", "X-RateLimit-Remaining"],
  "maxAge": 3600,
  "allowCredentials": true
}
```

---

## Monitoring and Auditing

### Authentication Events to Log

- Successful authentication
- Failed authentication attempts
- Token validation failures
- Permission denied (403) responses
- Rate limit violations

### Log Format

```json
{
  "timestamp": "2026-01-06T10:30:00Z",
  "eventType": "Authentication",
  "result": "Success",
  "userId": "user@aevenoperation.com",
  "clientId": "app-client-id",
  "ipAddress": "10.0.1.100",
  "api": "policy-api",
  "endpoint": "/api/v1/policies",
  "traceId": "00-1234567890abcdef-1234567890abcdef-01"
}
```

---

## Migration Path from API Keys

For services currently using API keys:

### Phase 1: Dual Authentication (Current)
- Accept both API key and Azure AD token
- Log usage of each method

### Phase 2: Azure AD Preferred (Q1 2026)
- Issue deprecation warnings for API key usage
- Provide migration guide and support

### Phase 3: Azure AD Only (Q2 2026)
- Remove API key authentication
- Only accept Azure AD tokens

---

## Examples by Service

### ai-control-plane-ui (Frontend)

**Authentication**: MSAL.js library for Azure AD OAuth 2.0
**Flow**: Authorization Code Flow with PKCE

```typescript
import { PublicClientApplication } from "@azure/msal-browser";

const msalConfig = {
  auth: {
    clientId: "{client-id}",
    authority: "https://login.microsoftonline.com/{tenant}",
    redirectUri: "https://app.aevenoperation.com"
  }
};

const msalInstance = new PublicClientApplication(msalConfig);
const token = await msalInstance.acquireTokenSilent({
  scopes: ["api://ai-control-plane/Policy.Read"]
});
```

### vmpatching (Backend Service)

**Authentication**: Managed Identity
**Authorization**: Azure RBAC

```powershell
# PowerShell
$token = (Get-AzAccessToken -ResourceUrl "api://ai-control-plane").Token

Invoke-RestMethod -Uri "https://api.azurewebsites.net/api/v1/policies" `
  -Headers @{ Authorization = "Bearer $token" }
```

---

## Support and Troubleshooting

### Common Issues

**Issue**: "401 Unauthorized - Invalid token"
- **Cause**: Token expired or invalid signature
- **Solution**: Acquire new token, verify audience claim

**Issue**: "403 Forbidden - Insufficient permissions"
- **Cause**: Missing required scope or role
- **Solution**: Request appropriate permissions from admin

**Issue**: "429 Too Many Requests"
- **Cause**: Rate limit exceeded
- **Solution**: Implement exponential backoff, respect Retry-After header

---

## References

- [Azure AD OAuth 2.0 Documentation](https://docs.microsoft.com/en-us/azure/active-directory/develop/v2-oauth2-auth-code-flow)
- [Azure Managed Identity Documentation](https://docs.microsoft.com/en-us/azure/active-directory/managed-identities-azure-resources/)
- [JWT Token Validation](https://jwt.io/)
- [OWASP API Security Top 10](https://owasp.org/www-project-api-security/)

---

**Document Owner**: Platform Engineering Team  
**Last Reviewed**: January 6, 2026  
**Next Review**: April 6, 2026
