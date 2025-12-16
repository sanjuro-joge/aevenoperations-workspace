### Compliance Implementation

#### GDPR Data Protection
```csharp
// Personal data handling with audit trail
public class GdprCompliantDataService
{
    private readonly ILogger<GdprCompliantDataService> _logger;
    private readonly IAuditService _auditService;

    // Data classification attributes
    [AttributeUsage(AttributeTargets.Property)]
    public class PersonalDataAttribute : Attribute
    {
        public string Purpose { get; set; }
        public int RetentionDays { get; set; } = 90;
    }

    public class UserProfile
    {
        public string Id { get; set; }

        [PersonalData(Purpose = "User identification", RetentionDays = 365)]
        public string Email { get; set; }

        [PersonalData(Purpose = "Personalization", RetentionDays = 90)]
        public string Name { get; set; }

        [PersonalData(Purpose = "Contact", RetentionDays = 90)]
        public string PhoneNumber { get; set; }

        public DateTime CreatedAt { get; set; }
        public DateTime? LastAccessedAt { get; set; }
    }

    public async Task<UserProfile> GetUserProfileAsync(string userId, string requestedBy)
    {
        // Audit data access
        await _auditService.LogDataAccessAsync(new DataAccessLog
        {
            DataType = "UserProfile",
            DataId = userId,
            AccessedBy = requestedBy,
            AccessTime = DateTime.UtcNow,
            Purpose = "User profile retrieval",
            LegalBasis = "User consent"
        });

        var profile = await FetchProfileAsync(userId);
        
        // Update last accessed timestamp
        profile.LastAccessedAt = DateTime.UtcNow;

        return profile;
    }

    public async Task DeleteUserDataAsync(string userId, string requestedBy)
    {
        _logger.LogWarning("GDPR data deletion requested for user {UserId} by {RequestedBy}", userId, requestedBy);

        // Audit data deletion
        await _auditService.LogDataDeletionAsync(new DataDeletionLog
        {
            DataType = "UserProfile",
            DataId = userId,
            DeletedBy = requestedBy,
            DeletionTime = DateTime.UtcNow,
            Reason = "User right to erasure (GDPR Article 17)"
        });

        // Perform cascade deletion
        await DeleteProfileAndRelatedDataAsync(userId);

        _logger.LogInformation("User data deleted for {UserId}", userId);
    }

    public async Task ExportUserDataAsync(string userId, string requestedBy)
    {
        // GDPR Article 20: Right to data portability
        await _auditService.LogDataExportAsync(new DataExportLog
        {
            DataType = "UserProfile",
            DataId = userId,
            ExportedBy = requestedBy,
            ExportTime = DateTime.UtcNow
        });

        var allUserData = await GatherAllUserDataAsync(userId);
        
        // Export in machine-readable format (JSON)
        var exportData = JsonSerializer.Serialize(allUserData, new JsonSerializerOptions
        {
            WriteIndented = true
        });

        await StoreExportAsync(userId, exportData);
    }
}
```

#### DORA Operational Resilience
```hcl
# High availability and disaster recovery for DORA compliance
resource "azurerm_mssql_database" "dora_compliant" {
  name                        = "db-ai-control-plane-prod"
  server_id                   = azurerm_mssql_server.main.id
  sku_name                    = "S3"
  max_size_gb                 = 250
  zone_redundant              = true  # High availability within region
  
  # Backup configuration
  short_term_retention_policy {
    retention_days           = 35
    backup_interval_in_hours = 12
  }

  long_term_retention_policy {
    weekly_retention  = "P12W"   # 12 weeks
    monthly_retention = "P12M"   # 12 months
    yearly_retention  = "P5Y"    # 5 years
    week_of_year      = 1
  }

  threat_detection_policy {
    state                      = "Enabled"
    email_account_admins       = true
    email_addresses            = ["security@aevenoperation.com"]
    retention_days             = 90
    storage_endpoint           = azurerm_storage_account.security_logs.primary_blob_endpoint
    storage_account_access_key = azurerm_storage_account.security_logs.primary_access_key
  }

  tags = {
    compliance = "DORA"
    rto        = "1-hour"
    rpo        = "15-minutes"
  }
}

# Geo-replication for disaster recovery
resource "azurerm_mssql_database_failover_group" "dora" {
  name      = "fog-ai-control-plane-prod"
  server_id = azurerm_mssql_server.main.id

  partner_server {
    id = azurerm_mssql_server.secondary.id
  }

  read_write_endpoint_failover_policy {
    mode          = "Automatic"
    grace_minutes = 60  # DORA RTO requirement
  }

  databases = [
    azurerm_mssql_database.dora_compliant.id
  ]

  tags = {
    compliance = "DORA"
  }
}
```

#### NIS2 Cybersecurity Requirements
```hcl
# Network security for NIS2 compliance
resource "azurerm_firewall" "nis2_compliant" {
  name                = "fw-ai-control-plane-prod"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku_name            = "AZFW_VNet"
  sku_tier            = "Premium"  # Premium tier for advanced threat protection

  ip_configuration {
    name                 = "configuration"
    subnet_id            = azurerm_subnet.firewall.id
    public_ip_address_id = azurerm_public_ip.firewall.id
  }

  # Threat intelligence
  threat_intel_mode = "Alert"

  # DNS proxy
  dns_servers = []

  tags = {
    compliance = "NIS2"
  }
}

# DDoS protection (NIS2 requirement)
resource "azurerm_network_ddos_protection_plan" "nis2" {
  name                = "ddos-plan-prod"
  location            = var.location
  resource_group_name = var.resource_group_name

  tags = {
    compliance = "NIS2"
  }
}

# Enable DDoS protection on VNet
resource "azurerm_virtual_network" "nis2_protected" {
  name                = "vnet-ai-control-plane-prod"
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = ["10.0.0.0/16"]

  ddos_protection_plan {
    id     = azurerm_network_ddos_protection_plan.nis2.id
    enable = true
  }

  tags = {
    compliance = "NIS2"
  }
}
```

