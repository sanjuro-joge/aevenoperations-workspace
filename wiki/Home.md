# AI Control Plane Wiki

Welcome to the central knowledge hub for the **AI Control Plane** multi-repository platform. This wiki provides comprehensive documentation, guides, and operational procedures for platform engineers, SREs, and operations teams.

---

## 🚀 Quick Navigation

### Essential Sections

| Section | Purpose | Start Here |
|---------|---------|------------|
| **[Overview](Overview)** | Platform vision and architecture | [Platform Vision](Overview/Platform-Vision) |
| **[Getting Started](Getting-Started)** | Onboarding and setup guides | [Quick Start Guide](Getting-Started/Quick-Start-Guide) |
| **[Architecture](Architecture)** | System design and components | [System Overview](Architecture/System-Overview) |
| **[Operations](Operations)** | Runbooks and troubleshooting | [Runbooks](Operations/Runbooks) |
| **[Governance](Governance)** | Policies and compliance | [Ownership Matrix](Governance/Ownership-Matrix) |
| **[Reference](Reference)** | APIs, CLIs, and schemas | [API Reference](Reference/API-Reference) |
| **[Roadmap](Roadmap)** | Features and changelog | [Current Quarter](Roadmap/Current-Quarter) |

---

## 🎯 Popular Pages

### For New Team Members
- [Prerequisites](Getting-Started/Prerequisites) - Set up your development environment
- [Quick Start Guide](Getting-Started/Quick-Start-Guide) - Get started in 5 minutes
- [Platform Vision](Overview/Platform-Vision) - Understand our goals and strategy
- [Repository Ecosystem](Overview/Repository-Ecosystem) - Multi-repo architecture explained

### For Daily Operations
- [Failure Detection Runbook](Operations/Runbooks/Failure-Detection) - Detect and respond to failures
- [Deployment Orchestration](Operations/Runbooks/Deployment-Orchestration) - Deploy across repositories
- [Monitoring Dashboards](Operations/Monitoring-Dashboards) - Track platform health
- [Common Issues](Operations/Troubleshooting/Common-Issues) - Troubleshoot frequent problems

### For Development
- [Contribution Guide](Governance/Contribution-Guide) - How to contribute
- [CLI Tools](Reference/CLI-Tools) - Command-line reference
- [API Reference](Reference/API-Reference) - REST API documentation
- [Configuration Schemas](Reference/Configuration-Schemas) - Schema reference

### For Governance & Compliance
- [Ownership Matrix](Governance/Ownership-Matrix) - Team responsibilities
- [Compliance Framework](Governance/Compliance-Framework) - GDPR, DORA, NIS2
- [Policy Management](Governance/Policy-Management) - Policy lifecycle
- [Change Management](Governance/Change-Management) - Change control process

---

## 🏗️ Platform Overview

The **AI Control Plane** is a multi-cloud governance and automation platform that provides:

✅ **AI-Powered Governance** - Intelligent policy enforcement and decision-making  
✅ **Multi-Cloud Orchestration** - Unified control across Azure, AWS, and GCP  
✅ **Automated Compliance** - GDPR, DORA, NIS2 compliance monitoring  
✅ **Centralized Operations** - Hub-spoke architecture for repo management  
✅ **Policy Enforcement** - Automated remediation and governance workflows

### Multi-Repository Ecosystem

```
┌─────────────────────────────────────────────────────┐
│   AI Control Plane Workspace (Central Hub)          │
│   • Automation & Orchestration                      │
│   • Centralized Documentation                       │
│   • Repository Management                           │
└─────────────────────────────────────────────────────┘
         │           │           │           │
         ↓           ↓           ↓           ↓
    ┌────────┐  ┌─────────┐ ┌──────┐ ┌─────────────┐
    │Control │  │   AI    │ │  UI  │ │    Docs     │
    │ Plane  │  │Solution │ │      │ │   Service   │
    └────────┘  └─────────┘ └──────┘ └─────────────┘
         │
         ↓
    ┌──────────────┐
    │ VM Patching  │
    │ (Operations) │
    └──────────────┘
```

**Learn more**: [Repository Ecosystem](Overview/Repository-Ecosystem)

---

## 🎓 Learning Paths

### Path 1: Platform Engineer (New Team Member)
1. [Prerequisites](Getting-Started/Prerequisites) - Install required tools
2. [Workspace Setup](Getting-Started/Workspace-Setup) - Clone and configure
3. [Quick Start Guide](Getting-Started/Quick-Start-Guide) - Run your first validation
4. [System Overview](Architecture/System-Overview) - Understand architecture
5. [Common Workflows](Getting-Started/Common-Workflows) - Daily development tasks

### Path 2: SRE / Operations Engineer
1. [Operations Overview](Operations/Overview) - Operations philosophy
2. [Monitoring Dashboards](Operations/Monitoring-Dashboards) - Key metrics
3. [Failure Detection](Operations/Runbooks/Failure-Detection) - Incident response
4. [Troubleshooting Guide](Operations/Troubleshooting) - Solve common issues
5. [Incident Response](Operations/Runbooks/Incident-Response) - Handle incidents

### Path 3: Developer / Contributor
1. [Contribution Guide](Governance/Contribution-Guide) - How to contribute
2. [System Overview](Architecture/System-Overview) - Technical architecture
3. [CLI Tools](Reference/CLI-Tools) - Development tools
4. [API Reference](Reference/API-Reference) - Integration guide
5. [Change Management](Governance/Change-Management) - Change process

---

## 🔍 Find What You Need

### By Task

**I want to...**
- **Deploy a service** → [Deployment Orchestration](Operations/Runbooks/Deployment-Orchestration)
- **Fix a validation failure** → [Common Issues](Operations/Troubleshooting/Common-Issues)
- **Add a new repository** → [Contribution Guide](Governance/Contribution-Guide)
- **Check platform health** → [Monitoring Dashboards](Operations/Monitoring-Dashboards)
- **Understand architecture** → [System Overview](Architecture/System-Overview)
- **Review compliance** → [Compliance Framework](Governance/Compliance-Framework)

### By Role

**I am a...**
- **New Team Member** → [Getting Started](Getting-Started)
- **Platform Engineer** → [Architecture](Architecture) + [Reference](Reference)
- **SRE / Operations** → [Operations](Operations)
- **Governance Lead** → [Governance](Governance)
- **Architect** → [Architecture](Architecture)
- **Product Manager** → [Roadmap](Roadmap)

---

## 📊 Quick Stats

| Metric | Value |
|--------|-------|
| Managed Repositories | 5 |
| Cloud Providers | 3 (Azure, AWS, GCP) |
| Compliance Frameworks | 3 (GDPR, DORA, NIS2) |
| Active Dashboards | 8 |
| Automation Workflows | 15+ |

---

## 💡 Pro Tips

### Navigation Tips
- Use the **search** (top right) to find specific content
- Check **breadcrumbs** at the top of each page to see where you are
- Look for **"See Also"** sections at the bottom of pages for related content
- Bookmark frequently accessed pages in your browser

### Getting Help
- **For operational issues**: Check [Operations/Troubleshooting](Operations/Troubleshooting)
- **For technical questions**: Review [Reference](Reference) section
- **For governance questions**: See [Governance](Governance) section
- **For feature requests**: Visit [Roadmap](Roadmap/Feature-Requests)

### Contributing
- All contributions welcome! See [Contribution Guide](Governance/Contribution-Guide)
- Found outdated content? Create an issue in the workspace repository
- Have a suggestion? Submit a feature request

---

## 📚 External Resources

### Repository Documentation
- [Central Workspace Guide](../CENTRAL_WORKSPACE_GUIDE.md) - Workspace overview
- [Architecture Document](../docs/ARCHITECTURE.md) - Technical architecture
- [Automation Guide](../.automation/AUTOMATION_GUIDE.md) - Automation details

### GitHub Repositories
- [ai-control-plane-workspace](https://github.com/aevenoperation/ai-control-plane-workspace) - Central hub
- [ai-control-plane](https://github.com/aevenoperation/ai-control-plane) - Core platform
- [AISolution](https://github.com/aevenoperation/AISolution) - AI solution
- [vmpatching](https://github.com/aevenoperation/vmpatching) - Operations

---

## 🆘 Need Help?

### Common Starting Points
- **First time here?** → Start with [Quick Start Guide](Getting-Started/Quick-Start-Guide)
- **Looking for a runbook?** → Browse [Operations/Runbooks](Operations/Runbooks)
- **Need API docs?** → Check [Reference/API-Reference](Reference/API-Reference)
- **Want to contribute?** → Read [Governance/Contribution-Guide](Governance/Contribution-Guide)

### Support Contacts
- **Platform questions**: Platform Team
- **Operations issues**: SRE Team
- **Governance questions**: Governance Team
- **General help**: DevOps Team

---

## 📅 Wiki Status

**Last Major Update**: December 16, 2025  
**Total Pages**: 50+  
**Contributors**: Platform, DevOps, SRE, Governance teams  
**Review Cycle**: Quarterly

---

**Ready to get started?** → [Quick Start Guide](Getting-Started/Quick-Start-Guide)  
**Need deep technical details?** → [Architecture Overview](Architecture/System-Overview)  
**Running operations?** → [Operations Runbooks](Operations/Runbooks)

---

*This wiki is maintained collaboratively by all teams. Help us improve it! See [Contribution Guide](Governance/Contribution-Guide).*
