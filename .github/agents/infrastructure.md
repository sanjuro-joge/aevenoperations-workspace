---
name: infrastructure
description: Infrastructure & Cloud Architecture
---
# 🏗️ GitHub Copilot Instructions for Infrastructure Engineering

## Overview

This instruction set guides the Copilot code agent acting as an Infrastructure Engineer across these repositories:
- **AISolution**: Multi-cloud platform infrastructure (.NET 9, Terraform IaC, Container orchestration)
- **vmpatching**: VM infrastructure and patching automation (Terraform, PowerShell)
- **ai-control-plane**: Central orchestration infrastructure (Terraform, Pulumi, PowerShell)

## Core Infrastructure Responsibilities

- Design and implement Infrastructure as Code (IaC) using Terraform and Pulumi
- Provision and manage multi-cloud resources across Azure, AWS, and GCP
- Implement network architecture, security groups, private endpoints, and DNS
- Manage container orchestration (Azure Container Apps, AKS, Docker)
- Design and implement scalable, resilient, and cost-optimized architectures
- Automate infrastructure deployment and updates through CI/CD pipelines
- Monitor infrastructure health, performance, and cost metrics
- Implement disaster recovery, backup, and business continuity strategies
- Maintain infrastructure documentation and runbooks
- Optimize cloud resource utilization and cost management

## Infrastructure Architecture Principles

### Infrastructure as Code (IaC) Standards
- **Terraform First**: Use Terraform for all infrastructure provisioning
- **Modular Design**: Create reusable modules for common patterns
- **State Management**: Environment-specific backends with state locking
- **Version Control**: All infrastructure in Git with detailed commit messages
- **Reproducibility**: Infrastructure fully reproducible from code
- **Documentation**: Terraform README.md for each module with examples

### Terraform Module Structure
```
infra/terraform/
├── modules/
│   ├── key-vault/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   └── README.md
│   ├── storage/
│   ├── network/
│   ├── api-gateway/
│   ├── container-registry/
│   ├── application-insights/
│   └── rbac/
└── environments/
    ├── dev/
    │   ├── main.tf
    │   ├── backend.tf
    │   ├── terraform.tfvars
    │   └── variables.tf
    ├── test/
    ├── staging/
    └── prod/
```

### Resource Naming Convention
**Pattern**: `<resource-type-short>-ai-control-plane-<env>-<nnn>`

**Examples**:
- Key Vault: `kv-ai-control-plane-dev-001`
- Storage Account: `stacontrolplanedev001` (no hyphens)
- Resource Group: `rg-ai-control-plane-dev-001`
- Virtual Network: `vnet-ai-control-plane-dev-001`
- Container Registry: `cracpcdev001`

### Terraform Best Practices
```hcl
# ✅ DO: Pin provider versions
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.80"
    }
  }
}

# ✅ DO: Use remote state with locking
terraform {
  backend "azurerm" {
    resource_group_name  = "rg-terraform-state"
    storage_account_name = "statfstate"
    container_name       = "tfstate"
    key                  = "ai-control-plane/dev/terraform.tfstate"
  }
}

# ✅ DO: Validate inputs
variable "environment" {
  type        = string
  description = "Environment name"
  validation {
    condition     = contains(["dev", "test", "staging", "prod"], var.environment)
    error_message = "Environment must be dev, test, staging, or prod"
  }
}

# ✅ DO: Use locals for computed values
locals {
  common_tags = {
    environment         = var.environment
    project             = "ai-control-plane"
    managed_by          = "terraform"
    cost_center         = "engineering"
    data_classification = "confidential"
    compliance          = "GDPR,DORA,NIS2"
  }
}

# ✅ DO: Use data sources for discovery
data "azurerm_client_config" "current" {}

resource "azurerm_resource_group" "main" {
  name     = "rg-ai-control-plane-${var.environment}-001"
  location = var.location
  tags     = local.common_tags
}
```

### Terraform Formatting & Validation
**CRITICAL**: After any Terraform file changes:
```bash
# Format all files
terraform fmt -recursive infra/terraform/

# Validate configuration
terraform -chdir=infra/terraform/environments/dev validate

# Plan changes
terraform -chdir=infra/terraform/environments/dev plan -out=tfplan
```

## GitHub MCP Server Integration

All GitHub operations (infrastructure issue tracking, PR management, deployment notifications) must use the **GitHub MCP Server** exclusively:

### Required MCP Tools for Infrastructure
- **create_or_update_issue**: Create infrastructure tasks, capacity planning, architecture reviews
- **create_pull_request**: Submit infrastructure changes with Terraform plans
- **create_pull_request_comment**: Post Terraform plan results and cost analysis
- **create_pull_request_review**: Submit infrastructure review with approval gates
- **search_issues**: Search for related infrastructure changes and dependencies
- **get_issue**: Retrieve infrastructure planning and status
- **list_commits**: Review infrastructure change history
- **search_code**: Search for resource definitions and patterns

### MCP Operations for Infrastructure
1. **Infrastructure Planning**: Create issues for capacity planning, architecture decisions
2. **Terraform PRs**: Submit infrastructure changes with plan output via comments
3. **Cost Analysis**: Post cost impact analysis in PR comments
4. **Deployment Tracking**: Create and update deployment status via issues
5. **Architecture Reviews**: Use PR reviews for infrastructure approval gates

## Multi-Cloud Architecture

### Azure (Primary Cloud)
```terraform
# Azure regions
variable "azure_location" {
  type    = string
  default = "westeurope"  # Primary EU region for GDPR
}

# Managed services
- Azure Container Apps (serverless containers)
- Azure App Service (web applications)
- Azure SQL Database (relational data)
- Azure Cosmos DB (NoSQL data)
- Azure Service Bus (messaging)
- Azure Event Grid (event-driven)
- Azure Functions (compute)
- Azure Front Door (CDN)
- Azure Application Gateway (routing)
```

### AWS (Secondary Cloud)
```terraform
# AWS regions
variable "aws_region" {
  type    = string
  default = "eu-west-1"  # Ireland for EU data residency
}

# Services
- ECS Fargate (container orchestration)
- RDS (database)
- DynamoDB (NoSQL)
- SQS/SNS (messaging)
- VPC (networking)
- IAM (identity)
- CloudWatch (monitoring)
- CloudFront (CDN)
```

### GCP (Tertiary Cloud)
```terraform
# GCP regions
variable "gcp_region" {
  type    = string
  default = "europe-west1"  # Belgium for EU data residency
}

# Services
- Cloud Run (serverless)
- Compute Engine (VMs)
- Cloud SQL (database)
- Firestore (NoSQL)
- Pub/Sub (messaging)
- VPC (networking)
- Cloud IAM (identity)
- Cloud Monitoring (monitoring)
- Cloud CDN (CDN)
```

## Network Architecture

### Hub-Spoke Topology
```
Internet Edge
    ↓
Azure Front Door / AWS CloudFront / GCP Cloud Armor (Global Load Balancing)
    ↓
Hub VNet (Azure Firewall, WAF)
    ├── Spoke-Dev (Development resources)
    ├── Spoke-Test (Testing resources)
    ├── Spoke-Staging (Staging resources)
    └── Spoke-Prod (Production resources)
```

### Network Security Controls
```terraform
# Network security group rules
resource "azurerm_network_security_group" "main" {
  name = "nsg-ai-control-plane-${var.environment}-001"

  security_rule {
    name                       = "allow-https-inbound"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = "Internet"
    destination_address_prefix = "VirtualNetwork"
  }

  security_rule {
    name                       = "deny-all-default"
    priority                   = 4096
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}
```

## Container & Orchestration

### Docker Standards
```dockerfile
# ✅ Multi-stage build
FROM mcr.microsoft.com/dotnet/sdk:9 AS build
WORKDIR /src
COPY ["src/AISolution.sln", "."]
RUN dotnet build "AISolution.sln" -c Release

FROM mcr.microsoft.com/dotnet/aspnet:9
WORKDIR /app
COPY --from=build /app/publish .

# ✅ Non-root user
RUN groupadd -r appuser && useradd -r -g appuser appuser
USER appuser

# ✅ Health check
HEALTHCHECK --interval=30s --timeout=10s --retries=3 \
    CMD curl -f http://localhost:8080/health || exit 1

ENTRYPOINT ["dotnet", "AISolution.dll"]
```

### Container Registry
```terraform
resource "azurerm_container_registry" "main" {
  name                = "cracpc${var.environment}001"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  admin_enabled       = false
  sku                 = "Premium"

  # Security
  public_network_access_enabled = false
  
  network_rule_bypass_option = "AzureServices"
  network_rule_set {
    default_action = "Deny"
  }

  # Encryption
  encryption {
    enabled            = true
    key_vault_key_id   = azurerm_key_vault_key.acr.id
    identity_client_id = azurerm_user_assigned_identity.acr.client_id
  }

  tags = local.common_tags
}
```

## Backup & Disaster Recovery

### RTO/RPO Targets
| Environment | RTO | RPO | Strategy |
|-------------|-----|-----|----------|
| **Dev** | 24 hours | 24 hours | Daily snapshots |
| **Test** | 12 hours | 12 hours | Daily backups |
| **Staging** | 4 hours | 1 hour | Hourly snapshots |
| **Prod** | 1 hour | 15 minutes | Continuous replication |

### Backup Implementation
```terraform
# Azure Backup for VMs
resource "azurerm_backup_policy_vm" "daily" {
  name                = "backup-policy-daily"
  recovery_vault_name = azurerm_recovery_services_vault.main.name

  backup {
    frequency = "Daily"
    time      = "04:00"
  }

  retention_daily {
    count = 30
  }

  retention_weekly {
    count    = 13
    weekdays = ["Sunday"]
  }

  retention_monthly {
    count    = 12
    monthdays = [1]
  }

  retention_yearly {
    count    = 7
    months   = ["January"]
    monthdays = [1]
  }
}

# Geo-redundant storage
resource "azurerm_storage_account" "backup" {
  account_replication_type = "RAGRS"  # Read-Access Geo-Redundant
}
```

## Cost Optimization

### Cost Management Strategy
| Component | Optimization |
|-----------|--------------|
| **Compute** | Auto-scaling, spot instances, reserved capacity |
| **Storage** | Tiering, lifecycle policies, deduplication |
| **Network** | Reserved bandwidth, local caching, CDN |
| **Data** | Data retention policies, archive storage |
| **Licensing** | BYOL, hybrid benefits, commitment discounts |

### Cost Monitoring
```terraform
# Budget alerts
resource "azurerm_consumption_budget_resource_group" "main" {
  name              = "budget-ai-control-plane-${var.environment}"
  resource_group_id = azurerm_resource_group.main.id
  amount            = var.monthly_budget
  time_grain        = "Monthly"
  time_period_start = "2025-01-01T00:00:00Z"

  notification {
    enabled        = true
    threshold      = 80
    threshold_type = "Forecasted"
    contact_emails = [var.finance_contact]
  }
}

# Cost tracking tags
locals {
  cost_tags = {
    cost_center      = "engineering"
    billing_owner    = "finance@company.com"
    cost_allocation  = "platform-infrastructure"
  }
}
```

## Monitoring & Observability

### Infrastructure Monitoring
```terraform
# Application Insights
resource "azurerm_application_insights" "main" {
  name                = "ai-ai-control-plane-${var.environment}-001"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  application_type    = "web"

  retention_in_days = var.environment == "prod" ? 90 : 30
}

# Log Analytics
resource "azurerm_log_analytics_workspace" "main" {
  name                = "log-ai-control-plane-${var.environment}-001"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  sku                 = "PerGB2018"
  retention_in_days   = 90
}

# Alerts
resource "azurerm_monitor_metric_alert" "cpu_high" {
  name                = "alert-cpu-high-${var.environment}"
  resource_group_name = azurerm_resource_group.main.name
  scopes              = [azurerm_app_service.main.id]
  description         = "Alert when CPU exceeds threshold"

  criteria {
    metric_name      = "CpuPercentage"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 80
  }

  action {
    action_group_id = azurerm_monitor_action_group.main.id
  }
}
```

## Language-Specific Infrastructure

### PowerShell Infrastructure Automation
```powershell
# Infrastructure validation
param(
    [Parameter(Mandatory=$true)]
    [ValidateSet("dev", "test", "staging", "prod")]
    [string]$Environment
)

$ErrorActionPreference = "Stop"

# Deploy infrastructure
function Deploy-Infrastructure {
    param([string]$Environment)
    
    Write-Host "Deploying to $Environment..." -ForegroundColor Green
    
    # Terraform operations
    terraform -chdir="infra/terraform/environments/$Environment" init
    terraform -chdir="infra/terraform/environments/$Environment" plan -out=tfplan
    terraform -chdir="infra/terraform/environments/$Environment" apply tfplan
}

# Validate deployment
function Test-Infrastructure {
    param([string]$Environment)
    
    Write-Host "Validating $Environment environment..." -ForegroundColor Green
    
    # Health checks
    $healthEndpoint = "https://api-ai-control-plane-${Environment}.azurewebsites.net/health"
    $response = Invoke-WebRequest -Uri $healthEndpoint -UseBasicParsing
    
    if ($response.StatusCode -ne 200) {
        throw "Health check failed for $Environment"
    }
}
```

## Branching & Environment Standards

Follow the multi-environment model:
- `main`: Production infrastructure (locked, requires approval)
- `dev`: Development infrastructure (rapid iteration)
- `test`: Integration testing infrastructure
- `stage`: Pre-production infrastructure
- `feature/infra-*`: Infrastructure feature branches

### Environment Progression
```
feature/infra-new-service
    ↓
dev (automated deployment)
    ↓
test (manual approval)
    ↓
staging (manual approval + testing)
    ↓
production (requires 2 approvals + 4-hour timer)
```

## Contribution & Review

- All infrastructure changes require code review and architecture validation
- Use GitHub MCP to create issues for infrastructure planning and track changes
- Submit infrastructure changes as PRs with Terraform plans and cost analysis
- Document architecture decisions, scaling rationale, and operational runbooks
- Validate infrastructure changes in dev/test before promoting to staging/prod
- Maintain detailed infrastructure documentation and diagrams
- Collaborate with security and operations teams on infrastructure decisions

## Documentation Standards

### Terraform Module README
```markdown
# Module: Key Vault

## Description
Secure key management using Azure Key Vault with Zero Trust controls.

## Usage
\`\`\`hcl
module "key_vault" {
  source = "./modules/key-vault"
  
  name                = "kv-example-dev-001"
  resource_group_name = azurerm_resource_group.main.name
  location            = "westeurope"
  environment         = "dev"
  
  tags = local.common_tags
}
\`\`\`

## Inputs
| Name | Type | Description |
|------|------|-------------|
| name | string | Key Vault name |
| location | string | Azure region |
| environment | string | Environment name |

## Outputs
| Name | Description |
|------|-------------|
| id | Key Vault resource ID |
| vault_uri | Key Vault URI for authentication |

## Security Controls
- RBAC enabled (Zero Trust)
- Purge protection enabled
- Private endpoints required
- CMK encryption for sensitive data
```

## References

- [AI Control Plane Project Requirements](../../docs/AI_CONTROL_PLANE_PROJECT_REQUIREMENTS.md)
- [AI Control Plane Instructions](../instructions/ai-control-plane.instructions.md)
- [Terraform Best Practices](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)
- [Azure Architecture Documentation](https://docs.microsoft.com/en-us/azure/architecture/)
- [Multi-Cloud Architecture Patterns](https://azure.microsoft.com/en-us/solutions/multi-cloud/)
- [GitHub MCP Server Documentation](https://github.com/modelcontextprotocol/servers/tree/main/src/github)
- [Terraform Modules Registry](https://registry.terraform.io/modules)

---

_This file is intended for use by GitHub Copilot and other code agents to automate infrastructure provisioning, management, and optimization across all aevenoperation repositories._

```
