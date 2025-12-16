# Documentation Strategy: Left Shift + Selective Centralization
## AI Control Plane Workspace - Smart Documentation Approach

**Version**: 2.0  
**Date**: December 15, 2025  
**Purpose**: Define a left-shift documentation strategy with selective centralization

---

## Executive Summary

**Philosophy**: **Keep documentation close to the code** (left shift), centralize only what needs cross-repository coordination.

The AI Control Plane Workspace uses a **left-shift documentation strategy**:
1. **Left Shift**: Documentation lives in individual repositories (close to code)
2. **Selective Centralization**: Only truly cross-repository docs in workspace
3. **Linking Over Copying**: Reference, don't duplicate
4. **Single Source of Truth**: Each doc has ONE authoritative location
5. **Relationship Clarity**: AISolution (parent) → ai-control-plane (evolved solution)

---

## Repository Relationship Evolution

### Historical Context
```
AISolution (2024-2025)
    │
    │ "Father of information and process"
    │ Original AI solution implementation
    │ Foundation and architectural patterns
    │
    ↓
ai-control-plane (2025)
    │
    │ Evolved governance platform
    │ Multi-cloud orchestration
    │ Production platform
    │
    ↓
AI Control Plane Workspace (2025)
    │
    │ Central orchestration hub
    │ Cross-repo coordination
    │ Unified documentation
```

### Current State
- **AISolution**: Parent repository with foundational patterns, architecture decisions, research
- **ai-control-plane**: Production platform evolved from AISolution principles
- **vmpatching**: Operations learnings that inform control plane governance
- **Workspace**: Central hub for coordination, documentation, automation

---

## Left Shift Documentation Strategy

### Core Principle: Keep Docs Close to Code

```
┌─────────────────────────────────────────────┐
│ Code Repository (e.g., ai-control-plane)    │
│ ├── src/                                    │
│ ├── docs/          ← DOCUMENTATION HERE     │
│ │   ├── api/                                │
│ │   ├── architecture/                       │
│ │   └── guides/                             │
│ └── README.md                               │
└─────────────────────────────────────────────┘
         │
         │ Only link to workspace for
         │ cross-repo coordination
         ↓
┌─────────────────────────────────────────────┐
│ Workspace (Coordination Hub)                │
│ ├── docs/                          │
│ │   ├── ARCHITECTURE.md (cross-repo only)  │
│ │   ├── REPOSITORY_GUIDELINES.md           │
│ │   └── GETTING_STARTED.md                 │
│ └── .automation/                            │
└─────────────────────────────────────────────┘
```

---

## Documentation Classification

### ✅ CENTRALIZE IN WORKSPACE (Minimal)

**Only documentation that spans multiple repositories**

#### 1. Cross-Repository Coordination
**Location**: `docs/`

- **Architecture & Design** (cross-repo only)
  - How repositories work together
  - Dependency models
  - Integration patterns BETWEEN repos
  
- **Process & Guidelines**
  - Repository responsibilities
  - Cross-team collaboration
  - Workspace usage guide
  
- **Automation & Orchestration**
  - Multi-repo workflows
  - Deployment orchestration
  - Sync and validation

**Strategy**: **LINK, DON'T COPY**
- `GOVERNANCE_FRAMEWORK_IMPLEMENTATION_GUIDE.md` → Stays in ai-control-plane, workspace links to it
- `MULTI_CLOUD_INFRASTRUCTURE_IMPLEMENTATION.md` → Stays in ai-control-plane, workspace links to it
- `DEPLOYMENT_EPIC_SUMMARY.md` → Stays in ai-control-plane, workspace links to it

#### 2. Platform Engineering Standards
**Location**: `docs/platform-engineering/`

**Strategy**: **CENTRALIZE in workspace - these are cross-repository standards**

**FROM** `ai-control-plane/.github/agents/platform-engineer/`:
- `api-patterns.md` → **MOVE to workspace** `docs/platform-engineering/api-patterns.md`
- `observability.md` → **MOVE to workspace** `docs/platform-engineering/observability.md`
- `sdk-development.md` → **MOVE to workspace** `docs/platform-engineering/sdk-development.md`
- `versioning.md` → **MOVE to workspace** `docs/platform-engineering/versioning.md`

**IN WORKSPACE**: Full platform engineering documentation:
- Complete pattern documentation
- Cross-repository application guidance
- Standards that apply to ALL services
- Single source of truth for platform standards

**Why Centralize?**
- Platform standards apply across ALL repositories
- Consistency requires single source of truth
- Easier for teams to find and reference
- No duplication across repos
- Platform team maintains standards centrally

#### 3. Automation & Tooling
**Location**: `.automation/` and `docs/automation/`

- Workspace-wide automation scripts and workflows
- Validation, synchronization, and deployment orchestration
- Configuration files for automation rules
- Documentation on how automation works

#### 4. AISolution Foundation Documents
**Strategy**: **Context document + links, not full migration**

**FROM AISolution/docs/** - STAYS THERE:
- Core AI architecture patterns → **stays in AISolution**
- Original design decisions → **stays in AISolution**
- Research and POCs → **stays in AISolution**
- Implementation docs → **stays in AISolution**

**IN WORKSPACE**: Create lightweight context:
```
docs/foundations/
├── README.md           # Relationship: AISolution → ai-control-plane
├── evolution.md        # How we evolved from AISolution
└── quick-links.md      # Links to key AISolution docs
```

**Why Left Shift?**
- AISolution documentation belongs with AISolution code
- Workspace explains RELATIONSHIP, not duplicate content
- Easy discovery via links
- No maintenance burden of duplicate docs

#### 5. Operations & vmpatching Learnings
**Strategy**: **Context + cross-references, not full copy**

**FROM vmpatching/docs/** - STAYS THERE:
- Operational patterns → **stays in vmpatching**
- Incident response → **stays in vmpatching**
- Automation examples → **stays in vmpatching**
- Runbooks → **stays in vmpatching**

**IN WORKSPACE**: Create pattern index:
```
docs/operations/
├── README.md                    # How vmpatching informs control plane
├── pattern-mapping.md           # Which patterns apply where
└── lessons-learned.md           # Key takeaways
```

**Why Left Shift?**
- Operations docs belong with operations code
- Easier to maintain in source repo
- Workspace shows HOW learnings inform control plane
- Links provide discovery
- Automation lessons learned
- Infrastructure patterns

**Purpose**: Apply vmpatching operational excellence to control plane

#### 6. Team Resources
**Location**: `wiki/`

- FAQ spanning multiple repositories
- Team processes and standards
- Troubleshooting guides (cross-repo issues)
- Onboarding guides for new team members
- Glossary of terms used across repos

---

### ❌ STAYS IN INDIVIDUAL REPOS (Decentralized)

#### 1. Repository-Specific Implementation
**Location**: Individual repo `/docs/`

- **Code-specific documentation**
  - API documentation (generated from code)
  - SDK usage examples (repo-specific)
  - Code architecture (internal to repo)
  
- **Setup & Configuration**
  - Repository-specific setup instructions
  - Development environment setup
  - Local testing procedures
  - Build and run instructions

- **Feature Documentation**
  - Feature-specific guides
  - Module-level documentation
  - Component architecture

---

## Strategy Implementation

### Phase 1: Foundation (Week 1) ✅ COMPLETE
**Goal**: Establish workspace coordination structure

✅ **Completed**:
- Created `.automation/` structure
- Created `docs/` folder with coordination docs
- Created `wiki/` folder for team resources
- Created core guides (CENTRAL_WORKSPACE_GUIDE.md, GETTING_STARTED.md, etc.)

### Phase 2: Platform Engineering Centralization (Week 1-2)
**Goal**: Move platform engineering patterns to workspace as single source of truth

**Tasks**:
1. **Move platform engineering patterns** from ai-control-plane:
   - [ ] Copy `api-patterns.md` → `docs/platform-engineering/api-patterns.md`
   - [ ] Copy `observability.md` → `docs/platform-engineering/observability.md`
   - [ ] Copy `sdk-development.md` → `docs/platform-engineering/sdk-development.md`
   - [ ] Copy `versioning.md` → `docs/platform-engineering/versioning.md`
   - [ ] Update to be cross-repository (remove ai-control-plane specific refs)
   - [ ] Create `docs/platform-engineering/README.md` with index

2. **Update ai-control-plane** to reference workspace:
   - [ ] Replace `.github/agents/platform-engineer/` with links to workspace
   - [ ] Or keep as symlinks/references to workspace
   - [ ] Update any docs that reference these patterns

3. **Create context documents** for other areas (link-based):
   - [ ] `docs/foundations/evolution.md` - AISolution → ai-control-plane story
   - [ ] `docs/operations/pattern-mapping.md` - vmpatching → control plane patterns

**Example Migration Path**:
```
ai-control-plane/.github/agents/platform-engineer/api-patterns.md
    → docs/platform-engineering/api-patterns.md

ai-control-plane/.github/agents/platform-engineer/observability.md
    → docs/platform-engineering/observability.md

ai-control-plane/.github/agents/platform-engineer/sdk-development.md
    → docs/platform-engineering/sdk-development.md

ai-control-plane/.github/agents/platform-engineer/versioning.md
    → docs/platform-engineering/versioning.md
```

### Phase 3: Relationship Documentation (Week 2)
**Goal**: Document relationships, not duplicate content

**Tasks**:
1. **Create evolution story**:
   - [ ] Write `docs/foundations/evolution.md`
   - [ ] Explain AISolution → ai-control-plane relationship
   - [ ] Link to key AISolution docs (don't copy)
   
2. **Create quick reference**:
   - [ ] List key AISolution architectural decisions
   - [ ] Link to ADRs in AISolution repo
   - [ ] Explain how they inform current platform

3. **NO copying from AISolution**:
   ```
   ❌ DON'T: Copy architecture docs from AISolution to workspace
   ✅ DO: Create relationship document with links back to AISolution
   ```

### Phase 4: Pattern Mapping (Week 2-3)
**Goal**: Show how vmpatching informs control plane

**Tasks**:
1. **Document pattern applications**:
   - [ ] Write `docs/operations/pattern-mapping.md`
   - [ ] List vmpatching patterns
   - [ ] Show how each applies to control plane
   - [ ] Link to source docs in vmpatching

2. **NO copying from vmpatching**:
   ```
   ❌ DON'T: Copy runbooks from vmpatching to workspace
   ✅ DO: Create mapping table showing pattern relationships
   ```

### Phase 5: Discovery Indices (Week 3)
**Goal**: Make it easy to find docs across repos

**Tasks**:
1. **Create documentation discovery**:
   - [ ] `docs/INDEX.md` - Master index
   - [ ] Links to all key docs across repos
   - [ ] Quick navigation by topic
   - [ ] Search tips

2. **Update workspace README**:
   - [ ] Add "Where to Find Documentation" section
   - [ ] Link to individual repository docs
   - [ ] Explain workspace vs. repo docs

### Phase 6: Repository README Updates (Week 3-4)
**Goal**: Individual repos link back to workspace for coordination

**Tasks**:
1. **Update each repo README**:
   - [ ] Add link to workspace coordination docs
   - [ ] Keep repo-specific docs in repo
   - [ ] Add "See also" section linking to workspace

2. **Create badges/indicators**:
   - [ ] Badge showing repo is part of workspace
   - [ ] Link to workspace from repo
   - [ ] Clear navigation
### Phase 6: Deployment & Operations (Week 4)
**Goal**: Centralize deployment and operations documentation

**Files to Consolidate**:
- `DEPLOYMENT_EPIC_SUMMARY.md` → `docs/deployment/strategy.md`
- `DEPLOYMENT_RUNBOOK.md` → `docs/deployment/runbook.md`
- `MULTI_CLOUD_INFRASTRUCTURE_IMPLEMENTATION.md` → `docs/deployment/multi-cloud.md`
- `ROLLBACK_PROCEDURES.md` → `docs/deployment/rollback.md`

---

## Documentation Maintenance

### Ownership Model

| Documentation Type | Owner | Update Frequency |
|---|---|---|
| Architecture | Platform Team | On design changes |
| Platform Engineering | Platform Team | On pattern changes |
| Governance | Governance Team | On policy changes |
| Operations | DevOps Team | On process changes |
| Foundations | Platform Team | Stable (historical) |
| Automation | DevOps Team | On automation changes |
| Wiki | All Teams | Continuous |

### Update Process

1. **Propose Changes**: Create PR in workspace
2. **Review**: Relevant team reviews
3. **Update**: Merge to main
4. **Sync**: Automation syncs references to repos
5. **Notify**: Teams notified of changes

### Linking Strategy

**In Workspace**: Use relative links
```markdown
See [Architecture](../docs/ARCHITECTURE.md)
```

**From Repos to Workspace**: Use repository references
```markdown
See [Platform Engineering Patterns](https://github.com/aevenoperation/ai-control-plane-workspace/blob/main/docs/platform-engineering/)
```

**From Workspace to Repos**: Use repository links
```markdown
See [ai-control-plane API Documentation](../ai-control-plane/docs/api/)
```

---

## Implementation Checklist

### Immediate Actions
- [ ] Create documentation folder structure
- [ ] Copy platform-engineering files from ai-control-plane
- [ ] Create foundations folder for AISolution knowledge
- [ ] Create operations folder for vmpatching learnings
- [ ] Update repos.json to reflect AISolution → ai-control-plane relationship

### Short Term (1-2 Weeks)
- [ ] Consolidate governance documentation
- [ ] Consolidate deployment documentation
- [ ] Create evolution.md explaining repository relationships
- [ ] Update individual repo READMEs to point to workspace
- [ ] Create migration guide for teams

### Medium Term (3-4 Weeks)
- [ ] Complete all documentation consolidation
- [ ] Set up automated documentation sync
- [ ] Create documentation review schedule
- [ ] Train teams on new documentation structure
- [ ] Archive obsolete docs in individual repos

---

## Success Criteria

1. ✅ Clear separation: cross-repo docs in workspace, repo-specific in repos
2. ✅ Platform engineering patterns centralized in workspace (single source of truth)
3. ✅ Teams know where to find and update documentation
4. ✅ No duplicate documentation across repositories
5. ✅ Documentation is discoverable and well-organized
6. ✅ Historical context preserved (AISolution foundations via links)
7. ✅ Operational learnings applied (vmpatching via pattern mapping)
8. ✅ Documentation stays current and accurate

---

## References

- [CENTRAL_WORKSPACE_GUIDE.md](../CENTRAL_WORKSPACE_GUIDE.md)
- [docs/ARCHITECTURE.md](ARCHITECTURE.md)
- [docs/REPOSITORY_GUIDELINES.md](REPOSITORY_GUIDELINES.md)
- [.automation/AUTOMATION_GUIDE.md](../.automation/AUTOMATION_GUIDE.md)

---

**Next Steps**: Review this plan with team and begin Phase 2 implementation.
