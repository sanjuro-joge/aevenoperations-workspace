### ASP.NET Core Minimal APIs

#### Basic API Structure
```csharp
using Microsoft.AspNetCore.Mvc;

var builder = WebApplication.CreateBuilder(args);

// API versioning
builder.Services.AddApiVersioning(options =>
{
    options.DefaultApiVersion = new ApiVersion(1, 0);
    options.ReportApiVersions = true;
    options.AssumeDefaultVersionWhenUnspecified = true;
    options.ApiVersionReader = new UrlSegmentApiVersionReader();
});

// OpenAPI/Swagger
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen(options =>
{
    options.SwaggerDoc("v1", new OpenApiInfo
    {
        Title = "AI Control Plane API",
        Version = "v1",
        Description = "Multi-cloud governance and automation platform",
        Contact = new OpenApiContact
        {
            Name = "Platform Team",
            Email = "platform@aevenoperation.com"
        }
    });
    
    // Include XML comments
    var xmlFile = $"{Assembly.GetExecutingAssembly().GetName().Name}.xml";
    var xmlPath = Path.Combine(AppContext.BaseDirectory, xmlFile);
    options.IncludeXmlComments(xmlPath);
});

// CORS for frontend applications
builder.Services.AddCors(options =>
{
    options.AddPolicy("AllowWebApp", policy =>
    {
        policy.WithOrigins("https://app.aisolution.cloud")
              .AllowAnyMethod()
              .AllowAnyHeader()
              .AllowCredentials();
    });
});

// Rate limiting
builder.Services.AddRateLimiter(options =>
{
    options.GlobalLimiter = PartitionedRateLimiter.Create<HttpContext, string>(context =>
    {
        return RateLimitPartition.GetFixedWindowLimiter(
            partitionKey: context.User.Identity?.Name ?? context.Request.Headers.Host.ToString(),
            factory: partition => new FixedWindowRateLimiterOptions
            {
                AutoReplenishment = true,
                PermitLimit = 100,
                Window = TimeSpan.FromMinutes(1)
            });
    });
});

var app = builder.Build();

// Middleware pipeline
app.UseSwagger();
app.UseSwaggerUI(options =>
{
    options.SwaggerEndpoint("/swagger/v1/swagger.json", "AI Control Plane API v1");
    options.RoutePrefix = string.Empty;  // Serve at root
});

app.UseCors("AllowWebApp");
app.UseRateLimiter();
app.UseAuthentication();
app.UseAuthorization();

// API route groups
app.MapGroup("/api/v1/resources")
    .WithName("Resources")
    .WithTags("Resources")
    .WithOpenApi()
    .MapResourceEndpoints();

app.MapGroup("/api/v1/governance")
    .WithName("Governance")
    .WithTags("Governance")
    .WithOpenApi()
    .MapGovernanceEndpoints();

app.Run();
```

#### Resource Endpoint Pattern
```csharp
public static class ResourceEndpoints
{
    public static RouteGroupBuilder MapResourceEndpoints(this RouteGroupBuilder group)
    {
        // GET /api/v1/resources - List all resources
        group.MapGet("/", GetResourcesAsync)
            .WithName("GetResources")
            .WithSummary("List all resources across cloud providers")
            .Produces<ApiResponse<IEnumerable<Resource>>>(StatusCodes.Status200OK)
            .Produces<ApiResponse<object>>(StatusCodes.Status500InternalServerError);

        // GET /api/v1/resources/{id} - Get specific resource
        group.MapGet("/{id}", GetResourceAsync)
            .WithName("GetResource")
            .WithSummary("Get a specific resource by ID")
            .Produces<ApiResponse<Resource>>(StatusCodes.Status200OK)
            .Produces<ApiResponse<object>>(StatusCodes.Status404NotFound);

        // POST /api/v1/resources - Create resource
        group.MapPost("/", CreateResourceAsync)
            .WithName("CreateResource")
            .WithSummary("Create a new resource")
            .Produces<ApiResponse<Resource>>(StatusCodes.Status201Created)
            .Produces<ApiResponse<object>>(StatusCodes.Status400BadRequest);

        // PUT /api/v1/resources/{id} - Update resource
        group.MapPut("/{id}", UpdateResourceAsync)
            .WithName("UpdateResource")
            .WithSummary("Update an existing resource")
            .Produces<ApiResponse<Resource>>(StatusCodes.Status200OK)
            .Produces<ApiResponse<object>>(StatusCodes.Status404NotFound);

        // DELETE /api/v1/resources/{id} - Delete resource
        group.MapDelete("/{id}", DeleteResourceAsync)
            .WithName("DeleteResource")
            .WithSummary("Delete a resource")
            .Produces(StatusCodes.Status204NoContent)
            .Produces<ApiResponse<object>>(StatusCodes.Status404NotFound);

        return group;
    }

    private static async Task<IResult> GetResourcesAsync(
        IResourceService resourceService,
        [FromQuery] string? cloudProvider = null,
        [FromQuery] string? resourceType = null,
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = 20,
        CancellationToken cancellationToken = default)
    {
        var resources = await resourceService.GetResourcesAsync(
            cloudProvider, 
            resourceType, 
            page, 
            pageSize, 
            cancellationToken);

        return Results.Ok(new ApiResponse<IEnumerable<Resource>>(
            Success: true,
            Data: resources,
            Error: null,
            TraceId: Activity.Current?.Id
        ));
    }

    private static async Task<IResult> GetResourceAsync(
        string id,
        IResourceService resourceService,
        CancellationToken cancellationToken)
    {
        var resource = await resourceService.GetResourceByIdAsync(id, cancellationToken);
        
        if (resource is null)
        {
            return Results.NotFound(new ApiResponse<object>(
                Success: false,
                Data: null,
                Error: $"Resource with ID '{id}' not found",
                TraceId: Activity.Current?.Id
            ));
        }

        return Results.Ok(new ApiResponse<Resource>(
            Success: true,
            Data: resource,
            Error: null,
            TraceId: Activity.Current?.Id
        ));
    }

    private static async Task<IResult> CreateResourceAsync(
        CreateResourceRequest request,
        IResourceService resourceService,
        IValidator<CreateResourceRequest> validator,
        CancellationToken cancellationToken)
    {
        // Validate request
        var validationResult = await validator.ValidateAsync(request, cancellationToken);
        if (!validationResult.IsValid)
        {
            return Results.BadRequest(new ApiResponse<object>(
                Success: false,
                Data: validationResult.Errors,
                Error: "Validation failed",
                TraceId: Activity.Current?.Id
            ));
        }

        var resource = await resourceService.CreateResourceAsync(request, cancellationToken);

        return Results.Created(
            $"/api/v1/resources/{resource.Id}",
            new ApiResponse<Resource>(
                Success: true,
                Data: resource,
                Error: null,
                TraceId: Activity.Current?.Id
            ));
    }
}

// Consistent response format
public record ApiResponse<T>(
    bool Success,
    T? Data,
    string? Error,
    string? TraceId
);

// Request/Response DTOs
public record CreateResourceRequest(
    string Name,
    string CloudProvider,
    string ResourceType,
    Dictionary<string, object> Properties
);

public record Resource(
    string Id,
    string Name,
    string CloudProvider,
    string ResourceType,
    ResourceStatus Status,
    Dictionary<string, object> Properties,
    DateTime CreatedAt,
    DateTime UpdatedAt
);

public enum ResourceStatus
{
    Active,
    Inactive,
    Error,
    Provisioning
}
```

#### Request Validation
```csharp
using FluentValidation;

public class CreateResourceRequestValidator : AbstractValidator<CreateResourceRequest>
{
    public CreateResourceRequestValidator()
    {
        RuleFor(x => x.Name)
            .NotEmpty()
            .MaximumLength(100)
            .WithMessage("Resource name must be between 1 and 100 characters");

        RuleFor(x => x.CloudProvider)
            .NotEmpty()
            .Must(BeValidCloudProvider)
            .WithMessage("Cloud provider must be one of: Azure, AWS, GCP");

        RuleFor(x => x.ResourceType)
            .NotEmpty()
            .WithMessage("Resource type is required");

        RuleFor(x => x.Properties)
            .NotNull()
            .WithMessage("Properties cannot be null");
    }

    private bool BeValidCloudProvider(string provider)
    {
        return new[] { "Azure", "AWS", "GCP" }.Contains(provider, StringComparer.OrdinalIgnoreCase);
    }
}
```

