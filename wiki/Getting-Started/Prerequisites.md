# Prerequisites

**Navigation**: [Home](../Home) > [Getting Started](../Getting-Started) > Prerequisites

## Overview

Before you begin working with the AI Control Plane platform, ensure you have the required tools, access, and configuration in place.

## Required Software

### Development Tools
- **Git** (v2.40+) - Version control
- **PowerShell** (v7.0+) - Automation scripts
- **Visual Studio Code** (latest) - Recommended IDE
- **.NET SDK** (v9.0) - For .NET development

### Cloud Tools
- **Azure CLI** (v2.50+) - Azure command-line interface
- **Terraform** (v1.5+) - Infrastructure as Code
- **Docker** (v24.0+) - Container management

## Required Access

### GitHub Access
- Access to `aevenoperation` organization
- Read access to all repositories
- Write access for contributions

### Azure Access
- Azure subscription access
- Contributor role for development resources
- Reader role for production resources

### Cloud Provider Access (Optional)
- AWS account (for AWS development)
- GCP account (for GCP development)

## Configuration Steps

### 1. Install Required Tools

```bash
# Install Azure CLI
curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash

# Install PowerShell 7
wget https://packages.microsoft.com/config/ubuntu/20.04/packages-microsoft-prod.deb
sudo dpkg -i packages-microsoft-prod.deb
sudo apt-get update
sudo apt-get install -y powershell

# Install Terraform
wget https://releases.hashicorp.com/terraform/1.5.0/terraform_1.5.0_linux_amd64.zip
unzip terraform_1.5.0_linux_amd64.zip
sudo mv terraform /usr/local/bin/
```

### 2. Authenticate with Azure

```bash
# Login to Azure
az login

# Set default subscription
az account set --subscription "your-subscription-id"

# Verify authentication
az account show
```

### 3. Configure GitHub Access

```bash
# Generate SSH key
ssh-keygen -t ed25519 -C "your.email@example.com"

# Add SSH key to GitHub
cat ~/.ssh/id_ed25519.pub
# Copy and add to GitHub Settings > SSH Keys
```

## Verification

### Verify Installation

```powershell
# Check PowerShell version
$PSVersionTable.PSVersion

# Check Azure CLI
az --version

# Check Terraform
terraform version

# Check Git
git --version
```

## See Also

- [Quick Start Guide](Quick-Start-Guide) - Next steps
- [Workspace Setup](Workspace-Setup) - Environment configuration
- [Common Issues](../Operations/Troubleshooting/Common-Issues) - Troubleshooting

---

**Last Updated**: December 16, 2025  
**Owner**: DevOps Team
