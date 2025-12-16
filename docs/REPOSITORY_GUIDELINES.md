# AI Control Plane - Multi-Repository Guidelines

## Repository Responsibilities

Each repository has clear responsibilities and operates within the ecosystem:

### ai-control-plane (Core Platform)
**Owner**: Platform team  
**Type**: Core  
**Dependencies**: None  

**Responsibilities**:
- ✓ AI-powered governance decisions
- ✓ Multi-cloud orchestration
- ✓ Policy management and enforcement
- ✓ Control plane documentation
- ✓ Architecture and governance guidelines

**What it should NOT do**:
- ✗ UI implementation (→ ai-control-plane-ui)
- ✗ VM operations (→ vmpatching)
- ✗ Document conversion (→ control-plane-docs-service)

### AISolution (AI Implementation)
**Owner**: AI/ML team  
**Type**: Core  
**Dependencies**: ai-control-plane  

**Responsibilities**:
- ✓ AI model implementation
- ✓ Solution architecture
- ✓ Deployment automation
- ✓ Model training and evaluation
- ✓ Integration with control plane

**What it should NOT do**:
- ✗ Override control plane governance
- ✗ Deploy without control plane validation
- ✗ Manage infrastructure directly

### ai-control-plane-ui (User Interface)
**Owner**: Frontend team  
**Type**: Service  
**Dependencies**: ai-control-plane  

**Responsibilities**:
- ✓ Control plane user interface
- ✓ Dashboard and management views
- ✓ User authentication/authorization
- ✓ Real-time monitoring displays
- ✓ Policy visualization

**What it should NOT do**:
- ✗ Implement governance logic (→ ai-control-plane)
- ✗ Make policy decisions (→ ai-control-plane)
- ✗ Store sensitive data (→ control plane)

### control-plane-docs-service (Documentation Service)
**Owner**: DevOps/Infrastructure team  
**Type**: Service  
**Dependencies**: None  

**Responsibilities**:
- ✓ Document format conversion (MD → PDF/DOCX)
- ✓ Documentation API
- ✓ Centralized documentation processing
- ✓ Template management
- ✓ Document validation

**What it should NOT do**:
- ✗ Implement business logic (→ ai-control-plane)
- ✗ Make governance decisions (→ ai-control-plane)

### vmpatching (Operations)
**Owner**: Operations team  
**Type**: Operations  
**Dependencies**: None  

**Responsibilities**:
- ✓ VM patching automation
- ✓ Infrastructure operations
- ✓ Runbook automation
- ✓ Operational monitoring
- ✓ Incident response procedures

**What it should NOT do**:
- ✗ Implement governance logic (→ ai-control-plane)
- ✗ Make policy decisions (→ ai-control-plane)

## Cross-Repository Communication

### When Repositories Need to Coordinate

✓ **Use central workspace for coordination**
- Repository manifest (repos.json)
- Shared documentation
- Centralized automation workflows

✓ **Use APIs for runtime communication**
- REST APIs for service-to-service calls
- Message queues for async communication
- Events for notifications

✗ **Avoid direct file sharing** between repositories
- Use central workspace instead
- Use APIs for dynamic coordination

✗ **Avoid duplicating logic** across repositories
- Document shared patterns in central workspace
- Use templates for consistency

## Dependency Management

### Declaring Dependencies

In repos.json:
```json
{
  "id": "my-repo",
  "dependencies": ["repo-1", "repo-2"]
}
```

### Dependency Rules

1. **No circular dependencies**
   - Repository A cannot depend on B if B depends on A
   - Validation workflow prevents this

2. **Dependencies are ordered**
   - Core platform repos have no dependencies
   - Service repos depend on core
   - Operations repos typically have no dependencies

3. **Validate before deploying**
   - Deployment workflow checks dependency chain
   - Will fail if dependencies are not met
   - Prevents partial deployments

### Dependency Chain Example

```
ai-control-plane (Tier 1: Core)
    ↑
    └─ Depended on by:
       - AISolution (Tier 2: Core)
       - ai-control-plane-ui (Tier 3: Service)
    
AISolution (Tier 2: Core)
    ↓
    └─ Requires:
       - ai-control-plane

ai-control-plane-ui (Tier 3: Service)
    ↓
    └─ Requires:
       - ai-control-plane

control-plane-docs-service (Tier 3: Service)
    └─ No dependencies

vmpatching (Tier 4: Operations)
    └─ No dependencies
```

## Collaboration Patterns

### Pattern 1: Central Documentation
**When**: Topics span multiple repositories  
**How**: Use central workspace documentation folder  
**Example**: Architecture decisions, integration guides

### Pattern 2: Shared Configuration
**When**: Multiple repos need same configuration  
**How**: Use central workspace configs, sync via automation  
**Example**: Validation rules, deployment configurations

### Pattern 3: Service APIs
**When**: Repositories need runtime coordination  
**How**: Define REST APIs or message queues  
**Example**: UI calling control plane API, services calling docs service

### Pattern 4: Shared Templates
**When**: Repos should follow same structure  
**How**: Use templates in central workspace  
**Example**: GitHub Actions workflows, configuration files

## Workflow Integration

### Development Workflow
```
Developer in Repository A
    ↓
Make changes, commit to feature branch
    ↓
Push to GitHub
    ↓
Validation workflow runs (checks dependencies)
    ↓
If valid: PR approved
    ↓
Merge to main
    ↓
Sync workflow updates central workspace
    ↓
Other repos can see changes
```

### Deployment Workflow
```
Trigger deployment from central workspace
    ↓
Pre-deployment validation
    ↓
Deploy in dependency order:
  1. ai-control-plane (no dependencies)
  2. AISolution (depends on platform)
  3. UI & Docs Service (depends on platform, parallel)
  4. VM Patching (no dependencies)
    ↓
Health checks after each phase
    ↓
Report results
```

## Communication Between Teams

### When Making Changes That Affect Others

1. **Update repos.json** if dependencies change
2. **Update central documentation** if shared patterns change
3. **Add to team wiki** if procedures change
4. **Notify teams** of breaking changes
5. **Test in staging** before deploying to production

### Cross-Team Review Process

For changes affecting multiple repositories:

1. Create issue in central workspace
2. Tag relevant team representatives
3. Discuss impact and design
4. Make changes in respective repositories
5. Run validation to check consistency
6. Deploy in order using orchestration workflow
7. Verify success across all repositories

## Documentation Ownership

| Topic | Owner | Location |
|-------|-------|----------|
| Architecture | Platform team | docs/ARCHITECTURE.md |
| APIs | Team responsible for service | Individual repo docs |
| Deployment | DevOps team | .automation/ |
| Guidelines | All teams | docs/ & wiki/ |
| Runbooks | Ops team | docs/ |

---

See also:
- [Repository Manifest](.automation/repos.json)
- [Architecture Guide](docs/ARCHITECTURE.md)
- [Automation Guide](.automation/AUTOMATION_GUIDE.md)
