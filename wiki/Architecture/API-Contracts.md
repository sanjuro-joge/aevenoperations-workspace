# API Contracts

**Navigation**: [Home](Home) > [Architecture](Architecture) > API Contracts

This page documents the API contracts exposed by each of the 5 platform projects, including versioning strategies, compatibility matrices, and integration examples.

---

## Overview

All APIs in the AI Control Plane ecosystem follow these principles:

- **OpenAPI 3.0 Specifications**: All REST APIs documented with OpenAPI/Swagger
- **Semantic Versioning**: Major.Minor.Patch version scheme
- **Authentication**: Azure AD Bearer tokens (managed identities)
- **Content Type**: JSON for request/response bodies
- **Rate Limiting**: Tier-based limits (10,000 req/hour standard)
- **Error Format**: Standardized error response structure

---

## API Inventory

### 1. ai-control-plane APIs

**Base URL**: `https://api-acp.aicontrolplane.cloud`  
**Current Version**: `v1.4.0`  
**API Version Header**: `API-Version: 2026-01-01`

#### Policy Management API

```http
# List all policies
GET /api/v1/policies
Authorization: Bearer {token}
```

**Response**:
```json
{
  "policies": [
    {
      "id": "pol-001",
      "name": "require-encryption",
      "description": "All data must be encrypted at rest",
      "status": "active",
      "severity": "high",
      "createdAt": "2025-12-01T00:00:00Z",
      "lastModified": "2026-01-01T00:00:00Z"
    }
  ],
  "count": 25,
  "pagination": {
    "page": 1,
    "pageSize": 20,
    "totalPages": 2
  }
}
```

#### Policy Evaluation API

```http
# Evaluate a resource against policies
POST /api/v1/policies/evaluate
Authorization: Bearer {token}
Content-Type: application/json

{
  "resourceId": "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.Storage/storageAccounts/{name}",
  "resourceType": "Microsoft.Storage/storageAccounts",
  "properties": {
    "encryption": {
      "enabled": true,
      "keySource": "Microsoft.Keyvault"
    }
  }
}
```

**Response**:
```json
{
  "evaluationId": "eval-12345",
  "compliant": true,
  "violations": [],
  "recommendations": [
    {
      "policyId": "pol-003",
      "message": "Consider enabling geo-redundant storage for disaster recovery"
    }
  ],
  "score": 95
}
```

#### Governance Events API

```http
# Get governance events stream
GET /api/v1/events?since=2026-01-01T00:00:00Z
Authorization: Bearer {token}
```

**Response**:
```json
{
  "events": [
    {
      "id": "evt-001",
      "type": "PolicyViolation",
      "timestamp": "2026-01-05T10:30:00Z",
      "resourceId": "/subscriptions/{sub}/resourceGroups/{rg}/...",
      "policyId": "pol-001",
      "severity": "high",
      "message": "Resource created without required tags"
    }
  ]
}
```

#### Orchestration API

```http
# Trigger orchestration workflow
POST /api/v1/orchestration/execute
Authorization: Bearer {token}
Content-Type: application/json

{
  "workflowType": "vm-patching",
  "targetProject": "vmpatching",
  "parameters": {
    "environment": "production",
    "batchSize": 10,
    "maintenanceWindow": "2026-01-06T02:00:00Z"
  }
}
```

**Response**:
```json
{
  "orchestrationId": "orch-789",
  "status": "initiated",
  "workflowType": "vm-patching",
  "startTime": "2026-01-05T18:56:11Z",
  "estimatedDuration": "120 minutes",
  "statusUrl": "/api/v1/orchestration/orch-789/status"
}
```

---

### 2. AISolution APIs

**Base URL**: `https://api-ais.aicontrolplane.cloud`  
**Current Version**: `v2.1.0`  
**API Version Header**: `API-Version: 2026-01-01`

#### Compliance Scoring API

```http
# Get compliance score for a resource
GET /api/v1/compliance/score?resourceId={id}
Authorization: Bearer {token}
```

**Response**:
```json
{
  "resourceId": "/subscriptions/{sub}/resourceGroups/{rg}/...",
  "overallScore": 87,
  "dimensions": {
    "security": 92,
    "reliability": 85,
    "performance": 90,
    "cost": 80
  },
  "trend": "improving",
  "lastEvaluated": "2026-01-05T18:45:00Z",
  "recommendations": [
    {
      "area": "cost",
      "suggestion": "Consider reserved instances for 15% savings",
      "impact": "medium"
    }
  ]
}
```

#### AI Inference API

```http
# Get AI-powered recommendations
POST /api/v1/inference/recommendations
Authorization: Bearer {token}
Content-Type: application/json

{
  "context": {
    "resourceType": "Microsoft.Compute/virtualMachines",
    "currentState": {
      "size": "Standard_D4s_v3",
      "utilizationCPU": 25,
      "utilizationMemory": 40
    }
  }
}
```

**Response**:
```json
{
  "inferenceId": "inf-456",
  "recommendations": [
    {
      "action": "resize",
      "targetSize": "Standard_D2s_v3",
      "reasoning": "CPU and memory utilization consistently below 50%",
      "expectedSavings": "$120/month",
      "confidence": 0.92
    }
  ],
  "model": "cost-optimization-v3",
  "modelVersion": "3.2.1"
}
```

#### Analytics API

```http
# Get aggregated analytics
GET /api/v1/analytics/summary?period=7d
Authorization: Bearer {token}
```

**Response**:
```json
{
  "period": {
    "start": "2025-12-29T00:00:00Z",
    "end": "2026-01-05T00:00:00Z"
  },
  "metrics": {
    "totalResources": 1250,
    "complianceRate": 94.5,
    "costOptimizationOpportunities": 45,
    "estimatedMonthlySavings": "$15,000"
  },
  "trends": {
    "complianceRate": "+2.3%",
    "resourceCount": "+3.8%",
    "costEfficiency": "+1.2%"
  }
}
```

---

### 3. ai-control-plane-ui APIs

**Base URL**: `https://ui.aicontrolplane.cloud`  
**Current Version**: `v1.2.0`  
**API Version Header**: `API-Version: 2026-01-01`

#### Dashboard Configuration API

```http
# Get user dashboard configuration
GET /api/v1/dashboard/config
Authorization: Bearer {token}
```

**Response**:
```json
{
  "userId": "user-123",
  "dashboards": [
    {
      "id": "dash-compliance",
      "name": "Compliance Overview",
      "layout": "grid",
      "widgets": [
        {
          "id": "widget-001",
          "type": "compliance-score",
          "position": {"x": 0, "y": 0, "w": 6, "h": 4},
          "dataSource": "ai-control-plane",
          "refreshInterval": 30
        },
        {
          "id": "widget-002",
          "type": "policy-violations",
          "position": {"x": 6, "y": 0, "w": 6, "h": 4},
          "dataSource": "ai-control-plane",
          "refreshInterval": 60
        }
      ]
    }
  ]
}
```

#### Real-time Metrics API (WebSocket)

```javascript
// WebSocket connection for real-time updates
const ws = new WebSocket('wss://ui.aicontrolplane.cloud/api/v1/realtime/metrics');

ws.onmessage = (event) => {
  const update = JSON.parse(event.data);
  console.log('Metric update:', update);
};

// Subscribe to specific metrics
ws.send(JSON.stringify({
  action: 'subscribe',
  topics: ['compliance-score', 'policy-violations', 'resource-changes']
}));
```

**Message Format**:
```json
{
  "topic": "compliance-score",
  "timestamp": "2026-01-05T18:56:11Z",
  "data": {
    "overallScore": 94.5,
    "change": "+0.3",
    "trendDirection": "up"
  }
}
```

#### User Preferences API

```http
# Update user preferences
PUT /api/v1/preferences
Authorization: Bearer {token}
Content-Type: application/json

{
  "theme": "dark",
  "defaultDashboard": "dash-compliance",
  "notifications": {
    "email": true,
    "push": false,
    "severityThreshold": "medium"
  }
}
```

---

### 4. vmpatching APIs

**Base URL**: `https://api-vm.aicontrolplane.cloud`  
**Current Version**: `v1.3.0`  
**API Version Header**: `API-Version: 2026-01-01`

#### Patch Orchestration API

```http
# Initiate patch orchestration
POST /api/v1/patch-orchestration
Authorization: Bearer {token}
Content-Type: application/json

{
  "environment": "production",
  "targetVMs": [
    "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.Compute/virtualMachines/vm-001",
    "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.Compute/virtualMachines/vm-002"
  ],
  "patchCategory": "security",
  "maintenanceWindow": {
    "start": "2026-01-06T02:00:00Z",
    "durationMinutes": 120
  },
  "options": {
    "rebootIfRequired": true,
    "maxConcurrency": 5,
    "rollbackOnFailure": true
  }
}
```

**Response**:
```json
{
  "jobId": "job-12345",
  "status": "queued",
  "targetCount": 2,
  "scheduledStart": "2026-01-06T02:00:00Z",
  "estimatedDuration": "45 minutes",
  "statusUrl": "/api/v1/jobs/job-12345"
}
```

#### Job Status API

```http
# Get patching job status
GET /api/v1/jobs/job-12345
Authorization: Bearer {token}
```

**Response**:
```json
{
  "jobId": "job-12345",
  "status": "in_progress",
  "startTime": "2026-01-06T02:00:00Z",
  "progress": {
    "total": 2,
    "completed": 1,
    "failed": 0,
    "inProgress": 1
  },
  "vms": [
    {
      "vmId": "/subscriptions/{sub}/.../vm-001",
      "status": "completed",
      "patchesInstalled": 15,
      "rebootRequired": true,
      "rebootStatus": "completed"
    },
    {
      "vmId": "/subscriptions/{sub}/.../vm-002",
      "status": "in_progress",
      "patchesInstalled": 8,
      "estimatedCompletion": "2026-01-06T02:25:00Z"
    }
  ]
}
```

#### Compliance Reporting API

```http
# Get patch compliance report
GET /api/v1/compliance/report?environment=production
Authorization: Bearer {token}
```

**Response**:
```json
{
  "environment": "production",
  "reportDate": "2026-01-05T18:56:11Z",
  "summary": {
    "totalVMs": 150,
    "compliant": 142,
    "nonCompliant": 8,
    "complianceRate": 94.7
  },
  "nonCompliantVMs": [
    {
      "vmId": "/subscriptions/{sub}/.../vm-099",
      "missingPatches": 5,
      "criticalPatches": 2,
      "lastPatched": "2025-12-15T00:00:00Z",
      "reason": "Manual patching disabled"
    }
  ]
}
```

---

### 5. control-plane-docs-service APIs

**Base URL**: `https://api-docs.aicontrolplane.cloud`  
**Current Version**: `v1.1.0`  
**API Version Header**: `API-Version: 2026-01-01`

#### Document Conversion API

```http
# Convert markdown to PDF
POST /api/v1/convert
Authorization: Bearer {token}
Content-Type: application/json

{
  "sourceFormat": "markdown",
  "targetFormat": "pdf",
  "content": "# My Document\n\nThis is a **test** document.",
  "options": {
    "pageSize": "A4",
    "orientation": "portrait",
    "includeTableOfContents": true
  }
}
```

**Response**:
```json
{
  "conversionId": "conv-789",
  "status": "completed",
  "downloadUrl": "https://api-docs.aicontrolplane.cloud/api/v1/downloads/conv-789",
  "expiresAt": "2026-01-06T18:56:11Z",
  "metadata": {
    "pages": 2,
    "fileSize": 45678,
    "mimeType": "application/pdf"
  }
}
```

#### Documentation Query API

```http
# Search documentation
GET /api/v1/search?q=authentication&project=ai-control-plane
Authorization: Bearer {token}
```

**Response**:
```json
{
  "query": "authentication",
  "results": [
    {
      "title": "API Authentication",
      "project": "ai-control-plane",
      "path": "/docs/api/authentication.md",
      "snippet": "All APIs require Azure AD authentication using Bearer tokens...",
      "relevance": 0.95,
      "url": "https://api-docs.aicontrolplane.cloud/api/v1/content/ai-control-plane/docs/api/authentication.md"
    }
  ],
  "totalResults": 5,
  "executionTime": "0.023s"
}
```

#### API Documentation Generation

```http
# Generate API documentation from OpenAPI spec
POST /api/v1/generate/api-docs
Authorization: Bearer {token}
Content-Type: application/json

{
  "sourceProject": "ai-control-plane",
  "openApiSpecUrl": "https://api-acp.aicontrolplane.cloud/swagger/v1/swagger.json",
  "outputFormat": "html",
  "includeExamples": true
}
```

**Security Note**: The `openApiSpecUrl` parameter must be validated to prevent SSRF attacks. The implementation should:
- Use an allowlist of trusted domains (e.g., `*.aicontrolplane.cloud`)
- Reject requests to internal IP ranges (169.254.169.254, 10.0.0.0/8, 192.168.0.0/16, 172.16.0.0/12)
- Enforce HTTPS protocol only
- Implement request timeouts and size limits
- Alternatively, require clients to upload the OpenAPI specification content directly instead of fetching from URLs

**Response**:
```json
{
  "generationId": "gen-456",
  "status": "completed",
  "outputUrl": "https://api-docs.aicontrolplane.cloud/api/v1/generated/gen-456/index.html",
  "generatedPages": 25,
  "timestamp": "2026-01-05T18:56:11Z"
}
```

---

## API Versioning Strategy

### Version Scheme

All APIs follow **Semantic Versioning 2.0.0**:
- **Major version (v1, v2)**: Breaking changes
- **Minor version (v1.1, v1.2)**: Backward-compatible features
- **Patch version (v1.1.1, v1.1.2)**: Backward-compatible bug fixes

### Version Communication

APIs support versioning through:
1. **URL path**: `/api/v1/...` (preferred)
2. **Header**: `API-Version: 2026-01-01` (date-based)
3. **Query parameter**: `?api-version=1.0` (legacy support)

### Deprecation Policy

- **Announcement**: 90 days before deprecation
- **Support period**: Minimum 6 months after deprecation announcement
- **Migration guide**: Provided for all breaking changes
- **Deprecation header**: `Deprecation: true` and `Sunset: Sat, 01 Jun 2026 00:00:00 GMT`

---

## API Compatibility Matrix

| API Project | Version | Depends On | Compatible With | Notes |
|-------------|---------|------------|-----------------|-------|
| **ai-control-plane** | v1.4.0 | - | AISolution v2.x<br/>vmpatching v1.x<br/>docs-service v1.x | Core platform |
| **AISolution** | v2.1.0 | - | ai-control-plane v1.x<br/>ai-control-plane-ui v1.x | Independent |
| **ai-control-plane-ui** | v1.2.0 | ai-control-plane v1.4+ | AISolution v2.x<br/>docs-service v1.x | Requires ACP v1.4+ |
| **vmpatching** | v1.3.0 | - | ai-control-plane v1.x | Independent |
| **control-plane-docs-service** | v1.1.0 | - | All projects | Independent |

### Breaking Changes Timeline

| Project | Current | Next Major | Breaking Changes | ETA |
|---------|---------|------------|------------------|-----|
| ai-control-plane | v1.4.0 | v2.0.0 | New authentication model, event schema changes | Q3 2026 |
| AISolution | v2.1.0 | v3.0.0 | ML model API restructure | Q4 2026 |
| ai-control-plane-ui | v1.2.0 | v2.0.0 | React 19 upgrade, API changes | Q2 2026 |
| vmpatching | v1.3.0 | v2.0.0 | Async-first API design | Q3 2026 |
| control-plane-docs-service | v1.1.0 | v2.0.0 | New conversion engine | Q4 2026 |

---

## Authentication and Authorization

### Obtaining Tokens

#### Using Azure CLI
```bash
# Get access token for ai-control-plane API
az account get-access-token \
  --resource https://api-acp.aicontrolplane.cloud \
  --query accessToken -o tsv
```

#### Using Managed Identity (from Azure resource)
```csharp
using Azure.Identity;
using Azure.Core;

var credential = new DefaultAzureCredential();
var tokenRequestContext = new TokenRequestContext(
    new[] { "https://api-acp.aicontrolplane.cloud/.default" }
);
var token = await credential.GetTokenAsync(tokenRequestContext);
string bearerToken = token.Token;
```

#### Using PowerShell
```powershell
# Get token
$token = (Get-AzAccessToken -ResourceUrl "https://api-acp.aicontrolplane.cloud").Token

# Use token in API call
$headers = @{
    "Authorization" = "Bearer $token"
    "Content-Type" = "application/json"
}

Invoke-RestMethod -Uri "https://api-acp.aicontrolplane.cloud/api/v1/policies" `
    -Headers $headers -Method Get
```

### Required Permissions (RBAC)

| API | Required Role | Scope |
|-----|---------------|-------|
| ai-control-plane Policy Read | `Policy Reader` | Subscription or Resource Group |
| ai-control-plane Policy Write | `Policy Contributor` | Subscription or Resource Group |
| AISolution Analytics | `Analytics Reader` | Subscription |
| vmpatching Orchestration | `VM Patching Operator` | Subscription |
| docs-service Conversion | `Documentation User` | Resource Group |

---

## Rate Limiting

### Rate Limit Tiers

| Tier | Requests/Hour | Burst | Concurrent Connections |
|------|---------------|-------|------------------------|
| **Free** | 1,000 | 100 | 10 |
| **Standard** | 10,000 | 500 | 50 |
| **Premium** | 100,000 | 2,000 | 200 |
| **Enterprise** | Unlimited | 5,000 | 500 |

### Rate Limit Headers

All APIs return rate limit information in headers:
```http
X-RateLimit-Limit: 10000
X-RateLimit-Remaining: 9847
X-RateLimit-Reset: 1704470000
X-RateLimit-Tier: standard
```

### Handling Rate Limits

```python
import requests
import time

def call_api_with_retry(url, headers, max_retries=3):
    for attempt in range(max_retries):
        response = requests.get(url, headers=headers)
        
        if response.status_code == 429:
            # Rate limited
            retry_after = int(response.headers.get('Retry-After', 60))
            print(f"Rate limited. Retrying after {retry_after} seconds...")
            time.sleep(retry_after)
            continue
        
        return response
    
    raise Exception("Max retries exceeded")
```

---

## Sample Integration Code

### Example 1: Query Policies and Evaluate Compliance (Python)

```python
from azure.identity import DefaultAzureCredential
import requests

# Authenticate using managed identity
credential = DefaultAzureCredential()
token = credential.get_token("https://api-acp.aicontrolplane.cloud/.default")

# Setup headers
headers = {
    "Authorization": f"Bearer {token.token}",
    "Content-Type": "application/json",
    "API-Version": "2026-01-01"
}

# Get all policies
policies_url = "https://api-acp.aicontrolplane.cloud/api/v1/policies"
response = requests.get(policies_url, headers=headers)
policies = response.json()

print(f"Found {policies['count']} policies")

# Evaluate a resource
eval_url = "https://api-acp.aicontrolplane.cloud/api/v1/policies/evaluate"
resource_data = {
    "resourceId": "/subscriptions/abc123/resourceGroups/rg-prod/providers/Microsoft.Storage/storageAccounts/mystorageacct",
    "resourceType": "Microsoft.Storage/storageAccounts",
    "properties": {
        "encryption": {
            "enabled": True,
            "keySource": "Microsoft.Keyvault"
        }
    }
}

eval_response = requests.post(eval_url, headers=headers, json=resource_data)
evaluation = eval_response.json()

print(f"Compliance score: {evaluation['score']}")
print(f"Compliant: {evaluation['compliant']}")
```

### Example 2: Dashboard Integration (.NET/C#)

```csharp
using Azure.Identity;
using System.Net.Http;
using System.Text.Json;

public class DashboardService
{
    private readonly HttpClient _httpClient;
    private readonly DefaultAzureCredential _credential;
    
    public DashboardService()
    {
        _httpClient = new HttpClient();
        _credential = new DefaultAzureCredential();
    }
    
    public async Task<ComplianceData> GetComplianceDashboardDataAsync()
    {
        // Get tokens for both APIs
        var acpToken = await GetTokenAsync("https://api-acp.aicontrolplane.cloud");
        var aisToken = await GetTokenAsync("https://api-ais.aicontrolplane.cloud");
        
        // Query ai-control-plane for policies
        var policySummary = await GetPolicySummaryAsync(acpToken);
        
        // Query AISolution for compliance scores
        var complianceScore = await GetComplianceScoreAsync(aisToken);
        
        // Combine data
        return new ComplianceData
        {
            PolicyCount = policySummary.Count,
            ComplianceScore = complianceScore.OverallScore,
            Violations = policySummary.Violations,
            Recommendations = complianceScore.Recommendations
        };
    }
    
    private async Task<string> GetTokenAsync(string resource)
    {
        var tokenRequestContext = new Azure.Core.TokenRequestContext(
            new[] { $"{resource}/.default" }
        );
        var token = await _credential.GetTokenAsync(tokenRequestContext);
        return token.Token;
    }
    
    private async Task<PolicySummary> GetPolicySummaryAsync(string token)
    {
        var request = new HttpRequestMessage(HttpMethod.Get, 
            "https://api-acp.aicontrolplane.cloud/api/v1/policies/summary");
        request.Headers.Add("Authorization", $"Bearer {token}");
        request.Headers.Add("API-Version", "2026-01-01");
        
        var response = await _httpClient.SendAsync(request);
        response.EnsureSuccessStatusCode();
        
        var json = await response.Content.ReadAsStringAsync();
        return JsonSerializer.Deserialize<PolicySummary>(json);
    }
    
    private async Task<ComplianceScore> GetComplianceScoreAsync(string token)
    {
        var request = new HttpRequestMessage(HttpMethod.Get, 
            "https://api-ais.aicontrolplane.cloud/api/v1/compliance/score");
        request.Headers.Add("Authorization", $"Bearer {token}");
        request.Headers.Add("API-Version", "2026-01-01");
        
        var response = await _httpClient.SendAsync(request);
        response.EnsureSuccessStatusCode();
        
        var json = await response.Content.ReadAsStringAsync();
        return JsonSerializer.Deserialize<ComplianceScore>(json);
    }
}
```

### Example 3: VM Patching Orchestration (PowerShell)

```powershell
# Authenticate and get token
$token = (Get-AzAccessToken -ResourceUrl "https://api-vm.aicontrolplane.cloud").Token

# Setup headers
$headers = @{
    "Authorization" = "Bearer $token"
    "Content-Type" = "application/json"
    "API-Version" = "2026-01-01"
}

# Trigger patch orchestration
$patchRequest = @{
    environment = "production"
    targetVMs = @(
        "/subscriptions/abc123/resourceGroups/rg-prod/providers/Microsoft.Compute/virtualMachines/vm-001",
        "/subscriptions/abc123/resourceGroups/rg-prod/providers/Microsoft.Compute/virtualMachines/vm-002"
    )
    patchCategory = "security"
    maintenanceWindow = @{
        start = "2026-01-06T02:00:00Z"
        durationMinutes = 120
    }
    options = @{
        rebootIfRequired = $true
        maxConcurrency = 5
        rollbackOnFailure = $true
    }
} | ConvertTo-Json -Depth 10

$orchestrationUrl = "https://api-vm.aicontrolplane.cloud/api/v1/patch-orchestration"
$response = Invoke-RestMethod -Uri $orchestrationUrl -Headers $headers -Method Post -Body $patchRequest

Write-Host "Job ID: $($response.jobId)"
Write-Host "Status: $($response.status)"

# Poll for status
$statusUrl = "https://api-vm.aicontrolplane.cloud/api/v1/jobs/$($response.jobId)"
do {
    Start-Sleep -Seconds 30
    $status = Invoke-RestMethod -Uri $statusUrl -Headers $headers -Method Get
    Write-Host "Progress: $($status.progress.completed)/$($status.progress.total) completed"
} while ($status.status -eq "in_progress")

Write-Host "Final status: $($status.status)"
```

---

## Error Handling

### Standard Error Response Format

All APIs return errors in this format:

```json
{
  "error": {
    "code": "RESOURCE_NOT_FOUND",
    "message": "The requested resource was not found",
    "details": [
      {
        "field": "resourceId",
        "issue": "Resource ID does not exist or you don't have access"
      }
    ],
    "requestId": "req-abc123",
    "timestamp": "2026-01-05T18:56:11Z",
    "documentationUrl": "https://docs.aicontrolplane.cloud/errors/RESOURCE_NOT_FOUND"
  }
}
```

### Common Error Codes

| Code | HTTP Status | Description | Resolution |
|------|-------------|-------------|------------|
| `AUTHENTICATION_REQUIRED` | 401 | Missing or invalid authentication | Provide valid Bearer token |
| `INSUFFICIENT_PERMISSIONS` | 403 | Insufficient RBAC permissions | Request required role assignment |
| `RESOURCE_NOT_FOUND` | 404 | Resource doesn't exist | Verify resource ID |
| `VALIDATION_FAILED` | 400 | Request validation failed | Check request format against schema |
| `RATE_LIMIT_EXCEEDED` | 429 | Rate limit exceeded | Wait and retry with exponential backoff |
| `INTERNAL_SERVER_ERROR` | 500 | Internal server error | Retry request, contact support if persists |
| `SERVICE_UNAVAILABLE` | 503 | Service temporarily unavailable | Retry with exponential backoff |

---

## Troubleshooting Common Integration Issues

### Issue 1: Authentication Failures

**Symptoms**: 401 Unauthorized errors

**Causes**:
- Token expired (lifetime: 1 hour)
- Wrong resource scope in token request
- Managed identity not assigned to resource
- Missing RBAC role assignment

**Resolution**:
```bash
# Verify managed identity has correct scope
az role assignment list --assignee <managed-identity-id> --all

# Check token expiration
jwt decode <token> | jq .exp

# Get new token with correct scope
az account get-access-token --resource https://api-acp.aicontrolplane.cloud
```

### Issue 2: CORS Errors (Browser-based Applications)

**Symptoms**: CORS policy errors in browser console

**Causes**:
- Origin not whitelisted in API CORS policy
- Preflight OPTIONS request failing

**Resolution**:
1. Ensure your origin is whitelisted in API configuration
2. Include required headers in requests:
   ```javascript
   headers: {
     'Authorization': `Bearer ${token}`,
     'Content-Type': 'application/json',
     'API-Version': '2026-01-01'
   }
   ```

### Issue 3: API Version Mismatch

**Symptoms**: Unexpected response format, missing fields

**Causes**:
- Using deprecated API version
- Client SDK out of date

**Resolution**:
1. Check current API versions in [Compatibility Matrix](#api-compatibility-matrix)
2. Update API version header: `API-Version: 2026-01-01`
3. Review migration guide for breaking changes

### Issue 4: Timeout Errors

**Symptoms**: Request timeout, 504 Gateway Timeout

**Causes**:
- Long-running operations (e.g., large batch processing)
- Network connectivity issues
- Private endpoint misconfiguration

**Resolution**:
1. Use async patterns for long-running operations
2. Check private endpoint connectivity:
   ```bash
   az network private-endpoint show --name <pe-name> --resource-group <rg>
   ```
3. Implement exponential backoff retry logic

---

## Webhook Integration

Several APIs support webhook callbacks for async operations:

### Registering Webhooks

```http
POST /api/v1/webhooks
Authorization: Bearer {token}
Content-Type: application/json

{
  "url": "https://your-service.com/webhooks/acp",
  "events": ["policy.violation", "orchestration.completed"],
  "secret": "your-webhook-secret"
}
```

### Webhook Payload Example

```json
{
  "eventId": "evt-12345",
  "eventType": "policy.violation",
  "timestamp": "2026-01-05T18:56:11Z",
  "data": {
    "policyId": "pol-001",
    "resourceId": "/subscriptions/.../storageAccounts/sa001",
    "severity": "high",
    "message": "Encryption at rest is not enabled"
  },
  "signature": "sha256=abc123..."
}
```

### Verifying Webhook Signatures

```python
import hmac
import hashlib

def verify_webhook(payload, signature, secret):
    expected_signature = hmac.new(
        secret.encode('utf-8'),
        payload.encode('utf-8'),
        hashlib.sha256
    ).hexdigest()
    
    return hmac.compare_digest(
        f"sha256={expected_signature}",
        signature
    )
```

---

## See Also

- [Integration Overview](Architecture-Integration-Overview) - High-level integration architecture
- [Dependency Matrix](Architecture-Dependency-Matrix) - Runtime and build dependencies
- [API Reference](Reference-API-Reference) - Detailed REST API documentation
- [System Overview](Architecture-System-Overview) - System architecture overview

---

**Last Updated**: January 5, 2026  
**Section Owner**: Platform Engineering Team  
**Review Cycle**: Monthly  
**Related Epic**: [aevenoperation/ai-control-plane-workspace#7](https://github.com/aevenoperation/ai-control-plane-workspace/issues/7)
