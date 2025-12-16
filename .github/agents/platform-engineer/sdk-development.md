### SDK Development

#### Client Library Design
```csharp
// NuGet package: AISolution.Client
namespace AISolution.Client;

/// <summary>
/// Client for interacting with the AI Control Plane API
/// </summary>
public class ControlPlaneClient : IDisposable
{
    private readonly HttpClient _httpClient;
    private readonly ControlPlaneClientOptions _options;
    private readonly ILogger<ControlPlaneClient> _logger;

    public ControlPlaneClient(
        HttpClient httpClient,
        ControlPlaneClientOptions options,
        ILogger<ControlPlaneClient>? logger = null)
    {
        _httpClient = httpClient ?? throw new ArgumentNullException(nameof(httpClient));
        _options = options ?? throw new ArgumentNullException(nameof(options));
        _logger = logger ?? NullLogger<ControlPlaneClient>.Instance;

        // Configure base address
        _httpClient.BaseAddress = new Uri(options.BaseUrl);
        
        // Configure authentication
        if (!string.IsNullOrEmpty(options.ApiKey))
        {
            _httpClient.DefaultRequestHeaders.Add("X-API-Key", options.ApiKey);
        }
        
        // Configure default headers
        _httpClient.DefaultRequestHeaders.Add("User-Agent", $"AISolution.Client/{GetVersion()}");
    }

    /// <summary>
    /// Get all resources with optional filtering
    /// </summary>
    public async Task<ApiResponse<IEnumerable<Resource>>> GetResourcesAsync(
        string? cloudProvider = null,
        string? resourceType = null,
        int page = 1,
        int pageSize = 20,
        CancellationToken cancellationToken = default)
    {
        var queryParams = new Dictionary<string, string>
        {
            ["page"] = page.ToString(),
            ["pageSize"] = pageSize.ToString()
        };

        if (!string.IsNullOrEmpty(cloudProvider))
            queryParams["cloudProvider"] = cloudProvider;
        
        if (!string.IsNullOrEmpty(resourceType))
            queryParams["resourceType"] = resourceType;

        var queryString = string.Join("&", queryParams.Select(kvp => $"{kvp.Key}={Uri.EscapeDataString(kvp.Value)}"));
        var requestUri = $"/api/v1/resources?{queryString}";

        _logger.LogDebug("Fetching resources from {Uri}", requestUri);

        var response = await _httpClient.GetAsync(requestUri, cancellationToken);
        
        response.EnsureSuccessStatusCode();

        return await response.Content.ReadFromJsonAsync<ApiResponse<IEnumerable<Resource>>>(cancellationToken)
            ?? throw new InvalidOperationException("Failed to deserialize response");
    }

    /// <summary>
    /// Get a specific resource by ID
    /// </summary>
    public async Task<ApiResponse<Resource>> GetResourceAsync(
        string resourceId,
        CancellationToken cancellationToken = default)
    {
        if (string.IsNullOrWhiteSpace(resourceId))
            throw new ArgumentException("Resource ID cannot be null or empty", nameof(resourceId));

        _logger.LogDebug("Fetching resource {ResourceId}", resourceId);

        var response = await _httpClient.GetAsync($"/api/v1/resources/{resourceId}", cancellationToken);
        
        if (response.StatusCode == System.Net.HttpStatusCode.NotFound)
        {
            return new ApiResponse<Resource>(
                Success: false,
                Data: null,
                Error: $"Resource '{resourceId}' not found",
                TraceId: null
            );
        }

        response.EnsureSuccessStatusCode();

        return await response.Content.ReadFromJsonAsync<ApiResponse<Resource>>(cancellationToken)
            ?? throw new InvalidOperationException("Failed to deserialize response");
    }

    /// <summary>
    /// Create a new resource
    /// </summary>
    public async Task<ApiResponse<Resource>> CreateResourceAsync(
        CreateResourceRequest request,
        CancellationToken cancellationToken = default)
    {
        if (request == null)
            throw new ArgumentNullException(nameof(request));

        _logger.LogInformation("Creating resource {Name} in {CloudProvider}", request.Name, request.CloudProvider);

        var response = await _httpClient.PostAsJsonAsync("/api/v1/resources", request, cancellationToken);
        
        response.EnsureSuccessStatusCode();

        return await response.Content.ReadFromJsonAsync<ApiResponse<Resource>>(cancellationToken)
            ?? throw new InvalidOperationException("Failed to deserialize response");
    }

    public void Dispose()
    {
        _httpClient?.Dispose();
    }

    private static string GetVersion()
    {
        return typeof(ControlPlaneClient).Assembly.GetName().Version?.ToString() ?? "1.0.0";
    }
}

/// <summary>
/// Configuration options for ControlPlaneClient
/// </summary>
public class ControlPlaneClientOptions
{
    /// <summary>
    /// Base URL of the AI Control Plane API
    /// </summary>
    public string BaseUrl { get; set; } = "https://api.aisolution.cloud";

    /// <summary>
    /// API key for authentication (optional if using other auth methods)
    /// </summary>
    public string? ApiKey { get; set; }

    /// <summary>
    /// Retry policy configuration
    /// </summary>
    public RetryPolicyOptions RetryPolicy { get; set; } = new();
}

public class RetryPolicyOptions
{
    public int MaxRetries { get; set; } = 3;
    public TimeSpan InitialDelay { get; set; } = TimeSpan.FromSeconds(1);
    public TimeSpan MaxDelay { get; set; } = TimeSpan.FromSeconds(30);
}
```

#### SDK with Polly Resilience
```csharp
using Polly;
using Polly.Extensions.Http;

public static class ServiceCollectionExtensions
{
    public static IServiceCollection AddControlPlaneClient(
        this IServiceCollection services,
        Action<ControlPlaneClientOptions> configureOptions)
    {
        services.Configure(configureOptions);

        services.AddHttpClient<ControlPlaneClient>()
            .AddPolicyHandler(GetRetryPolicy())
            .AddPolicyHandler(GetCircuitBreakerPolicy());

        return services;
    }

    private static IAsyncPolicy<HttpResponseMessage> GetRetryPolicy()
    {
        return HttpPolicyExtensions
            .HandleTransientHttpError()
            .OrResult(msg => msg.StatusCode == System.Net.HttpStatusCode.TooManyRequests)
            .WaitAndRetryAsync(
                retryCount: 3,
                sleepDurationProvider: retryAttempt => TimeSpan.FromSeconds(Math.Pow(2, retryAttempt)),
                onRetry: (outcome, timespan, retryCount, context) =>
                {
                    // Log retry attempt
                });
    }

    private static IAsyncPolicy<HttpResponseMessage> GetCircuitBreakerPolicy()
    {
        return HttpPolicyExtensions
            .HandleTransientHttpError()
            .CircuitBreakerAsync(
                handledEventsAllowedBeforeBreaking: 5,
                durationOfBreak: TimeSpan.FromSeconds(30),
                onBreak: (outcome, duration) =>
                {
                    // Log circuit breaker opened
                },
                onReset: () =>
                {
                    // Log circuit breaker reset
                });
    }
}

// Usage in consumer application
var builder = WebApplication.CreateBuilder(args);

builder.Services.AddControlPlaneClient(options =>
{
    options.BaseUrl = builder.Configuration["ControlPlane:BaseUrl"] ?? "https://api.aisolution.cloud";
    options.ApiKey = builder.Configuration["ControlPlane:ApiKey"];
});

var app = builder.Build();

// Inject and use client
app.MapGet("/my-resources", async (ControlPlaneClient client) =>
{
    var response = await client.GetResourcesAsync(cloudProvider: "Azure");
    return Results.Ok(response);
});
```

