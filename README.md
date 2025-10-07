# AI Control Plane Workspace

[![Repository](https://img.shields.io/badge/repo-ai--control--plane--workspace-purple?style=flat-square)](https://github.com/aevenoperation/ai-control-plane-workspace)
[![Type](https://img.shields.io/badge/type-workspace-blue?style=flat-square)](.)
[![Visibility](https://img.shields.io/badge/visibility-internal-orange?style=flat-square)](.)

> Workspace management and tooling for the AI Control Plane multi-repository ecosystem

This repository contains workspace configuration, validation scripts, and documentation for managing the AI Control Plane ecosystem, which consists of multiple related repositories.

## Repository Structure

```
3RDNODE/
├── vmpatching/                    # VM Patching Operations & Infrastructure
├── ai-control-plane/              # AI Solution Control Plane
├── control-plane-docs-service/    # Documentation Microservice
├── scripts/                       # Shared automation scripts
└── docs/                          # Cross-repository documentation
```

## Repositories

### 1. **vmpatching**
Main operations repository containing:
- VM patching automation workflows
- Infrastructure as Code (Terraform/Bicep)
- Documentation and runbooks
- GitHub Actions workflows

### 2. **ai-control-plane**
Dedicated repository for AI Solution Control Plane:
- Architecture and governance documentation
- Control plane presentations and diagrams
- Infrastructure templates
- Deployment automation

### 3. **control-plane-docs-service**
Microservice for documentation conversion:
- FastAPI REST API for document conversion
- CLI tool for local development
- Converts Markdown + Mermaid to PDF/DOCX
- Docker containerized for deployment

## Getting Started

### Clone All Repositories
```powershell
.\scripts\clone-all.ps1
```

### Open in VS Code
```powershell
code 3rdnode-control-plane.code-workspace
```

This opens all three repositories in a single VS Code workspace.

## Development Workflow

### Working Across Multiple Repos

1. **Use the VS Code Workspace** - All repos visible in one window
2. **Git Operations** - Each repo has its own Git history
3. **Cross-Repository Changes** - Coordinate via issues and PRs

### Common Tasks

#### Update All Repositories
```powershell
# From 3RDNODE directory
Get-ChildItem -Directory | Where-Object { Test-Path (Join-Path $_.FullName ".git") } | ForEach-Object {
    Push-Location $_.FullName
    Write-Host "Updating $($_.Name)..." -ForegroundColor Cyan
    git pull
    Pop-Location
}
```

#### Check Status Across All Repos
```powershell
Get-ChildItem -Directory | Where-Object { Test-Path (Join-Path $_.FullName ".git") } | ForEach-Object {
    Push-Location $_.FullName
    Write-Host "`n=== $($_.Name) ===" -ForegroundColor Yellow
    git status -s
    Pop-Location
}
```

## Repository Relationships

```mermaid
graph TD
    A[vmpatching] -->|Source for| B[ai-control-plane]
    B -->|Uses| C[control-plane-docs-service]
    A -->|CI/CD Workflows| C
    
    style A fill:#e1f5ff
    style B fill:#fff4e1
    style C fill:#e8f5e9
```

## 🔐 Ensuring You're in the Correct Repository

### Repository Identity Files
Each repository contains a `.repo-info.json` file with metadata:
```powershell
# Check which repository you're in
Get-Content .repo-info.json | ConvertFrom-Json | Select-Object -ExpandProperty repository
```

### Validation Script
Verify you're in the correct repository:
```powershell
# From any repository
..\scripts\Confirm-Repository.ps1

# With validation
..\scripts\Confirm-Repository.ps1 -ExpectedRepo "ai-control-plane"
```

### Git Hooks (Auto-Context)
Install Git hooks to show repository context automatically:
```powershell
# From 3RDNODE directory
.\scripts\Install-GitHooks.ps1
```

This adds hooks that display:
- Repository name on every commit
- Repository type on branch checkout
- Color-coded context in terminal

### PowerShell Prompt Enhancement
Add repository name to your PowerShell prompt:
```powershell
# Add to your PowerShell profile
. C:\Users\joge\source\repos\3RDNODE\scripts\Set-RepoPrompt.ps1
```

You'll see prompts like:
```
[ai-control-plane @ main] PS C:\...\ai-control-plane>
[vmpatching @ feature/new-feature] PS C:\...\vmpatching>
[control-plane-docs-service @ develop] PS C:\...\control-plane-docs-service>
```

### Visual Indicators
Each repository README has:
- 🏷️ **Badge** showing repository name (color-coded)
- ⚠️ **Warning banner** with links to related repositories
- 📋 **Purpose statement** to clarify scope

## Best Practices

### ✅ DO
- Keep each repository focused on a single responsibility
- Use the workspace file for multi-repo development
- Coordinate breaking changes via issues
- Tag releases consistently across repos
- Document cross-repository dependencies

### ❌ DON'T
- Duplicate code between repositories (use packages/libraries)
- Create circular dependencies
- Make breaking changes without coordination
- Mix unrelated concerns in one repository

## Branching Strategy

Each repository follows the same branching model:
- `main` - Production-ready code
- `develop` - Integration branch (if needed)
- `feature/*` - New features
- `fix/*` - Bug fixes
- `copilot/*` - AI-assisted development

## CI/CD Integration

- **vmpatching**: GitHub Actions for infrastructure deployment
- **ai-control-plane**: Documentation publishing workflows
- **control-plane-docs-service**: Docker image builds and tests

## Contact

Organization: aevenoperation
Visibility: Internal (accessible to all organization members)
