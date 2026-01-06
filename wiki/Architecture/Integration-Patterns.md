# Integration Patterns

**Navigation**: [Home](../Home) > [Architecture](../Architecture) > Integration Patterns

## Overview

This document describes common integration patterns used across the AI Control Plane workspace projects. These patterns enable reliable, scalable, and secure communication between the 5 workspace projects.

**Purpose**: Provide reusable integration patterns for cross-project communication (BA-004)

---

## Pattern Summary

| Pattern | Use Case | Technology | Latency | Reliability |
|---------|----------|------------|---------|-------------|
| **Request-Response** | Synchronous API calls | REST/HTTP | Low (ms) | Medium |
| **Event Publishing** | Asynchronous notifications | Azure Event Grid | Medium (s) | High |
| **Message Queuing** | Reliable async processing | Azure Service Bus | Medium (s) | Very High |
| **Shared State** | Data consistency | Cosmos DB / Azure SQL | Low (ms) | High |
| **Authentication** | Identity & access control | Azure AD + Managed Identity | Low (ms) | Very High |

---

## Pattern 1: Request-Response (Synchronous)

### Overview

Synchronous HTTP/REST API calls between services for immediate responses.

**When to Use**:
- User-initiated actions requiring immediate feedback
- Real-time data queries
- Operations requiring transactional consistency

**When NOT to Use**:
- Long-running operations (>30 seconds)
- High-volume batch processing
- When caller doesn't need immediate response

### Architecture

```
┌─────────────┐     HTTP Request      ┌─────────────┐
│             │ ───────────────────> │             │
│   Client    │                      │  Service    │
│  (ai-cp-ui) │                      │ (ai-cp API) │
│             │ <─────────────────── │             │
└─────────────┘     HTTP Response     └─────────────┘
```

### Implementation (.NET 9)

#### Server-Side (ai-control-plane)

```csharp
// PolicyController.cs
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Identity.Web.Resource;

[Authorize]
[ApiController]
[Route("api/v1/[controller]")]
[RequiredScope("Policy.Read")]
public class PoliciesController : ControllerBase
{
    private readonly IPolicyService _policyService;
    private readonly ILogger<PoliciesController> _logger;

    public PoliciesController(IPolicyService policyService, ILogger<PoliciesController> logger)
    {
        _policyService = policyService;
        _logger = logger;
    }

    [HttpGet]
    [ProducesResponseType(StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status429TooManyRequests)]
    public async Task<ActionResult<PolicyListResponse>> GetPoliciesAsync(
        [FromQuery] string? scope = null,
        [FromQuery] string? status = null,
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = 20,
        CancellationToken cancellationToken = default)
    {
        _logger.LogInformation("Fetching policies: scope={Scope}, status={Status}, page={Page}", 
            scope, status, page);

        try
        {
            var policies = await _policyService.GetPoliciesAsync(
                scope, status, page, pageSize, cancellationToken);

            return Ok(policies);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error fetching policies");
            return StatusCode(500, new ErrorResponse
            {
                Code = "INTERNAL_ERROR",
                Message = "An error occurred while fetching policies",
                RequestId = HttpContext.TraceIdentifier
            });
        }
    }

    [HttpGet("{id}")]
    [ProducesResponseType(StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<Policy>> GetPolicyAsync(
        string id,
        CancellationToken cancellationToken = default)
    {
        var policy = await _policyService.GetPolicyByIdAsync(id, cancellationToken);
        
        if (policy == null)
        {
            return NotFound(new ErrorResponse
            {
                Code = "RESOURCE_NOT_FOUND",
                Message = $"Policy '{id}' not found",
                RequestId = HttpContext.TraceIdentifier
            });
        }

        return Ok(policy);
    }

    [HttpPost]
    [RequiredScope("Policy.Write")]
    [ProducesResponseType(StatusCodes.Status201Created)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    public async Task<ActionResult<Policy>> CreatePolicyAsync(
        [FromBody] PolicyCreateRequest request,
        CancellationToken cancellationToken = default)
    {
        // Step 1: Validate model state (automatic validation from data annotations)
        if (!ModelState.IsValid)
        {
            return BadRequest(new ValidationProblemDetails(ModelState));
        }

        // Step 2: Additional business validation
        if (request.Rules.Count > 100)
        {
            return BadRequest(new ErrorResponse
            {
                Code = "VALIDATION_FAILED",
                Message = "Maximum 100 rules per policy",
                RequestId = HttpContext.TraceIdentifier
            });
        }

        // Step 3: Validate and sanitize expressions to prevent injection attacks
        foreach (var rule in request.Rules)
        {
            if (!IsValidExpression(rule.Condition))
            {
                return BadRequest(new ErrorResponse
                {
                    Code = "INVALID_EXPRESSION",
                    Message = "Rule condition contains unsafe characters or keywords",
                    Details = new { RuleId = rule.Id },
                    RequestId = HttpContext.TraceIdentifier
                });
            }
        }

        // Step 4: Proceed with policy creation
        var policy = await _policyService.CreatePolicyAsync(request, cancellationToken);

        return CreatedAtAction(
            nameof(GetPolicyAsync),
            new { id = policy.Id },
            policy);
    }

    // Input validation helper - prevents injection attacks
    private bool IsValidExpression(string expression)
    {
        if (string.IsNullOrWhiteSpace(expression))
            return false;

        // Reject SQL injection patterns
        var sqlKeywords = new[] { "DROP", "DELETE", "INSERT", "UPDATE", "EXEC", "EXECUTE", "--", "/*", "*/", "xp_" };
        if (sqlKeywords.Any(keyword => expression.Contains(keyword, StringComparison.OrdinalIgnoreCase)))
            return false;

        // Reject command injection patterns (allow parentheses for valid expressions)
        var commandChars = new[] { ";", "|", "&", "`", "$" };
        if (commandChars.Any(c => expression.Contains(c)))
            return false;

        // Additional custom expression validation can be implemented here.
        // For example, integrate a safe expression parser/evaluator (e.g., Flee, NCalc with restrictions)
        // that only allows a restricted set of operations and disallows reflection, I/O, or process execution.
        //
        // This sample returns true once the basic injection checks above have passed.
        return true;
    }
}
```

#### Input Validation Best Practices

**Security Note**: Always validate and sanitize user input to prevent injection attacks.

##### Model Validation (Data Annotations)

```csharp
public class PolicyCreateRequest
{
    [Required(ErrorMessage = "Policy name is required")]
    [StringLength(100, MinimumLength = 3, ErrorMessage = "Name must be 3-100 characters")]
    [RegularExpression(@"^[a-zA-Z0-9\-_]+$", ErrorMessage = "Name can only contain letters, numbers, hyphens, and underscores")]
    public string Name { get; set; }

    [Required]
    [StringLength(500)]
    public string Description { get; set; }

    [Required]
    [EnumDataType(typeof(PolicyScope))]
    public string Scope { get; set; }

    [Required]
    [MinLength(1, ErrorMessage = "At least one rule is required")]
    [MaxLength(100, ErrorMessage = "Maximum 100 rules allowed")]
    public List<PolicyRule> Rules { get; set; }
}

public class PolicyRule
{
    [Required]
    [StringLength(50)]
    public string Type { get; set; }

    [Required]
    [StringLength(1000)]
    public string Condition { get; set; }  // Will be validated separately for injection

    [Required]
    [EnumDataType(typeof(PolicyAction))]
    public string Action { get; set; }
}
```

##### SQL Injection Protection

**✅ DO** - Use parameterized queries or Entity Framework:

```csharp
// Entity Framework (ORM) - automatically parameterizes
var policies = await _context.Policies
    .Where(p => p.Name == userInput)  // Safe - parameterized
    .ToListAsync();

// ADO.NET with parameters
using var command = connection.CreateCommand();
command.CommandText = "SELECT * FROM Policies WHERE Name = @name";
command.Parameters.AddWithValue("@name", userInput);  // Safe - parameterized
```

**❌ DON'T** - Concatenate user input into SQL:

```csharp
// VULNERABLE to SQL injection!
var query = $"SELECT * FROM Policies WHERE Name = '{userInput}'";
```

##### XSS (Cross-Site Scripting) Protection

**✅ DO** - Encode output and use Content Security Policy:

```csharp
// Razor Views - automatic HTML encoding
<p>@Model.UserInput</p>  // Safe - auto-encoded

// Manual encoding when needed
var encoded = System.Net.WebUtility.HtmlEncode(userInput);

// Content Security Policy header
app.Use(async (context, next) =>
{
    context.Response.Headers.Add("Content-Security-Policy", 
        "default-src 'self'; script-src 'self'");
    await next();
});
```

**❌ DON'T** - Render unencoded user input:

```csharp
// VULNERABLE to XSS!
<div>@Html.Raw(Model.UserInput)</div>
```

##### Command Injection Protection

**✅ DO** - Use APIs instead of shell commands:

```csharp
// Safe - using Azure SDK
var blobClient = new BlobClient(connectionString, containerName, blobName);
await blobClient.DownloadToAsync(localPath);
```

**❌ DON'T** - Execute shell commands with user input:

```csharp
// VULNERABLE to command injection!
var process = Process.Start("bash", $"-c 'cat {userInput}'");
```

##### Path Traversal Protection

**✅ DO** - Validate and sanitize file paths:

```csharp
public IActionResult DownloadFile(string filename)
{
    // Validate filename
    if (string.IsNullOrWhiteSpace(filename) || 
        filename.Contains("..") || 
        Path.GetInvalidFileNameChars().Any(c => filename.Contains(c)))
    {
        return BadRequest("Invalid filename");
    }

    // Use safe path combination
    var safeDirectory = Path.GetFullPath("/var/data/files");

    // Ensure base directory ends with a directory separator to avoid prefix bypasses
    if (!safeDirectory.EndsWith(Path.DirectorySeparatorChar.ToString(), StringComparison.Ordinal) &&
        !safeDirectory.EndsWith(Path.AltDirectorySeparatorChar.ToString(), StringComparison.Ordinal))
    {
        safeDirectory += Path.DirectorySeparatorChar;
    }

    var requestedPath = Path.GetFullPath(Path.Combine(safeDirectory, filename));

    // Ensure path is within allowed directory (with appropriate case sensitivity)
    var comparison = OperatingSystem.IsWindows()
        ? StringComparison.OrdinalIgnoreCase
        : StringComparison.Ordinal;

    if (!requestedPath.StartsWith(safeDirectory, comparison))
    {
        return BadRequest("Path traversal detected");
    }

    return PhysicalFile(requestedPath, "application/octet-stream");
}
```

**❌ DON'T** - Concatenate user input into file paths:

```csharp
// VULNERABLE to path traversal!
var path = $"/var/data/files/{userInput}";  // userInput could be "../../etc/passwd"
```

---

#### Client-Side with Retry Logic (.NET 9)

```csharp
// PolicyApiClient.cs
using System.Net.Http.Json;
using Azure.Core;
using Azure.Identity;
using Microsoft.Extensions.Logging;
using Polly;
using Polly.Extensions.Http;

public class PolicyApiClient : IPolicyApiClient
{
    private readonly HttpClient _httpClient;
    private readonly TokenCredential _credential;
    private readonly ILogger<PolicyApiClient> _logger;
    private readonly IAsyncPolicy<HttpResponseMessage> _retryPolicy;

    public PolicyApiClient(
        HttpClient httpClient,
        TokenCredential credential,
        ILogger<PolicyApiClient> logger)
    {
        _httpClient = httpClient;
        _credential = credential;
        _logger = logger;

        // Configure retry policy with exponential backoff
        _retryPolicy = HttpPolicyExtensions
            .HandleTransientHttpError()
            .OrResult(msg => msg.StatusCode == System.Net.HttpStatusCode.TooManyRequests)
            .WaitAndRetryAsync(
                retryCount: 3,
                sleepDurationProvider: retryAttempt => 
                    TimeSpan.FromSeconds(Math.Pow(2, retryAttempt)),
                onRetry: (outcome, timespan, retryCount, context) =>
                {
                    _logger.LogWarning(
                        "Request failed with {StatusCode}. Waiting {Delay}s before retry {Retry}",
                        outcome.Result?.StatusCode,
                        timespan.TotalSeconds,
                        retryCount);
                });
    }

    public async Task<PolicyListResponse> GetPoliciesAsync(
        string? scope = null,
        string? status = null,
        int page = 1,
        int pageSize = 20,
        CancellationToken cancellationToken = default)
    {
        var url = $"/api/v1/policies?page={page}&pageSize={pageSize}";
        if (!string.IsNullOrEmpty(scope)) url += $"&scope={scope}";
        if (!string.IsNullOrEmpty(status)) url += $"&status={status}";

        // Get access token
        var token = await GetAccessTokenAsync(cancellationToken);
        _httpClient.DefaultRequestHeaders.Authorization = 
            new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);

        // Execute request with retry policy
        var response = await _retryPolicy.ExecuteAsync(async () =>
        {
            return await _httpClient.GetAsync(url, cancellationToken);
        });

        response.EnsureSuccessStatusCode();

        return await response.Content.ReadFromJsonAsync<PolicyListResponse>(
            cancellationToken: cancellationToken) 
            ?? throw new InvalidOperationException("Response is null");
    }

    private async Task<string> GetAccessTokenAsync(CancellationToken cancellationToken)
    {
        var tokenRequestContext = new TokenRequestContext(
            new[] { "api://acp/.default" });
        
        var token = await _credential.GetTokenAsync(tokenRequestContext, cancellationToken);
        return token.Token;
    }
}
```

#### Client-Side (TypeScript/React)

```typescript
// policyApiClient.ts
import { AccessToken } from '@azure/identity';
import { InteractiveBrowserCredential } from '@azure/identity';

export interface Policy {
  id: string;
  name: string;
  scope: 'workspace' | 'project' | 'resource';
  status: 'active' | 'draft' | 'archived';
  // ... other properties
}

export interface PolicyListResponse {
  policies: Policy[];
  pagination: {
    page: number;
    pageSize: number;
    totalPages: number;
    totalCount: number;
  };
}

export class PolicyApiClient {
  private baseUrl: string;
  private credential: InteractiveBrowserCredential;
  private maxRetries = 3;

  constructor(baseUrl: string) {
    this.baseUrl = baseUrl;
    this.credential = new InteractiveBrowserCredential({
      clientId: process.env.REACT_APP_CLIENT_ID!,
      tenantId: process.env.REACT_APP_TENANT_ID!,
    });
  }

  async getPolicies(
    scope?: string,
    status?: string,
    page: number = 1,
    pageSize: number = 20
  ): Promise<PolicyListResponse> {
    const params = new URLSearchParams({
      page: page.toString(),
      pageSize: pageSize.toString(),
    });
    if (scope) params.append('scope', scope);
    if (status) params.append('status', status);

    const url = `${this.baseUrl}/api/v1/policies?${params}`;

    return this.fetchWithRetry<PolicyListResponse>(url);
  }

  async getPolicy(id: string): Promise<Policy> {
    const url = `${this.baseUrl}/api/v1/policies/${id}`;
    return this.fetchWithRetry<Policy>(url);
  }

  private async fetchWithRetry<T>(
    url: string,
    options: RequestInit = {},
    retryCount: number = 0
  ): Promise<T> {
    try {
      // Get access token
      const token = await this.getAccessToken();

      // Make request with authentication
      const response = await fetch(url, {
        ...options,
        headers: {
          ...options.headers,
          Authorization: `Bearer ${token}`,
          'Content-Type': 'application/json',
        },
      });

      // Handle rate limiting with retry
      if (response.status === 429 && retryCount < this.maxRetries) {
        const retryAfter = parseInt(
          response.headers.get('Retry-After') || '60'
        );
        console.warn(
          `Rate limited. Retrying after ${retryAfter}s (attempt ${retryCount + 1}/${this.maxRetries})`
        );
        await this.sleep(retryAfter * 1000);
        return this.fetchWithRetry<T>(url, options, retryCount + 1);
      }

      // Handle transient errors with exponential backoff
      if (
        response.status >= 500 &&
        response.status < 600 &&
        retryCount < this.maxRetries
      ) {
        const delay = Math.pow(2, retryCount) * 1000;
        console.warn(
          `Server error. Retrying after ${delay}ms (attempt ${retryCount + 1}/${this.maxRetries})`
        );
        await this.sleep(delay);
        return this.fetchWithRetry<T>(url, options, retryCount + 1);
      }

      if (!response.ok) {
        const error = await response.json();
        throw new Error(error.message || `HTTP ${response.status}`);
      }

      return await response.json();
    } catch (error) {
      if (retryCount < this.maxRetries && this.isTransientError(error)) {
        const delay = Math.pow(2, retryCount) * 1000;
        await this.sleep(delay);
        return this.fetchWithRetry<T>(url, options, retryCount + 1);
      }
      throw error;
    }
  }

  private async getAccessToken(): Promise<string> {
    const token = await this.credential.getToken('api://acp/.default');
    return token.token;
  }

  private sleep(ms: number): Promise<void> {
    return new Promise((resolve) => setTimeout(resolve, ms));
  }

  private isTransientError(error: any): boolean {
    return (
      error.name === 'NetworkError' ||
      error.message?.includes('fetch') ||
      error.message?.includes('network')
    );
  }
}
```

### Best Practices

✅ **DO**:
- Use exponential backoff for retries
- Implement circuit breaker pattern for failing services
- Set appropriate timeouts (5-30 seconds)
- Use correlation IDs for request tracking
- Validate input on both client and server
- Return structured error responses

❌ **DON'T**:
- Block on long-running operations
- Retry indefinitely
- Expose internal error details to clients
- Hardcode credentials
- Ignore rate limit headers

---

## Pattern 2: Event Publishing (Asynchronous)

### Overview

Event-driven communication using Azure Event Grid for loosely coupled services.

**When to Use**:
- Broadcasting state changes to multiple subscribers
- Triggering workflows across projects
- Event sourcing patterns
- Real-time notifications

**When NOT to Use**:
- When immediate response is required
- For large payload transfers (>1MB)
- When order guarantee is critical

### Architecture

```
┌─────────────┐         Event          ┌──────────────┐
│             │ ───────────────────>  │              │
│  Publisher  │                        │  Event Grid  │
│ (vmpatching)│                        │    Topic     │
│             │                        │              │
└─────────────┘                        └──────────────┘
                                              │
                                ┌─────────────┼─────────────┐
                                │             │             │
                                ▼             ▼             ▼
                         ┌───────────┐ ┌───────────┐ ┌───────────┐
                         │Subscriber │ │Subscriber │ │Subscriber │
                         │  (ai-cp)  │ │  (ui)     │ │(AISolution)│
                         └───────────┘ └───────────┘ └───────────┘
```

### Implementation (.NET 9)

#### Publisher (vmpatching)

```csharp
// EventPublisher.cs
using Azure;
using Azure.Identity;
using Azure.Messaging.EventGrid;
using Microsoft.Extensions.Logging;
using System.Text.Json;

public class PatchStatusEventPublisher : IEventPublisher
{
    private readonly EventGridPublisherClient _client;
    private readonly ILogger<PatchStatusEventPublisher> _logger;

    public PatchStatusEventPublisher(
        string topicEndpoint,
        TokenCredential credential,
        ILogger<PatchStatusEventPublisher> logger)
    {
        _client = new EventGridPublisherClient(
            new Uri(topicEndpoint),
            credential);
        _logger = logger;
    }

    public async Task PublishPatchCompletedEventAsync(
        PatchCompletedEvent eventData,
        CancellationToken cancellationToken = default)
    {
        var cloudEvent = new CloudEvent(
            source: "/projects/vmpatching",
            type: "PatchCompleted",
            jsonSerializableData: eventData)
        {
            Id = Guid.NewGuid().ToString(),
            Time = DateTimeOffset.UtcNow,
            Subject = $"/systems/{eventData.SystemId}"
        };

        try
        {
            _logger.LogInformation(
                "Publishing PatchCompleted event for system {SystemId}",
                eventData.SystemId);

            await _client.SendEventAsync(cloudEvent, cancellationToken);

            _logger.LogInformation(
                "Successfully published event {EventId}",
                cloudEvent.Id);
        }
        catch (RequestFailedException ex)
        {
            _logger.LogError(ex,
                "Failed to publish event for system {SystemId}",
                eventData.SystemId);
            throw;
        }
    }
}

// Event data model
public record PatchCompletedEvent
{
    public required string SystemId { get; init; }
    public required string PatchId { get; init; }
    public required string Status { get; init; } // success, failed, partial
    public required DateTimeOffset CompletedAt { get; init; }
    public required TimeSpan Duration { get; init; }
    public int PatchesApplied { get; init; }
    public int PatchesFailed { get; init; }
    public Dictionary<string, string>? Metadata { get; init; }
}
```

#### Subscriber (ai-control-plane)

```csharp
// EventGridWebhookController.cs
using Microsoft.AspNetCore.Mvc;
using Azure.Messaging.EventGrid;
using Azure.Messaging.EventGrid.SystemEvents;

[ApiController]
[Route("api/webhooks/eventgrid")]
public class EventGridWebhookController : ControllerBase
{
    private readonly IEventProcessor _eventProcessor;
    private readonly ILogger<EventGridWebhookController> _logger;

    public EventGridWebhookController(
        IEventProcessor eventProcessor,
        ILogger<EventGridWebhookController> logger)
    {
        _eventProcessor = eventProcessor;
        _logger = logger;
    }

    [HttpPost]
    public async Task<IActionResult> HandleEventGridWebhookAsync(
        CancellationToken cancellationToken)
    {
        using var reader = new StreamReader(Request.Body);
        var requestContent = await reader.ReadToEndAsync(cancellationToken);

        // Parse Event Grid events
        var events = EventGridEvent.ParseMany(BinaryData.FromString(requestContent));

        foreach (var cloudEvent in events)
        {
            // Handle subscription validation
            if (cloudEvent.EventType == SystemEventNames.EventGridSubscriptionValidation)
            {
                var validationData = cloudEvent.Data.ToObjectFromJson<SubscriptionValidationEventData>();
                return Ok(new
                {
                    validationResponse = validationData.ValidationCode
                });
            }

            // Process application events
            try
            {
                _logger.LogInformation(
                    "Processing event: Type={EventType}, Subject={Subject}",
                    cloudEvent.EventType,
                    cloudEvent.Subject);

                await _eventProcessor.ProcessEventAsync(cloudEvent, cancellationToken);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex,
                    "Error processing event {EventId}",
                    cloudEvent.Id);
                // Don't fail the entire batch - return 200 to acknowledge receipt
            }
        }

        return Ok();
    }
}

// Event processor
public class EventProcessor : IEventProcessor
{
    private readonly IPolicyEvaluationService _policyService;
    private readonly ILogger<EventProcessor> _logger;

    public async Task ProcessEventAsync(
        EventGridEvent eventGridEvent,
        CancellationToken cancellationToken)
    {
        switch (eventGridEvent.EventType)
        {
            case "PatchCompleted":
                var patchEvent = eventGridEvent.Data.ToObjectFromJson<PatchCompletedEvent>();
                await HandlePatchCompletedAsync(patchEvent, cancellationToken);
                break;

            case "PolicyViolation":
                var violationEvent = eventGridEvent.Data.ToObjectFromJson<PolicyViolationEvent>();
                await HandlePolicyViolationAsync(violationEvent, cancellationToken);
                break;

            default:
                _logger.LogWarning(
                    "Unknown event type: {EventType}",
                    eventGridEvent.EventType);
                break;
        }
    }

    private async Task HandlePatchCompletedAsync(
        PatchCompletedEvent eventData,
        CancellationToken cancellationToken)
    {
        _logger.LogInformation(
            "Patch completed for system {SystemId}: Status={Status}, PatchesApplied={Count}",
            eventData.SystemId,
            eventData.Status,
            eventData.PatchesApplied);

        // Trigger policy evaluation for patching compliance
        await _policyService.EvaluatePatchComplianceAsync(
            eventData.SystemId,
            cancellationToken);
    }

    private async Task HandlePolicyViolationAsync(
        PolicyViolationEvent eventData,
        CancellationToken cancellationToken)
    {
        // Handle policy violation...
    }
}
```

### Best Practices

✅ **DO**:
- Use CloudEvents schema for consistency
- Include correlation IDs for tracing
- Implement idempotent event handlers
- Filter events at subscription level
- Use dead-letter queues for failed events
- Keep event payload small (<64KB)

❌ **DON'T**:
- Send sensitive data in events (use references)
- Expect immediate processing
- Rely on event ordering (use sequences if needed)
- Process events synchronously if long-running

### Event Data Sensitivity Guidelines

**Security Note**: Event Grid events are logged and may be visible to Event Grid administrators, multiple subscribers, and monitoring systems. Never include sensitive information directly in events.

#### ✅ SAFE to Include

- Resource IDs (UUIDs/GUIDs)
- Event types and categories
- Timestamps
- Status indicators
- Public metadata
- Non-sensitive counters/metrics

#### ⚠️ USE REFERENCES For

- User information (use user IDs, not names/emails)
- Policy/configuration details (use IDs, fetch via API)
- Resource details (use resource IDs, not full configurations)
- Error details (use error codes, not full messages)

#### ❌ NEVER Include

- Passwords, secrets, or API keys
- Personal Identifiable Information (PII)
- Full connection strings or credentials
- Sensitive business data
- Full stack traces or error details
- Authentication tokens

#### Example - BEFORE (Risky ❌):

```json
{
  "eventType": "PatchCompleted",
  "data": {
    "userName": "john.doe@company.com",        // ❌ PII
    "systemPassword": "MyP@ssw0rd!",            // ❌ Secret
    "systemDetails": {
      "ipAddress": "192.168.1.100",            // ⚠️ Sensitive
      "connectionString": "Server=...",         // ❌ Credential
      "errorMessage": "Full stack trace..."    // ❌ Info disclosure
    }
  }
}
```

#### Example - AFTER (Secure ✅):

```json
{
  "eventType": "PatchCompleted",
  "data": {
    "userId": "a1b2c3d4-5678-90ab-cdef-1234567890ab",  // ✅ Reference
    "systemId": "sys-12345",                            // ✅ Reference
    "status": "success",                                // ✅ Safe
    "patchesApplied": 15,                               // ✅ Safe metric
    "errorCode": "NONE",                                // ✅ Safe
    "timestamp": "2026-01-06T10:00:00Z",                // ✅ Safe
    "detailsUrl": "/api/v1/patches/sys-12345/history"   // ✅ Fetch via API
  }
}
```

**Best Practice**: Treat events as "notifications with references" rather than "data transfers". Subscribers should use the event to know something happened, then call the appropriate API to fetch full details with proper authentication and authorization.

---

## Pattern 3: Message Queuing (Reliable Async)

### Overview

Reliable asynchronous message processing using Azure Service Bus for guaranteed delivery.

**When to Use**:
- Reliable message delivery required
- Long-running workflows (minutes to hours)
- Load leveling and buffering
- Transaction support needed

**When NOT to Use**:
- Real-time communication required
- Broadcasting to multiple consumers (use Event Grid)
- Small, frequent messages (consider Event Grid)

### Architecture

```
┌─────────────┐       Message        ┌──────────────┐       Message       ┌─────────────┐
│             │ ──────────────────> │              │ ──────────────────> │             │
│   Sender    │                      │ Service Bus  │                      │  Receiver   │
│ (AISolution)│                      │    Queue     │                      │  (ai-cp)    │
│             │                      │              │                      │             │
└─────────────┘                      └──────────────┘                      └─────────────┘
                                           │
                                           │ Dead Letter
                                           ▼
                                    ┌──────────────┐
                                    │ Dead Letter  │
                                    │    Queue     │
                                    └──────────────┘
```

### Implementation (.NET 9)

#### Sender (AISolution)

```csharp
// MessageSender.cs
using Azure.Identity;
using Azure.Messaging.ServiceBus;
using System.Text.Json;

public class OrchestrationCommandSender : ICommandSender
{
    private readonly ServiceBusClient _client;
    private readonly ServiceBusSender _sender;
    private readonly ILogger<OrchestrationCommandSender> _logger;

    public OrchestrationCommandSender(
        string serviceBusNamespace,
        string queueName,
        TokenCredential credential,
        ILogger<OrchestrationCommandSender> logger)
    {
        _client = new ServiceBusClient(serviceBusNamespace, credential);
        _sender = _client.CreateSender(queueName);
        _logger = logger;
    }

    public async Task SendOrchestrationCommandAsync(
        OrchestrationCommand command,
        CancellationToken cancellationToken = default)
    {
        var messageBody = JsonSerializer.Serialize(command);
        var message = new ServiceBusMessage(messageBody)
        {
            MessageId = command.CommandId,
            Subject = command.WorkflowType,
            ContentType = "application/json",
            CorrelationId = command.CorrelationId,
            TimeToLive = TimeSpan.FromHours(24),
            ScheduledEnqueueTime = command.ScheduledTime ?? DateTimeOffset.UtcNow
        };

        // Add custom properties for filtering
        message.ApplicationProperties["ProjectId"] = command.Target.ProjectId;
        message.ApplicationProperties["Priority"] = command.Priority.ToString();
        message.ApplicationProperties["Environment"] = command.Target.Environment;

        try
        {
            _logger.LogInformation(
                "Sending orchestration command {CommandId} for workflow {WorkflowType}",
                command.CommandId,
                command.WorkflowType);

            await _sender.SendMessageAsync(message, cancellationToken);

            _logger.LogInformation(
                "Successfully sent command {CommandId}",
                command.CommandId);
        }
        catch (ServiceBusException ex)
        {
            _logger.LogError(ex,
                "Failed to send command {CommandId}",
                command.CommandId);
            throw;
        }
    }

    public async ValueTask DisposeAsync()
    {
        await _sender.DisposeAsync();
        await _client.DisposeAsync();
    }
}

public record OrchestrationCommand
{
    public required string CommandId { get; init; }
    public required string WorkflowType { get; init; }
    public required string Priority { get; init; }
    public required WorkflowTarget Target { get; init; }
    public Dictionary<string, object>? Parameters { get; init; }
    public string? CorrelationId { get; init; }
    public DateTimeOffset? ScheduledTime { get; init; }
}
```

#### Receiver (ai-control-plane)

```csharp
// MessageProcessor.cs
using Azure.Messaging.ServiceBus;
using System.Text.Json;

public class OrchestrationCommandProcessor : BackgroundService
{
    private readonly ServiceBusClient _client;
    private readonly ServiceBusProcessor _processor;
    private readonly IOrchestrationService _orchestrationService;
    private readonly ILogger<OrchestrationCommandProcessor> _logger;

    public OrchestrationCommandProcessor(
        string serviceBusNamespace,
        string queueName,
        TokenCredential credential,
        IOrchestrationService orchestrationService,
        ILogger<OrchestrationCommandProcessor> logger)
    {
        _client = new ServiceBusClient(serviceBusNamespace, credential);
        
        var processorOptions = new ServiceBusProcessorOptions
        {
            MaxConcurrentCalls = 10,
            AutoCompleteMessages = false,
            MaxAutoLockRenewalDuration = TimeSpan.FromMinutes(10),
            PrefetchCount = 10
        };

        _processor = _client.CreateProcessor(queueName, processorOptions);
        _orchestrationService = orchestrationService;
        _logger = logger;

        _processor.ProcessMessageAsync += ProcessMessageAsync;
        _processor.ProcessErrorAsync += ProcessErrorAsync;
    }

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        _logger.LogInformation("Starting orchestration command processor");
        await _processor.StartProcessingAsync(stoppingToken);

        // Keep running until stopped
        await Task.Delay(Timeout.Infinite, stoppingToken);
    }

    private async Task ProcessMessageAsync(ProcessMessageEventArgs args)
    {
        var message = args.Message;
        
        _logger.LogInformation(
            "Processing message {MessageId}: Subject={Subject}",
            message.MessageId,
            message.Subject);

        try
        {
            // Deserialize command
            var command = JsonSerializer.Deserialize<OrchestrationCommand>(
                message.Body.ToString());

            if (command == null)
            {
                throw new InvalidOperationException("Failed to deserialize command");
            }

            // Process command
            await _orchestrationService.ExecuteCommandAsync(command, args.CancellationToken);

            // Complete the message
            await args.CompleteMessageAsync(message, args.CancellationToken);

            _logger.LogInformation(
                "Successfully processed message {MessageId}",
                message.MessageId);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex,
                "Error processing message {MessageId}",
                message.MessageId);

            // Check delivery count
            if (message.DeliveryCount >= 3)
            {
                _logger.LogWarning(
                    "Message {MessageId} exceeded max delivery attempts, moving to dead letter",
                    message.MessageId);

                await args.DeadLetterMessageAsync(
                    message,
                    "MaxDeliveryAttemptsExceeded",
                    ex.Message,
                    args.CancellationToken);
            }
            else
            {
                // Abandon to retry
                await args.AbandonMessageAsync(message, cancellationToken: args.CancellationToken);
            }
        }
    }

    private Task ProcessErrorAsync(ProcessErrorEventArgs args)
    {
        _logger.LogError(args.Exception,
            "Error in message processor: Source={ErrorSource}",
            args.ErrorSource);
        return Task.CompletedTask;
    }

    public override async Task StopAsync(CancellationToken cancellationToken)
    {
        _logger.LogInformation("Stopping orchestration command processor");
        await _processor.StopProcessingAsync(cancellationToken);
        await base.StopAsync(cancellationToken);
    }

    public override async void Dispose()
    {
        await _processor.DisposeAsync();
        await _client.DisposeAsync();
        base.Dispose();
    }
}
```

### Best Practices

✅ **DO**:
- Use auto-lock renewal for long-running operations
- Implement dead-letter queue monitoring
- Use sessions for ordered message processing
- Set appropriate TTL for messages
- Handle duplicate messages (idempotency)
- Use transactions for atomic operations

❌ **DON'T**:
- Process messages synchronously if long-running
- Ignore dead-letter queue
- Use for real-time communication
- Send large payloads (>256KB without premium tier)

---

## Pattern 4: Shared State (Database)

### Overview

Shared data access patterns for maintaining consistent state across services.

**When to Use**:
- Shared reference data
- Configuration management
- Multi-service transactions
- Complex queries across data

**When NOT to Use**:
- High-frequency writes from multiple services (contention)
- When services should be fully independent
- For temporary/cache data

### Architecture

```
┌─────────────┐         ┌─────────────┐         ┌─────────────┐
│             │         │             │         │             │
│  Service A  │         │  Service B  │         │  Service C  │
│  (ai-cp)    │         │ (AISolution)│         │  (vmpatching│
│             │         │             │         │             │
└──────┬──────┘         └──────┬──────┘         └──────┬──────┘
       │                       │                       │
       │ Read/Write            │ Read/Write            │ Read/Write
       │                       │                       │
       └───────────────────────┼───────────────────────┘
                               │
                               ▼
                      ┌────────────────┐
                      │  Azure SQL DB  │
                      │  or Cosmos DB  │
                      └────────────────┘
```

### Implementation - Azure SQL (.NET 9)

```csharp
// SharedConfigurationRepository.cs
using Microsoft.Data.SqlClient;
using Microsoft.EntityFrameworkCore;

public class SharedConfigurationRepository : IConfigurationRepository
{
    private readonly ConfigurationDbContext _context;
    private readonly ILogger<SharedConfigurationRepository> _logger;

    public SharedConfigurationRepository(
        ConfigurationDbContext context,
        ILogger<SharedConfigurationRepository> logger)
    {
        _context = context;
        _logger = logger;
    }

    public async Task<ProjectConfiguration?> GetConfigurationAsync(
        string projectId,
        string environment,
        CancellationToken cancellationToken = default)
    {
        return await _context.Configurations
            .AsNoTracking()
            .Where(c => c.ProjectId == projectId && c.Environment == environment)
            .FirstOrDefaultAsync(cancellationToken);
    }

    public async Task<ProjectConfiguration> UpdateConfigurationAsync(
        ProjectConfiguration configuration,
        CancellationToken cancellationToken = default)
    {
        // Use optimistic concurrency control
        var existing = await _context.Configurations
            .Where(c => c.Id == configuration.Id)
            .FirstOrDefaultAsync(cancellationToken);

        if (existing == null)
        {
            throw new NotFoundException($"Configuration {configuration.Id} not found");
        }

        // Check RowVersion for concurrent updates
        if (!existing.RowVersion.SequenceEqual(configuration.RowVersion))
        {
            throw new DbUpdateConcurrencyException(
                "Configuration was modified by another process");
        }

        _context.Entry(existing).CurrentValues.SetValues(configuration);
        existing.UpdatedAt = DateTimeOffset.UtcNow;

        try
        {
            await _context.SaveChangesAsync(cancellationToken);
            return existing;
        }
        catch (DbUpdateConcurrencyException ex)
        {
            _logger.LogWarning(ex,
                "Concurrency conflict updating configuration {ConfigId}",
                configuration.Id);
            throw;
        }
    }
}

// DbContext with optimistic concurrency
public class ConfigurationDbContext : DbContext
{
    public DbSet<ProjectConfiguration> Configurations { get; set; }

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<ProjectConfiguration>(entity =>
        {
            entity.HasKey(e => e.Id);
            entity.HasIndex(e => new { e.ProjectId, e.Environment }).IsUnique();
            
            // Row version for optimistic concurrency
            entity.Property(e => e.RowVersion)
                .IsRowVersion()
                .IsConcurrencyToken();
            
            entity.Property(e => e.ConfigurationJson)
                .HasColumnType("nvarchar(max)");
        });
    }
}
```

### Implementation - Cosmos DB (.NET 9)

```csharp
// CosmosDbRepository.cs
using Microsoft.Azure.Cosmos;

public class CosmosDbPolicyRepository : IPolicyRepository
{
    private readonly Container _container;
    private readonly ILogger<CosmosDbPolicyRepository> _logger;

    public CosmosDbPolicyRepository(
        CosmosClient cosmosClient,
        string databaseId,
        string containerId,
        ILogger<CosmosDbPolicyRepository> logger)
    {
        _container = cosmosClient.GetContainer(databaseId, containerId);
        _logger = logger;
    }

    public async Task<Policy> CreatePolicyAsync(
        Policy policy,
        CancellationToken cancellationToken = default)
    {
        policy.Id = Guid.NewGuid().ToString();
        policy.CreatedAt = DateTimeOffset.UtcNow;
        policy.UpdatedAt = DateTimeOffset.UtcNow;
        policy.ETag = null; // Will be set by Cosmos

        var response = await _container.CreateItemAsync(
            policy,
            new PartitionKey(policy.Scope),
            cancellationToken: cancellationToken);

        return response.Resource;
    }

    public async Task<Policy> UpdatePolicyAsync(
        Policy policy,
        CancellationToken cancellationToken = default)
    {
        policy.UpdatedAt = DateTimeOffset.UtcNow;

        try
        {
            // Use ETag for optimistic concurrency
            var requestOptions = new ItemRequestOptions
            {
                IfMatchEtag = policy.ETag
            };

            var response = await _container.ReplaceItemAsync(
                policy,
                policy.Id,
                new PartitionKey(policy.Scope),
                requestOptions,
                cancellationToken);

            return response.Resource;
        }
        catch (CosmosException ex) when (ex.StatusCode == System.Net.HttpStatusCode.PreconditionFailed)
        {
            _logger.LogWarning(ex,
                "Concurrency conflict updating policy {PolicyId}",
                policy.Id);
            throw new ConcurrencyException("Policy was modified by another process", ex);
        }
    }

    public async Task<IEnumerable<Policy>> GetPoliciesByScopeAsync(
        string scope,
        CancellationToken cancellationToken = default)
    {
        var query = new QueryDefinition(
            "SELECT * FROM c WHERE c.scope = @scope AND c.status = @status")
            .WithParameter("@scope", scope)
            .WithParameter("@status", "active");

        var iterator = _container.GetItemQueryIterator<Policy>(
            query,
            requestOptions: new QueryRequestOptions
            {
                PartitionKey = new PartitionKey(scope),
                MaxItemCount = 100
            });

        var policies = new List<Policy>();
        while (iterator.HasMoreResults)
        {
            var response = await iterator.ReadNextAsync(cancellationToken);
            policies.AddRange(response);
        }

        return policies;
    }
}
```

### Best Practices

✅ **DO**:
- Use optimistic concurrency control (ETags, RowVersion)
- Implement retry logic for transient failures
- Use connection pooling
- Index frequently queried fields
- Use appropriate partition keys (Cosmos DB)
- Implement caching for read-heavy workloads

❌ **DON'T**:
- Share database credentials across services (use Managed Identity)
- Perform long-running transactions
- Query without filters on large tables
- Ignore concurrency conflicts

---

## Pattern 5: Authentication & Authorization

### Overview

Secure service-to-service authentication using Azure AD and Managed Identity with RBAC.

**When to Use**:
- All inter-service communication
- User authentication flows
- API access control

### Architecture

```
┌─────────────┐                      ┌─────────────┐
│             │  1. Request Token    │             │
│  Service A  │ ──────────────────> │  Azure AD   │
│(Managed ID) │                      │             │
│             │ <────────────────── │             │
└─────────────┘  2. Access Token     └─────────────┘
       │
       │ 3. API Call + Token
       ▼
┌─────────────┐
│             │  4. Validate Token
│  Service B  │  5. Check RBAC
│   (API)     │  6. Return Response
│             │
└─────────────┘
```

### Implementation (.NET 9)

#### API with RBAC

```csharp
// Program.cs - API configuration
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.Identity.Web;

var builder = WebApplication.CreateBuilder(args);

// Add Azure AD authentication
builder.Services.AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddMicrosoftIdentityWebApi(builder.Configuration.GetSection("AzureAd"));

// Add authorization policies
builder.Services.AddAuthorization(options =>
{
    options.AddPolicy("Policy.Read", policy =>
        policy.RequireClaim("http://schemas.microsoft.com/identity/claims/scope", "Policy.Read"));
    
    options.AddPolicy("Policy.Write", policy =>
        policy.RequireClaim("http://schemas.microsoft.com/identity/claims/scope", "Policy.Write"));
    
    options.AddPolicy("Admin", policy =>
        policy.RequireRole("Admin"));
});

var app = builder.Build();

app.UseAuthentication();
app.UseAuthorization();

app.MapControllers();
app.Run();
```

#### Service-to-Service with Managed Identity

```csharp
// HttpClient configuration with Managed Identity
public static class ServiceCollectionExtensions
{
    public static IServiceCollection AddPolicyApiClient(
        this IServiceCollection services,
        IConfiguration configuration)
    {
        services.AddHttpClient<IPolicyApiClient, PolicyApiClient>(client =>
        {
            client.BaseAddress = new Uri(configuration["PolicyApi:BaseUrl"]!);
            client.Timeout = TimeSpan.FromSeconds(30);
        })
        .AddHttpMessageHandler<ManagedIdentityDelegatingHandler>();

        services.AddSingleton<ManagedIdentityDelegatingHandler>();
        services.AddSingleton<TokenCredential>(new DefaultAzureCredential());

        return services;
    }
}

// Managed Identity token handler
public class ManagedIdentityDelegatingHandler : DelegatingHandler
{
    private readonly TokenCredential _credential;
    private readonly string _scope;
    private readonly ILogger<ManagedIdentityDelegatingHandler> _logger;

    public ManagedIdentityDelegatingHandler(
        TokenCredential credential,
        IConfiguration configuration,
        ILogger<ManagedIdentityDelegatingHandler> logger)
    {
        _credential = credential;
        _scope = configuration["PolicyApi:Scope"]!; // e.g., "api://acp/.default"
        _logger = logger;
    }

    protected override async Task<HttpResponseMessage> SendAsync(
        HttpRequestMessage request,
        CancellationToken cancellationToken)
    {
        // Get access token using Managed Identity
        var tokenRequestContext = new TokenRequestContext(new[] { _scope });
        var token = await _credential.GetTokenAsync(tokenRequestContext, cancellationToken);

        // Add token to request
        request.Headers.Authorization = new AuthenticationHeaderValue("Bearer", token.Token);

        _logger.LogDebug("Added authentication token to request");

        return await base.SendAsync(request, cancellationToken);
    }
}
```

### Best Practices

✅ **DO**:
- Use Managed Identity for service-to-service auth
- Implement token caching to reduce Azure AD calls
- Use least privilege principle for scopes
- Validate tokens on every request
- Use HTTPS for all communication
- Implement proper RBAC policies

❌ **DON'T**:
- Hardcode credentials or secrets
- Share access tokens between services
- Use long-lived tokens for service accounts
- Bypass authentication in production

---

## Anti-Patterns to Avoid

### 1. Chatty Communication
❌ **Problem**: Making multiple sequential API calls when one would suffice
✅ **Solution**: Use batch APIs or aggregate data in a single call

### 2. Synchronous Chains
❌ **Problem**: Service A calls B, which calls C, which calls D (blocking cascade)
✅ **Solution**: Use event-driven patterns or async messaging

### 3. Distributed Monolith
❌ **Problem**: Services tightly coupled through shared databases and synchronous calls
✅ **Solution**: Use bounded contexts, async communication, eventual consistency

### 4. Missing Circuit Breakers
❌ **Problem**: Continuing to call failing services, causing cascade failures
✅ **Solution**: Implement circuit breaker pattern with Polly

### 5. No Correlation IDs
❌ **Problem**: Unable to trace requests across services
✅ **Solution**: Generate and propagate correlation IDs in all requests

---

## Pattern Selection Guide

| Scenario | Recommended Pattern | Alternative |
|----------|---------------------|-------------|
| UI needs user data | Request-Response (sync) | - |
| Notify multiple services of event | Event Publishing | - |
| Long-running workflow | Message Queuing | - |
| Shared configuration | Shared State (Database) | Event Grid + Cache |
| Service authentication | Managed Identity + RBAC | - |
| Real-time dashboard | WebSocket + Event Grid | Polling |
| File processing | Message Queue | Event Grid |
| Reporting/Analytics | Shared State (optimized queries) | Data Warehouse |

---

## Monitoring & Observability

### Distributed Tracing

All patterns should implement distributed tracing using Application Insights:

```csharp
// Add correlation ID to all outgoing requests
services.AddApplicationInsightsTelemetry();
services.AddHttpClient("MyClient")
    .AddHttpMessageHandler<CorrelationIdDelegatingHandler>();
```

### Metrics to Track

- **Request-Response**: Latency, error rate, throughput
- **Event Publishing**: Event publish rate, delivery latency, dead-letter rate
- **Message Queuing**: Queue depth, processing time, dead-letter count
- **Shared State**: Query latency, connection pool utilization, deadlock rate

---

## See Also

- [API Contract Registry](../Reference/API-Contracts) - Detailed API documentation
- [Dependency Matrix](Dependency-Matrix) - Service dependencies
- [Version Compatibility](../Reference/Version-Compatibility) - API versioning
- [Security Guidelines](../Governance/Security-Guidelines) - Security best practices

---

**Last Updated**: January 5, 2026  
**Owner**: Architecture Team  
**Status**: ✅ BA-004 Compliant
