### Secrets Management

#### Azure Key Vault Best Practices
```csharp
// Using managed identity with Key Vault
using Azure.Identity;
using Azure.Security.KeyVault.Secrets;

public class SecureConfigurationService
{
    private readonly SecretClient _secretClient;
    private readonly ILogger<SecureConfigurationService> _logger;
    private readonly IMemoryCache _cache;

    public SecureConfigurationService(
        IConfiguration configuration,
        ILogger<SecureConfigurationService> logger,
        IMemoryCache cache)
    {
        var keyVaultUrl = configuration["KeyVault:Url"] 
            ?? throw new InvalidOperationException("Key Vault URL not configured");

        // Use DefaultAzureCredential for automatic credential chain
        // (Managed Identity in production, Azure CLI in dev)
        var credential = new DefaultAzureCredential();
        _secretClient = new SecretClient(new Uri(keyVaultUrl), credential);
        _logger = logger;
        _cache = cache;
    }

    public async Task<string> GetSecretAsync(string secretName, CancellationToken cancellationToken = default)
    {
        // Check cache first
        if (_cache.TryGetValue(secretName, out string? cachedValue))
        {
            return cachedValue!;
        }

        try
        {
            _logger.LogInformation("Fetching secret {SecretName} from Key Vault", secretName);

            var secret = await _secretClient.GetSecretAsync(secretName, cancellationToken: cancellationToken);

            // Cache for 5 minutes
            _cache.Set(secretName, secret.Value.Value, TimeSpan.FromMinutes(5));

            return secret.Value.Value;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to retrieve secret {SecretName}", secretName);
            throw;
        }
    }

    public async Task<T> GetSecretAsAsync<T>(string secretName, CancellationToken cancellationToken = default)
    {
        var secretValue = await GetSecretAsync(secretName, cancellationToken);
        
        try
        {
            return JsonSerializer.Deserialize<T>(secretValue)
                ?? throw new InvalidOperationException($"Failed to deserialize secret {secretName}");
        }
        catch (JsonException ex)
        {
            _logger.LogError(ex, "Failed to deserialize secret {SecretName} as {Type}", secretName, typeof(T).Name);
            throw;
        }
    }
}

// Rotation-aware configuration
public class SecretRotationService : BackgroundService
{
    private readonly SecureConfigurationService _secretService;
    private readonly ILogger<SecretRotationService> _logger;

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        while (!stoppingToken.IsCancellationRequested)
        {
            try
            {
                // Check for secret rotation every hour
                await Task.Delay(TimeSpan.FromHours(1), stoppingToken);

                // Refresh critical secrets
                await RefreshSecretsAsync(stoppingToken);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error in secret rotation service");
            }
        }
    }

    private async Task RefreshSecretsAsync(CancellationToken cancellationToken)
    {
        // Force refresh of cached secrets
        var criticalSecrets = new[] { "database-connection", "api-key", "jwt-secret" };

        foreach (var secretName in criticalSecrets)
        {
            await _secretService.GetSecretAsync(secretName, cancellationToken);
        }
    }
}
```

