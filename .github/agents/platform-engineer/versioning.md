### API Versioning Strategy

#### URL Versioning (Recommended)
```csharp
// Version 1
app.MapGroup("/api/v1/resources")
    .WithApiVersionSet()
    .HasApiVersion(1.0)
    .MapResourceEndpoints();

// Version 2 (with breaking changes)
app.MapGroup("/api/v2/resources")
    .WithApiVersionSet()
    .HasApiVersion(2.0)
    .MapResourceEndpointsV2();
```

#### Header Versioning (Alternative)
```csharp
builder.Services.AddApiVersioning(options =>
{
    options.ApiVersionReader = new HeaderApiVersionReader("X-API-Version");
    options.DefaultApiVersion = new ApiVersion(1, 0);
    options.AssumeDefaultVersionWhenUnspecified = true;
});
```

#### Deprecation Notice
```csharp
app.MapGet("/api/v1/legacy-endpoint", () =>
{
    return Results.Ok(new
    {
        Message = "This endpoint is deprecated",
        DeprecationDate = "2026-03-01",
        Alternative = "/api/v2/new-endpoint",
        Data = []
    });
})
.WithMetadata(new ApiDeprecationMetadata
{
    IsDeprecated = true,
    SunsetDate = new DateTime(2026, 3, 1),
    Alternative = "/api/v2/new-endpoint"
});
```
