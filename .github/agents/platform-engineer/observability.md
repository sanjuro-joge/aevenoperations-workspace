### API Observability

#### Structured Logging
```csharp
using Serilog;

// Configure Serilog
builder.Host.UseSerilog((context, configuration) =>
{
    configuration
        .ReadFrom.Configuration(context.Configuration)
        .Enrich.FromLogContext()
        .Enrich.WithProperty("Application", "AI Control Plane API")
        .Enrich.WithProperty("Environment", context.HostingEnvironment.EnvironmentName)
        .WriteTo.Console(new JsonFormatter())
        .WriteTo.ApplicationInsights(
            context.Configuration["ApplicationInsights:ConnectionString"],
            TelemetryConverter.Traces);
});

// Logging middleware
app.Use(async (context, next) =>
{
    var logger = context.RequestServices.GetRequiredService<ILogger<Program>>();
    
    using (logger.BeginScope(new Dictionary<string, object>
    {
        ["TraceId"] = Activity.Current?.Id ?? context.TraceIdentifier,
        ["UserId"] = context.User.Identity?.Name ?? "anonymous",
        ["UserAgent"] = context.Request.Headers.UserAgent.ToString()
    }))
    {
        logger.LogInformation(
            "HTTP {Method} {Path} started",
            context.Request.Method,
            context.Request.Path);

        var sw = Stopwatch.StartNew();
        
        await next();
        
        sw.Stop();

        logger.LogInformation(
            "HTTP {Method} {Path} completed with {StatusCode} in {ElapsedMs}ms",
            context.Request.Method,
            context.Request.Path,
            context.Response.StatusCode,
            sw.ElapsedMilliseconds);
    }
});
```

#### Custom Metrics
```csharp
using System.Diagnostics.Metrics;

public class ApiMetrics
{
    private readonly Meter _meter;
    private readonly Counter<long> _requestCounter;
    private readonly Histogram<double> _requestDuration;
    private readonly Counter<long> _errorCounter;

    public ApiMetrics(IMeterFactory meterFactory)
    {
        _meter = meterFactory.Create("AISolution.ControlPlane.API");
        
        _requestCounter = _meter.CreateCounter<long>(
            "api.requests",
            description: "Total number of API requests");
        
        _requestDuration = _meter.CreateHistogram<double>(
            "api.request.duration",
            unit: "ms",
            description: "API request duration in milliseconds");
        
        _errorCounter = _meter.CreateCounter<long>(
            "api.errors",
            description: "Total number of API errors");
    }

    public void RecordRequest(string endpoint, string method)
    {
        _requestCounter.Add(1, new TagList
        {
            { "endpoint", endpoint },
            { "method", method }
        });
    }

    public void RecordDuration(string endpoint, double durationMs)
    {
        _requestDuration.Record(durationMs, new TagList
        {
            { "endpoint", endpoint }
        });
    }

    public void RecordError(string endpoint, string errorType)
    {
        _errorCounter.Add(1, new TagList
        {
            { "endpoint", endpoint },
            { "error_type", errorType }
        });
    }
}

// Metrics middleware
public class MetricsMiddleware
{
    private readonly RequestDelegate _next;
    private readonly ApiMetrics _metrics;

    public MetricsMiddleware(RequestDelegate next, ApiMetrics metrics)
    {
        _next = next;
        _metrics = metrics;
    }

    public async Task InvokeAsync(HttpContext context)
    {
        var endpoint = context.GetEndpoint()?.DisplayName ?? "unknown";
        var sw = Stopwatch.StartNew();

        _metrics.RecordRequest(endpoint, context.Request.Method);

        try
        {
            await _next(context);
        }
        catch (Exception ex)
        {
            _metrics.RecordError(endpoint, ex.GetType().Name);
            throw;
        }
        finally
        {
            sw.Stop();
            _metrics.RecordDuration(endpoint, sw.Elapsed.TotalMilliseconds);
        }
    }
}
```

