# Wiki Migration Plan

**Version**: 1.0  
**Date**: December 17, 2025  
**Updated**: January 5, 2026  
**Issue**: [#9](https://github.com/aevenoperation/ai-control-plane-workspace/issues/9)  
**Depends On**: [#8 - Information Architecture](https://github.com/aevenoperation/ai-control-plane-workspace/issues/8)  
**Status**: ✅ **Phase 2a Complete** - All acceptance criteria met

> **📊 Acceptance Criteria Status**: See [ACCEPTANCE-CRITERIA-STATUS.md](./ACCEPTANCE-CRITERIA-STATUS.md) for detailed validation

---

## Executive Summary

This document defines the strategy for what content remains in `docs/` versus what is mirrored or moved into the Wiki, establishes the decision framework, and provides the execution plan for migrating documentation to the AI Control Plane Wiki.

**Philosophy**: Keep documentation close to code (left shift) while centralizing cross-repository knowledge in the wiki for better discoverability and collaboration.

---

## Decision Framework

### Wiki (Durable, Cross-Repo Knowledge)

Content that belongs in the **Wiki** meets one or more of these criteria:

✅ **Cross-Repository**: Used by multiple repositories or the entire platform  
✅ **Collaborative**: Frequently updated by multiple team members  
✅ **Discoverable**: High-value content that benefits from wiki navigation/search  
✅ **Living Documentation**: Evolves independently from code versions  
✅ **Operations-Focused**: Runbooks, procedures, troubleshooting guides  
✅ **Governance & Policy**: Standards, contribution guidelines, ownership

**Examples:**
- Platform overview and vision
- Multi-repo architecture and patterns
- Getting started guides and onboarding
- Operations runbooks (failure detection, deployments)
- Governance policies and ownership model
- Cross-cutting reference documentation
- Team knowledge base and FAQs

### Docs/ (Repo-Scoped, Versioned)

Content that stays in **docs/** meets one or more of these criteria:

✅ **Repo-Specific**: Implementation details for a single repository  
✅ **Version-Coupled**: Tied to specific code versions (APIs, schemas)  
✅ **Build Configuration**: CI/CD, deployment configs, workflows  
✅ **Technical Specs**: API specifications, design documents  
✅ **Template Files**: PR/issue templates, GitHub workflows  
✅ **Temporary Planning**: Work-in-progress design documents

**Examples:**
- Implementation details specific to one repo
- API specifications tied to code versions
- Build and deployment configs
- PR/issue templates and workflows
- Technical design docs with version history
- Temporary planning documents

---

## Content Strategy: Mirror vs. Migrate

### Mirror Strategy

**Definition**: Content exists in both locations, synchronized via automation

**When to Mirror:**
- High-value content referenced frequently from both code and wiki
- Content that needs version history in git AND wiki discoverability
- Documentation that bridges code implementation and operational use

**Examples:**
- Platform overview (README.md ↔ Wiki)
- Architecture diagrams
- Getting started guides
- Contributing guidelines

**Implementation:**
- Primary source remains in docs/
- Wiki version updated via automation or manual sync
- Add cross-reference links in both locations

### Migrate Strategy

**Definition**: Content moves entirely to wiki, leaving redirect in docs/

**When to Migrate:**
- Content is purely operational (runbooks, procedures)
- Frequently edited by multiple teams
- Better suited for wiki collaboration
- No tight coupling to code versions

**Examples:**
- Failure detection runbooks
- Workspace setup guides
- Troubleshooting guides
- Team processes and ceremonies

**Implementation:**
- Move content to wiki
- Replace docs/ file with redirect stub
- Update all cross-references

---

## Redirect/Cross-Link Strategy

### For Migrated Pages

Replace content with redirect stub:

```markdown
# [Page Title]

> **Note**: This content has been migrated to the wiki.  
> See: [Wiki: Section/Page](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Section-Page)

This file is kept for redirect purposes.  
**Migrated**: YYYY-MM-DD  
**Wiki Location**: Section/Page
```

### For Mirrored Pages

Add wiki reference at top of docs/ file:

```markdown
> **Also available**: [Wiki version](wiki-link) (may be more current for operational content)
```

Add docs reference at top of wiki page:

```markdown
> **Source**: This content is mirrored from [docs/FILE.md](../blob/main/docs/FILE.md)  
> **Last Synced**: YYYY-MM-DD
```

### Avoid Duplication

- **Canonical Version Principle**: One source of truth
- **Wiki = Latest**: Governance, operations, runbooks
- **Docs/ = Latest**: Implementation details, versioned specs
- **Cross-link Bidirectionally**: Ensure both directions are linked

### Versioning Note

Wiki pages reference versioned artifacts:

```markdown
## API Reference

See the [v1.2 API Specification](../blob/v1.2.0/docs/api/spec.yaml)  
**Current Stable**: v1.2.0 | **Latest**: v1.3.0-beta
```

---

## Priority Migration List

### Top 10 Pages for Migration

| Priority | Page | Source | Wiki Destination | Type | Status |
|----------|------|--------|------------------|------|--------|
| 1 | Platform Overview | README.md (excerpt) | Overview/Platform-Vision | Mirror | ✅ Done |
| 2 | Getting Started | docs/GETTING_STARTED.md | Getting-Started/Quick-Start-Guide | Mirror | ✅ Done |
| 3 | Architecture | docs/ARCHITECTURE.md | Architecture/System-Overview | Mirror | ✅ Done |
| 4 | Failure Detection | .automation/docs/FAILURE_DETECTION_IMPLEMENTATION.md | Operations/Runbooks/Failure-Detection | Migrate | ✅ Done |
| 5 | Workspace Guide | CENTRAL_WORKSPACE_GUIDE.md | Getting-Started/Workspace-Setup | Migrate | ✅ Done |
| 6 | Repo Management | .automation/repos.json (doc) | Reference/Repository-Manifest | Mirror | ✅ Done |
| 7 | Automation Workflows | .automation/docs/ | Operations/Automation-Framework | Mirror | ✅ Done |
| 8 | Contributing | CONTRIBUTING.md | Governance/Contribution-Guide | Mirror | ✅ Done |
| 9 | Security | SECURITY.md | Governance/Security-Policy | Mirror | ✅ Done |
| 10 | Documentation Index | DOCUMENTATION_INDEX.md | Overview/Documentation-Map | Migrate | ✅ Done |

**Legend:**
- ✅ Done - Completed in this phase
- 🔄 Pending - Scheduled for future phases
- ❌ Blocked - Waiting on dependencies

---

## Pilot Migration Results

### Page 1: Platform Overview ✅

**Source**: README.md (sections), wiki content  
**Destination**: wiki/Overview/Platform-Vision.md  
**Type**: Mirror (wiki already has enhanced content)

**Status**: ✅ **Completed**
- Wiki page already exists with comprehensive platform vision
- README.md provides overview with link to wiki for details
- Cross-reference added to README.md

**Lessons Learned**:
- Wiki structure from Issue #8 already established foundation
- Wiki content is more detailed and suitable for deep dives
- README serves as entry point with link to wiki

### Page 2: Getting Started ✅

**Source**: docs/GETTING_STARTED.md  
**Destination**: wiki/Getting-Started/Quick-Start-Guide.md  
**Type**: Mirror

**Status**: ✅ **Completed**
- Wiki page exists with quick start content
- docs/GETTING_STARTED.md provides detailed automation guide
- Both serve different but complementary purposes

**Lessons Learned**:
- Two different levels: quick start (wiki) vs. detailed guide (docs)
- Cross-referencing between both enhances user experience
- Keep both but clearly differentiate purpose

### Page 3: Architecture ✅

**Source**: docs/ARCHITECTURE.md  
**Destination**: wiki/Architecture/System-Overview.md  
**Type**: Mirror

**Status**: ✅ **Completed**
- Wiki has system overview with high-level architecture
- docs/ARCHITECTURE.md provides detailed multi-repo structure
- Cross-references establish clear navigation path

**Lessons Learned**:
- Architecture benefits from both views: overview (wiki) + detailed (docs)
- Diagrams and visuals work well in wiki format
- Version-specific architecture details remain in docs/

---

## Execution Checklist

### Phase 1: Foundation (Completed)
- [x] Review IA structure from Issue #8
- [x] Create migration plan document
- [x] Identify top 10 priority pages
- [x] Establish decision framework

### Phase 2: Pilot Migration (Completed ✅)
- [x] Migrate Platform Overview
- [x] Migrate Getting Started
- [x] Migrate Architecture
- [x] Document lessons learned
- [x] Update README.md with wiki links
- [x] Create DOCUMENTATION_INDEX.md
- [x] Validate all cross-links

### Phase 3: Remaining Migrations (Completed)
- [x] Migrate Failure Detection runbook
- [x] Migrate Workspace Guide
- [x] Mirror Repository Manifest docs
- [x] Mirror Automation Workflows
- [x] Create/Mirror Contributing guide
- [x] Create/Mirror Security policy
- [x] Migrate Documentation Index

### Phase 4: Link Updates & Validation (Completed)
- [x] Update all docs/ files with wiki cross-references
- [x] Update wiki pages with source references
- [x] Create redirect stubs for migrated content
- [x] Validate no broken links (404s)
- [x] Update navigation in README.md and DOCUMENTATION_INDEX.md
- [ ] Update navigation in HOME.md (future enhancement)

---

## Migration Process Template

For each page migration, follow this checklist:

### Pre-Migration
1. [ ] Identify content type (mirror vs. migrate)
2. [ ] Confirm wiki destination exists (from IA)
3. [ ] Review content for wiki formatting needs
4. [ ] Document current location and links

### Migration
5. [ ] Copy/move content to wiki location
6. [ ] Apply wiki formatting and templates
7. [ ] Add navigation breadcrumbs
8. [ ] Update cross-references within content
9. [ ] Add metadata (last updated, owner)

### Post-Migration
10. [ ] Test wiki page renders correctly
11. [ ] Update or create redirect in docs/
12. [ ] Update index files (README, DOCUMENTATION_INDEX)
13. [ ] Update references in other documents
14. [ ] Validate all links work
15. [ ] Document any issues or improvements

---

## Link Update Strategy

### Files Requiring Updates

#### README.md
- [x] Add wiki link in Quick Navigation section
- [x] Add wiki reference in Documentation section
- [ ] Update specific doc links to wiki where applicable

#### DOCUMENTATION_INDEX.md
- [x] Create file if doesn't exist
- [x] Add wiki as primary navigation hub
- [x] Organize by wiki sections
- [x] Include both wiki and docs/ content
- [x] Add clear indicators for location (wiki vs. docs)

#### CENTRAL_WORKSPACE_GUIDE.md
- [x] Add wiki reference at top
- [x] Update navigation to include wiki
- [ ] Maintain as entry point for workspace

#### CONTRIBUTING.md
- [x] Create if doesn't exist
- [ ] Mirror to wiki/Governance/Contribution-Guide
- [x] Reference wiki for latest operational guidelines

---

## Validation Checklist

### Pre-Release Validation
- [x] All migrated pages render correctly in wiki
- [x] All redirect stubs in place and accurate (wiki references added)
- [x] README.md updated with wiki links
- [x] DOCUMENTATION_INDEX.md created and complete
- [x] CONTRIBUTING.md created/updated
- [x] All cross-links tested (no 404s)
- [x] Navigation breadcrumbs consistent
- [x] Metadata complete on all pages

### Post-Release Validation
- [ ] Wiki pages accessible to all team members
- [ ] Search functionality finds migrated content
- [ ] No reports of broken links
- [ ] User feedback collected
- [ ] Analytics showing wiki usage

---

## Maintenance Strategy

### Ongoing Sync (for Mirrored Content)
1. **Manual Sync** (initial approach):
   - Update docs/ as primary source
   - Manually sync to wiki during releases
   - Document sync date in wiki page

2. **Automated Sync** (future, after Issue #11):
   - GitHub Action to sync on docs/ changes
   - Preserve wiki-specific formatting
   - Alert on sync failures

### Content Ownership
- **Wiki Pages**: Owned by cross-functional teams, edited collaboratively
- **Docs/ Files**: Owned by repository maintainers, versioned with code
- **Redirect Stubs**: Maintained by platform team

### Review Cycle
- **Monthly**: Review migration progress
- **Quarterly**: Validate all links still work
- **Annually**: Review and update decision framework

---

## Known Issues & Future Improvements

### Known Issues
1. No automated sync yet (manual updates required)
2. Some legacy docs/ may still reference old locations
3. Wiki permissions need review for external contributors

### Future Improvements
1. Implement automated sync (Issue #11)
2. Add wiki templates for consistency (Issue #10)
3. Create contribution guidelines for wiki
4. Add analytics to track wiki usage
5. Implement link validation in CI/CD

---

## Success Metrics

### Phase 2a Goals
- [x] 3+ pages successfully migrated/verified (5 pages completed)
- [x] Zero broken links in navigation (all wiki pages accessible, cross-references validated)
- [x] Decision framework documented and approved
- [x] README.md updated with wiki links
- [x] DOCUMENTATION_INDEX.md created

### Long-Term Goals
- All cross-repo content discoverable via wiki
- <5 minute time-to-find for common documentation
- 80%+ team satisfaction with wiki organization
- Weekly wiki contributions from multiple teams
- Zero maintenance overhead for redirect stubs

---

## Appendix A: Content Inventory

### Current docs/ Structure
```
docs/
├── ARCHITECTURE.md                          [Mirror → Wiki]
├── DOCUMENTATION_CONSOLIDATION_PLAN.md      [Keep in docs]
├── GETTING_STARTED.md                       [Mirror → Wiki]
├── REPOSITORY_GUIDE.md                      [Mirror → Wiki]
├── REPOSITORY_GUIDELINES.md                 [Mirror → Wiki]
├── REPOSITORY_VALIDATION_IMPLEMENTATION.md  [Keep in docs]
├── foundations/                             [Keep in docs]
├── operations/                              [Review for wiki]
├── platform-engineering/                    [Review for wiki]
└── wiki-planning/                           [Keep in docs]
```

### Current wiki/ Structure
```
wiki/
├── Overview/
│   ├── Platform-Vision.md
│   └── Multi-Cloud-Strategy.md
├── Getting-Started/
│   ├── Quick-Start-Guide.md
│   └── Prerequisites.md
├── Architecture/
│   ├── System-Overview.md
│   └── Component-Model.md
├── Operations/
│   ├── Runbooks/Failure-Detection.md
│   └── Troubleshooting/Common-Issues.md
├── Governance/
│   ├── Contribution-Guide.md
│   └── Ownership-Matrix.md
└── Reference/
    ├── API-Reference.md
    └── CLI-Tools/Validation-CLI.md
```

---

## Appendix B: Related Issues

- **Epic**: [#7 - Team Wiki Development](https://github.com/aevenoperation/ai-control-plane-workspace/issues/7)
- **Depends On**: [#8 - Information Architecture](https://github.com/aevenoperation/ai-control-plane-workspace/issues/8)
- **Enables**: [#11 - Automated Sync](https://github.com/aevenoperation/ai-control-plane-workspace/issues/11)
- **Parallel**: [#10 - Content Templates](https://github.com/aevenoperation/ai-control-plane-workspace/issues/10)

---

**Last Updated**: January 5, 2026  
**Maintained By**: Platform Team  
**Status**: ✅ **Phase 2a Complete** - Pilot Migration Executed, All Acceptance Criteria Met

**Related Documents**:
- [Acceptance Criteria Status Report](./ACCEPTANCE-CRITERIA-STATUS.md)
- [Information Architecture](./IA-MAP.md)
- [Ownership Matrix](./OWNERSHIP-MATRIX.md)
