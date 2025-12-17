# Wiki Information Architecture

**Version**: 1.0  
**Last Updated**: December 16, 2025  
**Purpose**: Defines the complete information architecture and navigation model for the AI Control Plane Wiki

---

## Overview

This document defines the organizational structure, navigation patterns, and content hierarchy for the AI Control Plane Wiki. The wiki serves as the central knowledge hub for platform engineers, SREs, and operations teams working with the multi-repository AI Control Plane ecosystem.

### Design Principles

1. **Scannable**: Clear headings, bullet lists, and logical grouping
2. **Task-oriented**: Organized by what users need to do, not by technology
3. **Consistent**: Predictable structure and naming conventions
4. **Interconnected**: Related content is cross-linked
5. **Progressive disclosure**: Start with essentials, provide depth on demand

### Target Audience

- Platform Engineers
- Site Reliability Engineers (SREs)
- Operations Teams
- DevOps Engineers
- Release Engineers
- System Architects

---

## Top-Level Structure

The wiki is organized into **7 top-level sections**, each serving a distinct purpose:

```
AI Control Plane Wiki
├── 1. Overview          - Platform introduction and vision
├── 2. Getting Started   - Onboarding and quick wins
├── 3. Architecture      - System design and components
├── 4. Operations        - Runbooks and troubleshooting
├── 5. Governance        - Policies and compliance
├── 6. Reference         - APIs, CLIs, and schemas
└── 7. Roadmap           - Features and changelog
```

---

## 1. Overview Section

**Purpose**: Introduce the platform, its vision, and high-level architecture  
**Audience**: New team members, stakeholders, architects

### Pages

#### Overview/Home (auto-redirect from wiki root)
- Welcome message
- What is AI Control Plane
- Key capabilities
- Quick navigation to other sections

#### Overview/Platform-Vision
- Strategic objectives
- Multi-cloud governance goals
- AI-powered automation vision
- Value proposition

#### Overview/Multi-Cloud-Strategy
- Supported cloud providers (Azure, AWS, GCP)
- Cloud provider abstraction approach
- Multi-cloud orchestration philosophy
- Cost optimization strategy

#### Overview/Repository-Ecosystem
- Multi-repository architecture
- Central workspace hub concept
- Repository types and tiers
- Dependency management

#### Overview/Key-Concepts
- Glossary of platform terms
- Core concepts (policies, governance, orchestration)
- Terminology reference

---

## 2. Getting Started Section

**Purpose**: Onboard new users with hands-on guides  
**Audience**: New platform engineers, developers joining the team

### Pages

#### Getting-Started/Prerequisites
- Required tools and access
- Development environment setup
- Azure/cloud account requirements
- GitHub access and permissions

#### Getting-Started/Quick-Start-Guide
- 5-minute quickstart
- Run your first validation
- View dashboard
- Deploy test resource

#### Getting-Started/First-Deployment
- Deploy to dev environment
- Understand deployment workflow
- Monitor deployment status
- Verify successful deployment

#### Getting-Started/Workspace-Setup
- Clone central workspace
- Configure local environment
- Install automation tools
- Validate setup

#### Getting-Started/Common-Workflows
- Daily development workflow
- Making changes to repositories
- Running tests
- Submitting pull requests

---

## 3. Architecture Section

**Purpose**: Explain system design, components, and technical architecture  
**Audience**: Architects, senior engineers, technical decision-makers

### Pages

#### Architecture/System-Overview
- High-level architecture diagram
- Component interaction model
- Data flow overview
- Integration points

#### Architecture/Component-Model
- Core platform components
- Service components
- Operations components
- Component responsibilities

#### Architecture/Hub-Spoke-Topology
- Central workspace hub
- Managed repository spokes
- Communication patterns
- Synchronization mechanisms

#### Architecture/Security-Architecture
- Identity and access management
- Network security
- Data protection
- Secrets management
- Compliance controls

#### Architecture/Multi-Cloud-Architecture
- Cloud provider abstraction layer
- Resource orchestration
- Cross-cloud communication
- Unified monitoring

#### Architecture/Data-Architecture
- Data storage strategy
- State management
- Backup and recovery
- Data residency

---

## 4. Operations Section

**Purpose**: Operational runbooks, troubleshooting, and monitoring  
**Audience**: SREs, operations engineers, on-call teams

### Pages

#### Operations/Overview
- Operations philosophy
- Support model
- Escalation procedures
- On-call rotation

#### Operations/Runbooks
- Index of all runbooks
- When to use runbooks
- Runbook template

##### Operations/Runbooks/Failure-Detection
- Detecting system failures
- Automated health checks
- Alert interpretation
- Initial response steps

##### Operations/Runbooks/Deployment-Orchestration
- Multi-repository deployment
- Dependency ordering
- Deployment phases
- Rollback procedures

##### Operations/Runbooks/Incident-Response
- Incident classification
- Response procedures
- Communication protocols
- Post-incident review

##### Operations/Runbooks/Patch-Management
- Patching strategy
- Scheduled maintenance
- Testing patches
- Production patching

#### Operations/Troubleshooting
- Troubleshooting methodology
- Common issues index

##### Operations/Troubleshooting/Common-Issues
- Repository validation failures
- Deployment failures
- Authentication issues
- Network connectivity problems

##### Operations/Troubleshooting/Performance-Issues
- Slow deployments
- Resource bottlenecks
- Optimization strategies

##### Operations/Troubleshooting/Diagnostics-Tools
- Available diagnostic tools
- Log analysis
- Tracing and debugging

#### Operations/Monitoring-Dashboards
- Dashboard overview
- Key metrics to monitor
- Alert thresholds
- Dashboard access

##### Operations/Monitoring-Dashboards/Platform-Health
- Overall platform health
- Service availability
- Error rates
- Performance metrics

##### Operations/Monitoring-Dashboards/Governance-Metrics
- Policy compliance
- Governance actions
- Remediation tracking

##### Operations/Monitoring-Dashboards/Cost-Monitoring
- Multi-cloud cost tracking
- Cost optimization opportunities
- Budget alerts

---

## 5. Governance Section

**Purpose**: Policies, compliance frameworks, and contribution guidelines  
**Audience**: Governance teams, compliance officers, all contributors

### Pages

#### Governance/Overview
- Governance philosophy
- Compliance requirements
- Policy enforcement approach

#### Governance/Ownership-Matrix
- Repository ownership
- Team responsibilities
- Decision authority
- RACI matrix

#### Governance/Contribution-Guide
- How to contribute
- Code review process
- Pull request guidelines
- Documentation standards

#### Governance/Compliance-Framework
- Regulatory requirements (GDPR, DORA, NIS2)
- Compliance monitoring
- Audit procedures
- Compliance reporting

#### Governance/Policy-Management
- Policy lifecycle
- Creating new policies
- Policy testing
- Policy deployment

#### Governance/Change-Management
- Change control process
- Approval requirements
- Change windows
- Emergency changes

---

## 6. Reference Section

**Purpose**: Technical reference documentation for APIs, CLIs, and schemas  
**Audience**: Developers, automation engineers, integrators

### Pages

#### Reference/Overview
- Reference documentation structure
- How to use reference docs
- API versioning strategy

#### Reference/API-Reference
- REST API endpoints
- Authentication
- Request/response formats
- Error codes
- Rate limiting

#### Reference/CLI-Tools
- Command-line tools overview
- Installation and setup
- Command reference
- Usage examples

##### Reference/CLI-Tools/Validation-CLI
- Repository validation commands
- Validation rules
- Output interpretation

##### Reference/CLI-Tools/Sync-CLI
- Documentation synchronization
- Sync configuration
- Conflict resolution

##### Reference/CLI-Tools/Deployment-CLI
- Deployment commands
- Environment targeting
- Rollback commands

#### Reference/Configuration-Schemas
- repos.json schema
- Validation rules schema
- Sync rules schema
- Deployment configuration

#### Reference/GitHub-Actions
- Available workflows
- Workflow inputs
- Workflow outputs
- Custom actions

#### Reference/PowerShell-Modules
- Automation modules
- Function reference
- Usage examples

---

## 7. Roadmap Section

**Purpose**: Communicate planned features, version history, and future direction  
**Audience**: All stakeholders, product managers, leadership

### Pages

#### Roadmap/Overview
- Roadmap philosophy
- Release cadence
- Feedback process

#### Roadmap/Current-Quarter
- Active initiatives
- In-progress features
- Upcoming releases
- Priorities

#### Roadmap/Changelog
- Version history
- Release notes
- Breaking changes
- Migration guides

#### Roadmap/Feature-Requests
- How to request features
- Feature voting/prioritization
- Request tracking

#### Roadmap/Long-Term-Vision
- Strategic roadmap
- Multi-year goals
- Technology evolution
- Platform expansion

---

## Navigation Conventions

### Page Naming

**Format**: `Use-Kebab-Case-For-Pages`

**Rules**:
- Use hyphens (-) to separate words
- Capitalize first letter of each major word
- Keep names concise but descriptive
- Avoid special characters except hyphens

**Examples**:
- ✅ `Getting-Started/Quick-Start-Guide`
- ✅ `Operations/Runbooks/Failure-Detection`
- ✅ `Reference/API-Reference`
- ❌ `getting_started/quick_start_guide` (wrong case/separator)
- ❌ `Operations/Runbooks/Failure Detection` (spaces not allowed)

### URL Slugs

**Format**: `Section/Subsection/Page`

**Rules**:
- First segment is top-level section (exact case as defined)
- Use hyphens for multi-word segments
- No spaces in URLs
- Consistent hierarchy depth

**Examples**:
- `Overview/Platform-Vision`
- `Getting-Started/Prerequisites`
- `Operations/Runbooks/Deployment-Orchestration`
- `Reference/CLI-Tools/Validation-CLI`

### Cross-Linking

**Use relative wiki links**:

```markdown
<!-- Link to another section -->
See [Platform Vision](Overview/Platform-Vision) for more context.

<!-- Link within same section -->
For details, see [Failure Detection](Runbooks/Failure-Detection).

<!-- Link to external doc -->
See [Architecture Guide](../docs/ARCHITECTURE.md) in the repository.
```

**Rules**:
- Use wiki-relative paths for wiki pages
- Use repository-relative paths for docs in `/docs/`
- Always verify links after creation
- Provide context in link text (avoid "click here")

### Breadcrumbs

Each page should show its location in the hierarchy:

```markdown
**Navigation**: Home > Section > Subsection > Page
```

**Examples**:
- `Home > Operations > Runbooks > Failure Detection`
- `Home > Getting Started > Quick Start Guide`
- `Home > Architecture > Security Architecture`

### Related Links

Add "See Also" section at the bottom of related pages:

```markdown
---

## See Also

- [Related Topic 1](Section/Page1)
- [Related Topic 2](Section/Page2)
- [External Resource](https://example.com)
```

---

## Content Guidelines

### Page Structure

Each page should follow this template:

```markdown
# Page Title

**Brief description** (1-2 sentences)

## Quick Links (optional)
- Most common tasks or destinations

## Main Content
- Use H2 for major sections
- Use H3 for subsections
- Bullet lists for scannability
- Code blocks with syntax highlighting

## Examples (if applicable)
- Practical examples
- Screenshots for UI
- Command outputs

## Troubleshooting (if applicable)
- Common issues
- Solutions

## See Also
- Related pages
- External references
```

### Writing Style

- **Active voice**: "Run the command" not "The command should be run"
- **Present tense**: "The system validates" not "The system will validate"
- **Direct**: Get to the point quickly
- **Scannable**: Use lists, tables, and headings
- **Examples**: Show, don't just tell

### Code Samples

```markdown
<!-- Always specify language for syntax highlighting -->
```powershell
# PowerShell example
Get-Content repos.json | ConvertFrom-Json
```

```bash
# Bash example
cat repos.json | jq '.repositories'
```

```yaml
# YAML configuration example
name: Deploy
on: push
```
~~~

### Tables

Use tables for structured comparisons:

```markdown
| Environment | URL | Purpose |
|-------------|-----|---------|
| Dev | dev.example.com | Development testing |
| Prod | example.com | Production |
```

---

## Page Hierarchy Depth

**Recommended maximum**: 3 levels

```
✅ Good hierarchy:
Section/Page
Section/Subsection/Page

❌ Too deep:
Section/Subsection/Sub-subsection/Page
```

**Rationale**: Deep hierarchies are hard to navigate and maintain. If you need more depth, consider:
1. Splitting into multiple pages
2. Using headings within a page
3. Restructuring the content

---

## Maintenance

### Review Cycle

- **Quarterly review**: All pages reviewed for accuracy
- **Continuous updates**: Updates as features/processes change
- **Owner responsibility**: Section owners maintain their areas

### Ownership

| Section | Primary Owner | Backup Owner |
|---------|---------------|--------------|
| Overview | Platform Team | DevOps Team |
| Getting Started | DevOps Team | Platform Team |
| Architecture | Architecture Team | Platform Team |
| Operations | SRE Team | DevOps Team |
| Governance | Governance Team | Platform Team |
| Reference | Platform Team | DevOps Team |
| Roadmap | Product Team | Platform Team |

### Update Process

1. Identify outdated content
2. Create issue in workspace repo
3. Assign to section owner
4. Update page
5. Update "Last Updated" date
6. Cross-check related links

---

## Validation Checklist

Before publishing or updating pages:

- [ ] Page follows naming conventions
- [ ] URL slug is correct
- [ ] Breadcrumb is present
- [ ] All internal links work
- [ ] External links are valid
- [ ] Code samples have syntax highlighting
- [ ] Screenshots are current (if applicable)
- [ ] "See Also" section included (if relevant)
- [ ] Last updated date is current
- [ ] Writing style is clear and concise
- [ ] Content is accurate and tested

---

## Migration from Current Structure

### Existing Content Mapping

Current docs location → Wiki page:

| Current Document | Wiki Location |
|------------------|---------------|
| `docs/ARCHITECTURE.md` | `Architecture/System-Overview` |
| `docs/GETTING_STARTED.md` | `Getting-Started/Quick-Start-Guide` |
| `docs/REPOSITORY_GUIDELINES.md` | `Governance/Contribution-Guide` |
| `docs/operations/README.md` | `Operations/Overview` |
| `.automation/AUTOMATION_GUIDE.md` | `Reference/CLI-Tools` |
| `wiki/HOME.md` | `Home` (enhanced) |

### Content Consolidation

Some content will be:
- **Moved**: Directly transferred to wiki
- **Split**: Large docs split into multiple pages
- **Merged**: Similar content consolidated
- **Referenced**: Keep in docs/, link from wiki

---

## Success Metrics

### User Experience Metrics

- Time to find information (< 2 clicks ideal)
- Search effectiveness
- Page views and navigation patterns
- Feedback score

### Content Quality Metrics

- Zero broken links
- Up-to-date content (< 3 months old)
- Complete sections (no "TODO" pages)
- Consistent formatting

### Engagement Metrics

- Number of contributors
- Update frequency
- Community feedback
- Questions/issues about missing content

---

## Future Enhancements

### Phase 2 (Post-MVP)

- [ ] Search functionality optimization
- [ ] Interactive diagrams
- [ ] Video tutorials
- [ ] PDF export for runbooks
- [ ] Version history per page

### Phase 3 (Advanced)

- [ ] Multi-language support
- [ ] AI-powered content suggestions
- [ ] Usage analytics dashboard
- [ ] Automated link checking
- [ ] Content recommendations

---

## References

- [GitHub Wiki Formatting](https://docs.github.com/en/communities/documenting-your-project-with-wikis)
- [Information Architecture Principles](https://www.usability.gov/what-and-why/information-architecture.html)
- [Documentation Best Practices](https://documentation.divio.com/)

---

**Document Owner**: Platform Team  
**Review Date**: March 16, 2026  
**Status**: Approved for implementation
