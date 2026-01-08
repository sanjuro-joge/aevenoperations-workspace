# 🚀 Workspace Getting Started Guide

Welcome to the **Aeven Operation Multi-Cloud Workspace**! This guide will help you get started quickly.

## 📁 Workspace Structure

This is a **multi-root workspace** containing 4 integrated projects:

| Project | Description | Primary Language |
|---------|-------------|------------------|
| **AI Control Plane** | Azure AI infrastructure and control systems | Terraform, PowerShell |
| **Documentation Service** | Python-based documentation generation and API | Python |
| **VM Patching (Operations)** | Automated VM patching workflows and operations | PowerShell, GitHub Actions |
| **AISolution** | Enterprise multi-cloud platform (.NET 8.0) | C#, Terraform |

## 🏃 Quick Start (2 Minutes)

### Option 1: Automated Setup (Recommended)

1. **Open the workspace file**:
   ```
   File → Open Workspace from File → aevenoperation.code-workspace
   ```

2. **Run the first-time setup task**:
   - Press `Ctrl+Shift+P` (Windows/Linux) or `Cmd+Shift+P` (Mac)
   - Type: `Tasks: Run Task`
   - Select: `🚀 First-Time Setup (Run Once)`

3. **Follow the prompts** - The setup will:
   - ✅ Verify all prerequisites
   - ✅ Authenticate with Azure
   - ✅ Install dependencies (.NET, Python)
   - ✅ Configure workspace settings

### Option 2: Manual Setup

If you prefer manual setup or the automated setup fails:

1. **Verify prerequisites**:
   ```powershell
   .\AISolution\scripts\verify-prerequisites.ps1
   ```

2. **Authenticate with Azure**:
   ```powershell
   az login --use-device-code
   ```

3. **Install .NET dependencies**:
   ```powershell
   dotnet restore .\AISolution\AISolution.sln
   ```

4. **Setup Python environment** (for Documentation Service):
   ```powershell
   cd control-plane-docs-service
   python -m venv .venv
   # On Windows:
   ./.venv/Scripts/Activate.ps1
   # On Linux/macOS:
   . ./.venv/bin/Activate.ps1
   pip install -r requirements.txt
   ```

## 📋 Prerequisites

Before you begin, ensure you have these tools installed:

| Tool | Minimum Version | Check Command | Installation Link |
|------|----------------|---------------|-------------------|
| **Azure CLI** | 2.0+ | `az --version` | [Install Azure CLI](https://docs.microsoft.com/cli/azure/install-azure-cli) |
| **PowerShell** | 7.0+ | `pwsh --version` | [Install PowerShell](https://github.com/PowerShell/PowerShell#get-powershell) |
| **Git** | Latest | `git --version` | [Install Git](https://git-scm.com/downloads) |
| **.NET SDK** | 8.0+ | `dotnet --version` | [Install .NET](https://dotnet.microsoft.com/download) |
| **Terraform** | 1.0+ | `terraform version` | [Install Terraform](https://www.terraform.io/downloads) |
| **Python** | 3.9+ | `python --version` | [Install Python](https://www.python.org/downloads/) |
| **Docker** | Latest | `docker --version` | [Install Docker](https://docs.docker.com/get-docker/) (Optional) |

## 🎯 Common Tasks

Once setup is complete, use these VS Code tasks:

| Task | Shortcut | Purpose |
|------|----------|---------|
| **🔧 Verify Prerequisites** | Run Task | Check all tools are installed |
| **🔐 Azure Authentication Setup** | Run Task | Login to Azure |
| **🏗️ Build AISolution** | `Ctrl+Shift+B` | Build the .NET solution |
| **🧪 Run Unit Tests** | Run Task | Execute unit tests |
| **📚 Open Documentation Index** | Run Task | View documentation |

To run any task:
1. Press `Ctrl+Shift+P`
2. Type: `Tasks: Run Task`
3. Select the desired task

## 📖 Project-Specific Documentation

### AI Control Plane
- **[QUICKSTART.md](ai-control-plane/QUICKSTART.md)** - Step-by-step deployment guide
- **[DOCUMENTATION_INDEX.md](ai-control-plane/DOCUMENTATION_INDEX.md)** - Complete documentation index
- Primary focus: Azure infrastructure, Terraform modules, automation

### AISolution
- **[README.md](AISolution/README.md)** - Project overview
- **[wiki/PROJECT_REQUIREMENTS.md](AISolution/wiki/PROJECT_REQUIREMENTS.md)** - Requirements and architecture
- **[wiki/presentations/devops-engineering-presentation.md](AISolution/wiki/presentations/devops-engineering-presentation.md)** - DevOps guide
- Primary focus: Multi-cloud platform, .NET 8.0, enterprise features

### Documentation Service
- **[README.md](control-plane-docs-service/README.md)** - Service overview
- **[docs/](control-plane-docs-service/docs/)** - API documentation
- Primary focus: Python API, documentation generation

### VM Patching (Operations)
- **[CONTRIBUTING.md](vmpatching/CONTRIBUTING.md)** - Contribution guidelines
- **[docs/](vmpatching/docs/)** - Operations documentation
- Primary focus: Automated patching, operations workflows

## 🔐 Azure Configuration

### Subscription & Tenant
The workspace is configured for:
- **Tenant ID**: `<your-azure-tenant-id>`
- **Subscription ID**: `<your-azure-subscription-id>`
- **Default Region**: `<your-default-azure-region>`

### Environments
4 environments are configured:
- **01-dev** - Development
- **02-test** - Testing
- **03-stage** - Staging
- **04-prod** - Production

Configuration is in `AISolution/azure-config.json`

## 🛠️ Recommended VS Code Extensions

The workspace recommends these extensions (install prompt will appear):

### Essential
- GitHub Copilot & Copilot Chat
- Azure Tools (Terraform, Functions, Resources)
- HashiCorp Terraform

### Language Support
- C# Dev Kit
- Python & Pylance
- PowerShell

### DevOps & Containers
- Docker
- Kubernetes Tools

### Code Quality
- GitLens
- Error Lens
- Markdown Lint

## 🚀 Next Steps

1. **Read the documentation**: Start with QUICKSTART.md and README.md files
2. **Explore the codebase**: Use VS Code's file explorer and search
3. **Run verification**: Execute `🔧 Verify Prerequisites` task
4. **Build the solution**: Press `Ctrl+Shift+B`
5. **Ask GitHub Copilot**: Use Copilot Chat for questions about the codebase

## 💡 Tips & Tricks

### VS Code Shortcuts
- `Ctrl+P` - Quick file open
- `Ctrl+Shift+F` - Search across all projects
- <code>Ctrl+`</code> - Toggle terminal
- `Ctrl+Shift+P` - Command palette
- `F12` - Go to definition
- `Shift+F12` - Find all references

### Terminal Tips
- Use PowerShell 7+ for cross-platform compatibility
- Run scripts from their respective project directories
- If you encounter execution policy issues, prefer using signed scripts or adjusting policies with `-Scope Process -ExecutionPolicy RemoteSigned`

### Azure CLI Shortcuts
```powershell
# Show current account
az account show

# List all subscriptions
az account list -o table

# Set active subscription
az account set --subscription "<subscription-id>"

# Show current resource groups
az group list -o table
```

### Git Workflow
- Create feature branches from `dev` branch
- Follow commit message conventions in CONTRIBUTING.md
- Use pull requests for code review

## 🆘 Troubleshooting

### Setup Issues
**Problem**: Setup task fails with permission errors
**Solution**: Ensure your PowerShell execution policy allows running scripts. Use `Set-ExecutionPolicy -Scope Process -ExecutionPolicy RemoteSigned` if needed.

**Problem**: Azure authentication fails
**Solution**: Run `az login --use-device-code` manually in terminal

**Problem**: .NET restore fails
**Solution**: Clear NuGet cache: `dotnet nuget locals all --clear`

### Build Issues
**Problem**: .NET build fails with missing SDK
**Solution**: Install .NET 8.0 SDK from https://dotnet.microsoft.com/download

**Problem**: Python environment issues
**Solution**: Delete `.venv` folder and recreate: `python -m venv .venv`

### Azure Issues
**Problem**: "Subscription not found" errors
**Solution**: Verify subscription access: `az account list`

**Problem**: Resource provider not registered
**Solution**: Register providers as shown in QUICKSTART.md

## 📞 Getting Help

1. **Check documentation**: Each project has comprehensive docs
2. **Use GitHub Copilot**: Ask questions in Copilot Chat
3. **Review CONTRIBUTING.md**: Contribution guidelines in each project
4. **Search existing issues**: Check project issue trackers

## 🎓 Learning Resources

### Azure
- [Azure Well-Architected Framework](https://docs.microsoft.com/azure/architecture/framework/)
- [Azure CLI Documentation](https://docs.microsoft.com/cli/azure/)

### Terraform
- [Terraform Best Practices](https://www.terraform-best-practices.com/)
- [Azure Provider Documentation](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)

### .NET
- [.NET 8.0 Documentation](https://docs.microsoft.com/dotnet/core/whats-new/dotnet-8)
- [C# Programming Guide](https://docs.microsoft.com/dotnet/csharp/)

### Multi-Cloud
- [Cloud FinOps](https://www.finops.org/)
- [Multi-Cloud Architecture](https://cloud.google.com/architecture/multicloud)

---

**Happy Coding! 🚀**

*Last Updated: January 2026*
*Workspace Version: 1.0.0*
