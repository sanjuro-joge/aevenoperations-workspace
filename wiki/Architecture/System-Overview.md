# AI Control Plane - Centralized Architecture

> **Source**: This content is mirrored from [docs/ARCHITECTURE.md](../blob/main/docs/ARCHITECTURE.md)
> **Last Synced**: 2026-01-05



> **Also available**: [System Architecture (Wiki)](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Architecture/System-Overview) - High-level overview  
> **Note**: This document provides detailed multi-repository architecture. For operational overview, see the wiki version.

## System Overview

The AI Control Plane is organized as a **multi-repository ecosystem** with centralized governance and automation:

```
┌─────────────────────────────────────────────────────────┐
│   AI Control Plane Workspace (Central Hub)              │
│   ├── Automation & Orchestration (.automation/)         │
│   ├── Centralized Documentation                         │
│   ├── Team Wiki                                         │
│   └── Repository Manifest (repos.json)                  │
└─────────────────────────────────────────────────────────┘
         │           │           │           │
         ↓           ↓           ↓           ↓
    ┌─────────┐ ┌─────────┐ ┌──────┐ ┌──────────────┐
    │ Control │ │   AI    │ │  UI  │ │ Docs Service │
    │ Plane   │ │Solution │ │      │ │              │
    └─────────┘ └─────────┘ └──────┘ └──────────────┘
         │
         ↓
    ┌──────────────┐
    │  VM Patching │
    │ (Operations) │
    └──────────────┘
```

## Repository Tiers

### Tier 1: Core Platform (ai-control-plane)
- **Purpose**: Central governance, policy enforcement, multi-cloud orchestration
- **Responsibilities**:
  - AI-powered governance decisions
  - Policy management and enforcement
  - Multi-cloud coordination
  - Control plane documentation
- **Dependencies**: None (foundational)

### Tier 2: Solutions (AISolution)
- **Purpose**: AI solution implementation and deployment
- **Responsibilities**:
  - AI model implementation
  - Solution architecture
  - Deployment automation
- **Dependencies**: ai-control-plane (core governance)

### Tier 3: Services
- **ai-control-plane-ui**: User interface and dashboard
  - Depends on: ai-control-plane
- **control-plane-docs-service**: Documentation microservice
  - Depends on: None (independent)

### Tier 4: Operations (vmpatching)
- **Purpose**: VM patching and infrastructure operations
- **Responsibilities**:
  - Automated VM patching
  - Infrastructure management
  - Runbook automation
- **Dependencies**: None

## Automation Architecture

The workspace automation system provides:

### 1. **Validation Workflow**
- Runs: On push, scheduled daily
- Validates: Repository structure, dependencies, configuration
- Output: Validation report with status

### 2. **Synchronization Workflow**
- Runs: Scheduled daily
- Syncs: Documentation, configurations, shared templates
- Target: All repositories in ecosystem
- Conflict resolution: Keep local changes

### 3. **Deployment Orchestration**
- Respects: Dependency order from repos.json
- Strategy: Sequential deployment with health checks
- Rollback: Automatic on failure
- Notifications: GitHub issues on failure

### 4. **Scheduled Maintenance**
- Daily: Validation and documentation sync
- Weekly: Dependency updates, security scans
- Monthly: Full compliance audit

## Cross-Repository Communication

### Configuration Sharing
```
Central Workspace
  ↓
  .automation/repos.json ────→ All repositories
  .automation/configs/ ───────→ Validation rules, sync rules
  docs/ ────────────→ Shared docs in /docs/central/
```

### Dependency Validation
```
repos.json defines dependencies
    ↓
Validation checks dependency chain
    ↓
Deployment respects order
    ↓
Health checks verify success
```

### Status Communication
```
Individual Repository
    ↓ (Workflow result)
GitHub Actions
    ↓ (Success/Failure)
Central Workspace Issue
    ↓ (Logged for tracking)
Team Dashboard
```

## Key Concepts

### Repository Manifest (repos.json)
Single source of truth for all repository metadata:
- What each repository does (purposes)
- How they relate (dependencies)
- Which automation is enabled
- Configuration templates

### Automation Rules
Define how repositories are managed:
- Validation rules (what to check)
- Sync rules (what to synchronize)
- Deployment rules (in what order)
- Notification rules (who/when to notify)

### Centralized Documentation
Documentation for topics that span multiple repositories:
- Architecture and design decisions
- Cross-repository workflows
- Integration guides
- Operational runbooks

## Development Workflow

```
1. Developer makes change in repository
   ↓
2. Push triggers validation workflow
   ↓
3. Validation checks dependencies and rules
   ↓
4. If valid: Sync documentation workflow
   ↓
5. Central workspace updated
   ↓
6. Team notified of changes
```

## Deployment Flow

```
1. Trigger deployment orchestration
   ↓
2. Pre-deployment validation
   ↓
3. Phase 1: ai-control-plane (core)
   ↓
4. Phase 2: AISolution (depends on Phase 1)
   ↓
5. Phase 3: UI & Docs Service (parallel, depend on Phase 1)
   ↓
6. Phase 4: VM Patching (independent)
   ↓
7. Health checks and verification
   ↓
8. Report results to team
```

## Best Practices

### 1. Keep repos.json Updated
- Add new repositories immediately
- Update dependencies when they change
- Document purposes clearly

### 2. Use Centralized Configuration
- Define shared configs in central workspace
- Reference from individual repositories
- Avoid duplication

### 3. Automate Validation
- Enable validation for all critical repositories
- Run on every push
- Fix issues before merging

### 4. Document Everything
- Explain why repositories exist
- Document dependencies clearly
- Keep runbooks current

### 5. Test Before Deployment
- Run validation in staging first
- Test dependency chains
- Verify rollback procedures

## Scaling Considerations

### Adding New Repositories

1. **Update repos.json**
   ```json
   {
     "id": "new-repo",
     "type": "service|core|operations",
     "dependencies": ["list", "of", "dependencies"]
   }
   ```

2. **Configure Automation**
   - Add to validation rules
   - Add to sync rules
   - Add to deployment phases

3. **Document**
   - Update this architecture guide
   - Add to team wiki
   - Link from main README

### Removing Repositories

1. Check dependents (which repos depend on this one?)
2. Update those repositories to remove dependency
3. Remove from repos.json
4. Archive repository on GitHub
5. Update documentation

## Security Considerations

- Automation uses service accounts (github-actions[bot])
- GitHub secrets for sensitive configuration
- Validation checks for exposed secrets
- Deployment requires manual approval for production
- Audit trails of all changes

---

See also:
- [CENTRAL_WORKSPACE_GUIDE.md](../CENTRAL_WORKSPACE_GUIDE.md)
- [AUTOMATION_GUIDE.md](../.automation/AUTOMATION_GUIDE.md)
- [Repository Manifest](../.automation/repos.json)
