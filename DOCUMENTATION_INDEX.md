# AI Control Plane - Documentation Index

**Last Updated**: December 17, 2025  
**Purpose**: Complete navigation guide for all platform documentation

---

## 🌐 Quick Navigation

### New to the Platform?
1. 📖 Start with [Team Wiki Home](https://github.com/aevenoperation/ai-control-plane-workspace/wiki) - Overview and quick links
2. 🚀 Read [Quick Start Guide](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Getting-Started/Quick-Start-Guide) - Get running in 5 minutes
3. 🏗️ Review [System Architecture](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Architecture/System-Overview) - Understand the platform
4. 📋 Follow [Workspace Guide](CENTRAL_WORKSPACE_GUIDE.md) - Learn workspace structure

---

## 📚 Documentation Structure

The AI Control Plane documentation is organized into two complementary locations:

### 🌐 Team Wiki (Cross-Repo, Living Documentation)
**Location**: [GitHub Wiki](https://github.com/aevenoperation/ai-control-plane-workspace/wiki)  
**Purpose**: Collaborative knowledge base for operations, governance, and cross-repository information

**Best for**: Runbooks, procedures, getting started, platform overview, governance policies

### 📁 docs/ Directory (Versioned, Repo-Specific)
**Location**: [docs/](docs/) in this repository  
**Purpose**: Technical documentation tied to code versions and repository implementation

**Best for**: Architecture details, automation guides, technical specifications, planning documents

---

## 🌐 Team Wiki Structure

### [Overview](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Overview)
Platform introduction and strategic vision
- [Platform Vision](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Overview/Platform-Vision) - Strategic objectives and value proposition
- [Multi-Cloud Strategy](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Overview/Multi-Cloud-Strategy) - Cloud provider approach

### [Getting Started](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Getting-Started)
Onboarding guides and quick wins
- [Prerequisites](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Getting-Started/Prerequisites) - Required tools and access
- [Quick Start Guide](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Getting-Started/Quick-Start-Guide) - 5-minute setup
- [Workspace Setup](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Getting-Started-Workspace-Setup) - Workspace configuration guide

### [Architecture](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Architecture)
System design and technical architecture
- [System Overview](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Architecture/System-Overview) - High-level architecture
- [Component Model](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Architecture/Component-Model) - Component breakdown

### [Operations](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Operations)
Runbooks, monitoring, and operational procedures
- [Runbooks](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Operations#runbooks) - Operational procedures
  - [Failure Detection](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Operations-Runbooks-Failure-Detection) - Automated failure handling
  - [Automation Framework](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Operations-Automation-Framework) - Automation workflows and scripts
- [Troubleshooting](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Operations#troubleshooting) - Common issues and solutions
  - [Common Issues](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Operations-Troubleshooting-Common-Issues)

### [Governance](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Governance)
Policies, standards, and contribution guidelines
- [Contribution Guide](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Governance/Contribution-Guide) - How to contribute
- [Ownership Matrix](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Governance/Ownership-Matrix) - Team ownership

### [Reference](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Reference)
APIs, CLIs, and technical reference
- [API Contracts](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Reference/API-Contracts) - Complete API contract registry
- [API Reference](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Reference/API-Reference) - API documentation
- [Repository Manifest](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Reference-Repository-Manifest) - repos.json schema and usage
- [CLI Tools](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Reference#cli-tools) - Command-line tools

### [Roadmap](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Roadmap)
Features, releases, and changelog
- [Current Quarter](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Roadmap/Current-Quarter) - Active initiatives
- [Changelog](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Roadmap/Changelog) - Release history

---

## 📁 Repository Documentation (docs/)

### Core Architecture & Design
| Document | Description | Location |
|----------|-------------|----------|
| [ARCHITECTURE.md](docs/ARCHITECTURE.md) | Detailed multi-repository architecture | `docs/` |
| [REPOSITORY_GUIDELINES.md](docs/REPOSITORY_GUIDELINES.md) | Repository coordination and dependencies | `docs/` |
| [REPOSITORY_GUIDE.md](docs/REPOSITORY_GUIDE.md) | Repository management guide | `docs/` |

> **Also see**: [System Architecture (Wiki)](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Architecture/System-Overview) for high-level overview

### API Documentation & Contracts
| Document | Description | Location |
|----------|-------------|----------|
| [API Inventory (Phase 1)](docs/api/API-INVENTORY-PHASE1.md) | Complete API inventory across all 5 projects | `docs/api/` |
| [API Inventory JSON](docs/api/api-inventory.json) | Machine-readable structured API inventory | `docs/api/` |
| [Policy API v1](docs/api/policy-api-v1.yaml) | OpenAPI spec for Policy Management API | `docs/api/` |
| [Orchestration API v1](docs/api/orchestration-api-v1.yaml) | OpenAPI spec for Orchestration API | `docs/api/` |
| [Dashboard API v1](docs/api/dashboard-api-v1.yaml) | OpenAPI spec for Dashboard API | `docs/api/` |

> **Also see**: [API Contracts (Wiki)](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Reference/API-Contracts) for detailed API documentation with examples

### Automation & Operations
| Document | Description | Location |
|----------|-------------|----------|
| [GETTING_STARTED.md](docs/GETTING_STARTED.md) | Automation step-by-step guides | `docs/` |
| [.automation/AUTOMATION_GUIDE.md](.automation/AUTOMATION_GUIDE.md) | Detailed automation documentation | `.automation/` |
| [REPOSITORY_VALIDATION_IMPLEMENTATION.md](docs/REPOSITORY_VALIDATION_IMPLEMENTATION.md) | Validation implementation details | `docs/` |

> **Also see**: [Quick Start Guide (Wiki)](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Getting-Started/Quick-Start-Guide) for quick setup

### Planning & Process
| Document | Description | Location |
|----------|-------------|----------|
| [DOCUMENTATION_CONSOLIDATION_PLAN.md](docs/DOCUMENTATION_CONSOLIDATION_PLAN.md) | Documentation strategy | `docs/` |
| [wiki-planning/IA-MAP.md](docs/wiki-planning/IA-MAP.md) | Wiki information architecture | `docs/wiki-planning/` |
| [wiki-planning/MIGRATION-PLAN.md](docs/wiki-planning/MIGRATION-PLAN.md) | Content migration strategy | `docs/wiki-planning/` |

### Workspace & Getting Started
| Document | Description | Location |
|----------|-------------|----------|
| [CENTRAL_WORKSPACE_GUIDE.md](CENTRAL_WORKSPACE_GUIDE.md) | Workspace overview (redirect to wiki) | Root |
| [README.md](README.md) | Repository introduction | Root |

> **Note**: Workspace Guide has been migrated to the wiki. See [Workspace Setup (Wiki)](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Getting-Started-Workspace-Setup)

---

## 🔧 Automation Documentation

### Key Automation Files
| File | Description | Purpose |
|------|-------------|---------|
| [.automation/repos.json](.automation/repos.json) | Repository manifest | **Source of truth** for all managed repositories |
| [.automation/AUTOMATION_GUIDE.md](.automation/AUTOMATION_GUIDE.md) | Automation guide | How automation works across repos |
| [.automation/workflows/](.automation/workflows/) | GitHub Actions | Workflow definitions |
| [.automation/scripts/](.automation/scripts/) | PowerShell scripts | Automation scripts |
| [.automation/configs/](.automation/configs/) | Configuration files | Rules and settings |

### Automation Documentation
| Document | Description | Location |
|----------|-------------|----------|
| [Failure Detection](.automation/docs/FAILURE_DETECTION_IMPLEMENTATION.md) | Automated failure detection (redirect to wiki) | `.automation/docs/` |

> **Note**: Failure Detection documentation has been migrated to the wiki. See [Failure Detection Runbook (Wiki)](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Operations-Runbooks-Failure-Detection)

> **Also see**: 
> - [Automation Framework (Wiki)](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Operations-Automation-Framework) for workflow documentation
> - [Repository Manifest (Wiki)](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Reference-Repository-Manifest) for repos.json schema
> - [Operations Runbooks (Wiki)](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Operations#runbooks) for operational procedures

---

## 🎯 Documentation by Use Case

### "I need to understand the platform"
1. 📖 [Platform Vision (Wiki)](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Overview/Platform-Vision)
2. 🏗️ [System Architecture (Wiki)](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Architecture/System-Overview)
3. 📋 [Repository Guidelines (docs)](docs/REPOSITORY_GUIDELINES.md)

### "I want to get started quickly"
1. 🚀 [Quick Start Guide (Wiki)](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Getting-Started/Quick-Start-Guide)
2. 📋 [Prerequisites (Wiki)](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Getting-Started/Prerequisites)
3. 📁 [Workspace Setup (Wiki)](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Getting-Started-Workspace-Setup)

### "I need to use automation"
1. 🤖 [Getting Started with Automation (docs)](docs/GETTING_STARTED.md)
2. 📖 [Automation Guide](.automation/AUTOMATION_GUIDE.md)
3. 🌐 [Automation Framework (Wiki)](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Operations-Automation-Framework)
4. 📋 [Repository Manifest (Wiki)](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Reference-Repository-Manifest)

### "I'm troubleshooting an issue"
1. 🔍 [Common Issues (Wiki)](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Operations/Troubleshooting/Common-Issues)
2. 📖 [Operations Runbooks (Wiki)](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Operations#runbooks)
3. 🔧 [Failure Detection (Wiki)](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Operations-Runbooks-Failure-Detection)
4. 🤖 [Automation Framework (Wiki)](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Operations-Automation-Framework)

### "I want to contribute"
1. 🤝 [Contribution Guide (Wiki)](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Governance/Contribution-Guide)
2. 📋 [Ownership Matrix (Wiki)](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Governance/Ownership-Matrix)
3. 📖 [Repository Guidelines (docs)](docs/REPOSITORY_GUIDELINES.md)

### "I need API/CLI reference"
1. 📋 [API Inventory (Phase 1)](docs/api/API-INVENTORY-PHASE1.md) - Complete inventory of all 23 APIs
2. 📖 [API Contracts (Wiki)](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Reference/API-Contracts) - Detailed API contracts
3. 🔧 [API Reference (Wiki)](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Reference/API-Reference) - API documentation
4. 📋 [CLI Tools (Wiki)](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Reference#cli-tools) - Command-line tools
5. 🔍 [Validation CLI (Wiki)](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Reference/CLI-Tools/Validation-CLI) - Validation tools

---

## 📊 Documentation Principles

### Content Location Strategy

**Wiki** (Living, Cross-Repo):
- ✅ Operations runbooks and procedures
- ✅ Getting started and onboarding
- ✅ Governance policies and standards
- ✅ Platform vision and strategy
- ✅ Troubleshooting guides
- ✅ API and CLI reference

**docs/** (Versioned, Repo-Specific):
- ✅ Technical architecture details
- ✅ Implementation specifications
- ✅ Automation guides and scripts
- ✅ Repository coordination
- ✅ Planning and design documents
- ✅ Build and deployment configs

### Mirrored Content

Some high-value content exists in both locations:
- **Platform Overview**: README.md ↔ Wiki Overview
- **Architecture**: docs/ARCHITECTURE.md ↔ Wiki Architecture
- **Getting Started**: docs/GETTING_STARTED.md ↔ Wiki Quick Start

> 💡 **Tip**: Wiki version is typically more current for operational content

---

## 🔗 External Resources

### Related Repositories
- [ai-control-plane](https://github.com/aevenoperation/ai-control-plane) - Core governance platform
- [AISolution](https://github.com/aevenoperation/AISolution) - AI solution implementation
- [ai-control-plane-ui](https://github.com/aevenoperation/ai-control-plane-ui) - Control plane UI
- [control-plane-docs-service](https://github.com/aevenoperation/control-plane-docs-service) - Docs service
- [vmpatching](https://github.com/aevenoperation/vmpatching) - VM patching operations

### GitHub Resources
- [GitHub Wiki](https://github.com/aevenoperation/ai-control-plane-workspace/wiki) - Team wiki
- [Issues](https://github.com/aevenoperation/ai-control-plane-workspace/issues) - Track work
- [Pull Requests](https://github.com/aevenoperation/ai-control-plane-workspace/pulls) - Code reviews
- [Actions](https://github.com/aevenoperation/ai-control-plane-workspace/actions) - CI/CD workflows

---

## 🆘 Need Help?

### Quick Links
- 🌐 **[Team Wiki Home](https://github.com/aevenoperation/ai-control-plane-workspace/wiki)** - Start here
- 🔍 **[Common Issues](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Operations/Troubleshooting/Common-Issues)** - Troubleshooting
- 🤝 **[Contribution Guide](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Governance/Contribution-Guide)** - How to help
- 📖 **[Glossary](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Reference#glossary)** - Terms and definitions

### Cannot Find What You Need?
1. Search the [Team Wiki](https://github.com/aevenoperation/ai-control-plane-workspace/wiki)
2. Check this [Documentation Index](DOCUMENTATION_INDEX.md)
3. Review [Common Issues](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Operations/Troubleshooting/Common-Issues)
4. Ask in team channels or create an [Issue](https://github.com/aevenoperation/ai-control-plane-workspace/issues)

---

**Maintained By**: Platform Team  
**Version**: 1.0  
**Related**: [Migration Plan](docs/wiki-planning/MIGRATION-PLAN.md) | [IA Map](docs/wiki-planning/IA-MAP.md)
