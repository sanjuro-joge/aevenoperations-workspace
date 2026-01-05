# Ownership Matrix

**Navigation**: [Home](../Home) > [Governance](../Governance) > Ownership Matrix

> **Last Reviewed**: 2026-01-05 | **Owner**: @governance-team

## Overview

This page defines ownership, review, and maintenance rules for wiki content, repositories, teams, and decision-making processes. Clear ownership ensures accountability, quality, and timeliness across the AI Control Plane platform.

## Wiki Section Ownership

Map wiki sections to responsible teams/roles with clear SLAs and update expectations:

| Wiki Section | Primary Owner | Secondary Owner | Review SLA | Update Cadence |
|--------------|---------------|-----------------|------------|----------------|
| **Overview** | @platform-team | @documentation-team | 2 weeks | Quarterly |
| **Getting Started** | @platform-team | @operations-team | 1 week | Monthly |
| **Architecture** | @platform-team | @security-team | 2 weeks | Quarterly |
| **Operations** | @operations-team | @platform-team | 1 week | Monthly |
| **Operations/Runbooks** | @operations-team | @sre-team | 3 days | Bi-weekly |
| **Governance** | @security-team | @compliance-team | 1 week | Quarterly |
| **Reference** | @platform-team | @api-team | 2 weeks | Per release |
| **Roadmap** | @platform-team | @product-team | 1 week | Monthly |

### SLA Definitions

- **3 days**: Critical operations content (runbooks, incidents)
- **1 week**: Frequently accessed content (getting started, operations)
- **2 weeks**: Technical architecture and reference docs
- **Quarterly**: Strategic content (overview, governance, roadmap)

### Update Cadence

- **Bi-weekly**: Operational runbooks requiring frequent updates
- **Monthly**: User-facing guides and roadmap content
- **Quarterly**: Strategic and architectural documentation
- **Per release**: Technical reference tied to software releases

### Color Coding (Review Status)

- 🟢 **Green**: Reviewed within SLA
- 🟡 **Yellow**: Approaching SLA deadline (80% elapsed)
- 🔴 **Red**: Overdue for review

## Repository Ownership

| Repository | Primary Owner | Backup Owner | Key Responsibilities |
|------------|---------------|--------------|---------------------|
| **ai-control-plane-workspace** | Platform Team | DevOps Team | Central orchestration, automation, documentation |
| **ai-control-plane** | Platform Team | Architecture Team | Core governance engine, policy management |
| **AISolution** | AI/ML Team | Platform Team | AI solution implementation, model deployment |
| **ai-control-plane-ui** | Frontend Team | Platform Team | User interface, dashboards, UX |
| **control-plane-docs-service** | DevOps Team | Platform Team | Documentation services, content management |
| **vmpatching** | Operations Team | SRE Team | Infrastructure operations, VM patching |

## Team Responsibilities

### Platform Team
**Members**: 8 engineers  
**Focus**: Core platform development and architecture

**Responsibilities:**
- Platform architecture and design
- Core component development
- Multi-cloud orchestration
- Platform-wide standards

**On-Call**: 24/7 rotation

### DevOps Team
**Members**: 5 engineers  
**Focus**: Automation and tooling

**Responsibilities:**
- CI/CD pipeline management
- Automation development
- Infrastructure as Code
- Tool selection and maintenance

**On-Call**: Business hours

### SRE Team
**Members**: 6 engineers  
**Focus**: Operations and reliability

**Responsibilities:**
- Production operations
- Incident response
- Monitoring and alerting
- Performance optimization

**On-Call**: 24/7 rotation

### Frontend Team
**Members**: 4 engineers  
**Focus**: User interface development

**Responsibilities:**
- UI/UX development
- Dashboard creation
- Frontend architecture
- User experience

**On-Call**: Business hours

### Governance Team
**Members**: 3 engineers + compliance specialists  
**Focus**: Policy and compliance

**Responsibilities:**
- Policy management
- Compliance monitoring
- Audit coordination
- Governance workflows

**On-Call**: Business hours (escalation)

## RACI Matrix

### Feature Development

| Activity | Platform | DevOps | SRE | Frontend | Governance |
|----------|----------|--------|-----|----------|------------|
| **Requirements** | R | C | C | C | A |
| **Design** | A/R | C | C | R (UI) | I |
| **Implementation** | R | C | C | R (UI) | I |
| **Testing** | R | C | C | R (UI) | I |
| **Security Review** | C | C | C | C | A/R |
| **Deployment** | A | R | C | C | I |
| **Operations** | C | C | A/R | C | I |

**Legend**: R = Responsible, A = Accountable, C = Consulted, I = Informed

### Incident Response

| Activity | Platform | DevOps | SRE | Frontend | Governance |
|----------|----------|--------|-----|----------|------------|
| **Detection** | I | I | A/R | I | I |
| **Triage** | C | C | A/R | C | I |
| **Resolution** | R | R | A | R (UI) | C |
| **Communication** | C | C | A/R | C | I |
| **Post-Mortem** | R | R | A/R | R | C |

## Decision Authority

### Level 1: Individual Contributor
**Authority**: Day-to-day implementation decisions
- Code implementation choices
- Testing approaches
- Documentation updates

### Level 2: Team Lead
**Authority**: Team-level decisions
- Sprint planning
- Task prioritization
- Resource allocation within team

### Level 3: Engineering Manager
**Authority**: Cross-team coordination
- Cross-team initiatives
- Resource allocation across teams
- Hiring decisions

### Level 4: Architecture Team
**Authority**: Technical direction
- Major architectural decisions
- Technology choices
- Platform-wide standards

### Level 5: Platform Governance Board
**Authority**: Strategic decisions
- Product roadmap
- Budget allocation
- Major policy changes

## Escalation Paths

### Technical Issues
1. **L1**: Repository owner team
2. **L2**: Backup owner team
3. **L3**: Architecture team
4. **L4**: Platform Governance Board

### Operational Issues
1. **L1**: On-call SRE
2. **L2**: SRE Team Lead
3. **L3**: Operations Manager
4. **L4**: Platform Governance Board

### Governance Issues
1. **L1**: Governance Team
2. **L2**: Security Team
3. **L3**: Compliance Lead
4. **L4**: Platform Governance Board

## Contact Information

### Team Aliases
- **Platform Team**: platform-team@company.com | [Slack: #platform-team]
- **DevOps Team**: devops-team@company.com | [Slack: #devops]
- **SRE Team**: sre-team@company.com | [Slack: #sre-oncall]
- **Frontend Team**: frontend-team@company.com | [Slack: #frontend]
- **Governance Team**: governance-team@company.com | [Slack: #governance]
- **Security Team**: security-team@company.com | [Slack: #security]
- **Compliance Team**: compliance-team@company.com | [Slack: #compliance]
- **Operations Team**: operations-team@company.com | [Slack: #operations]

### On-Call Contacts
- **SRE On-Call**: See PagerDuty schedule | sre-oncall@company.com
- **Platform On-Call**: See PagerDuty schedule | platform-oncall@company.com
- **Security On-Call**: security-oncall@company.com

## Review and Approval Process

### Review Expectations

All wiki content updates follow a structured review process to ensure quality and accuracy:

#### 1. Self-Review
Author responsibilities before submission:
- [ ] Template compliance (headers, metadata)
- [ ] Link validation (no 404s)
- [ ] Spelling and grammar check
- [ ] Code samples tested and working
- [ ] "Last Reviewed" date updated

#### 2. Peer Review
At least 1 team member reviews for:
- Technical accuracy
- Clarity and readability
- Completeness
- Consistency with existing content
- Security considerations

#### 3. Owner Approval
Section owner (from Wiki Section Ownership table) approves before merge:
- Content aligns with section goals
- Meets SLA requirements
- No policy conflicts
- Appropriate level of detail

#### 4. Fast-Track Process (Emergencies Only)

For **operational emergencies** (incidents, critical runbook updates):

**Criteria for Fast-Track:**
- Incident in progress
- Critical system failure
- Security vulnerability mitigation
- Production outage response

**Fast-Track Process:**
1. Create PR with `[URGENT]` prefix
2. Notify owner team via Slack/Teams immediately
3. Self-review + automated checks only required
4. Owner approval within **4 hours**
5. Peer review can happen **post-merge**
6. Document reason for fast-track in PR

**Example:**
```
PR Title: [URGENT] Update failure detection runbook for new monitoring alerts
Reason: Active incident - need to document new response procedure
```

### Standard vs. Fast-Track Decision Matrix

| Situation | Process | Review SLA | Approvals |
|-----------|---------|------------|-----------|
| **Documentation update** | Standard | Per section SLA | Self + Peer + Owner |
| **New feature docs** | Standard | Per section SLA | Self + Peer + Owner |
| **Active incident runbook** | Fast-Track | 4 hours | Self + Owner (peer post-merge) |
| **Security vulnerability fix** | Fast-Track | 4 hours | Self + Owner (peer post-merge) |
| **Post-incident update** | Standard | 3 days | Self + Peer + Owner |
| **Quarterly review update** | Standard | Per section SLA | Self + Peer + Owner |

## Quarterly Review Schedule

### Review Cadence by Quarter

**Q1 (January):**
- Overview section (all pages)
- Architecture section (all pages)
- Review completed by: January 31

**Q2 (April):**
- Governance section (all pages)
- Roadmap section (all pages)
- Review completed by: April 30

**Q3 (July):**
- Getting Started section (all pages)
- Reference section (all pages)
- Review completed by: July 31

**Q4 (October):**
- Operations section (all pages)
- All runbooks (comprehensive audit)
- Review completed by: October 31

### Quarterly Review Process

1. **Owner team audits all section pages** (Week 1-2)
   - Verify technical accuracy
   - Test all code samples and commands
   - Check all internal and external links
   - Validate screenshots and diagrams

2. **Update "Last Reviewed" metadata** (Week 2-3)
   - Update date on each page
   - Note any major changes made
   - Flag pages needing significant updates

3. **Fix broken links and outdated content** (Week 3)
   - Repair any broken links
   - Update version numbers
   - Refresh screenshots if needed
   - Update deprecated information

4. **Archive obsolete pages** (Week 3-4)
   - Identify pages no longer relevant
   - Add deprecation notice
   - Create redirect if replacement exists
   - Move to archive section

5. **Report to platform-lead** (Week 4)
   - Summary of pages reviewed
   - List of changes made
   - Outstanding issues or gaps
   - Recommendations for improvements

### Review Tracking Template

```markdown
## Q1 2026 Review: Overview Section

**Reviewer**: @team-member  
**Review Date**: January 15, 2026  
**Status**: ✅ Complete

### Pages Reviewed
- [x] Overview/Home - Updated, links verified
- [x] Overview/Platform-Vision - Current, no changes
- [x] Overview/Multi-Cloud-Strategy - Updated cloud provider info
- [x] Overview/Repository-Ecosystem - Added new repository
- [x] Overview/Key-Concepts - Current, no changes

### Issues Found
1. Broken link to external AWS docs - Fixed
2. Outdated screenshot in Repository-Ecosystem - Updated
3. Missing new repository in ecosystem diagram - Added

### Recommendations
- Consider adding video walkthrough for Platform-Vision
- Update Multi-Cloud-Strategy after Q2 expansion plans finalize
```

## Last-Reviewed Metadata Policy

### Required on All Wiki Pages

Every wiki page **must** include the last-reviewed metadata at the top:

```markdown
> **Last Reviewed**: YYYY-MM-DD | **Owner**: @team-name
```

**Example:**
```markdown
# Getting Started Guide

> **Last Reviewed**: 2026-01-05 | **Owner**: @platform-team

Welcome to the AI Control Plane...
```

### Metadata Requirements

- **Last Reviewed**: ISO 8601 date format (YYYY-MM-DD)
- **Owner**: Team handle from Wiki Section Ownership table
- **Optional**: Reviewer name for accountability

### Review Status Calculation

Based on section SLA and last reviewed date:

| Section | SLA | Last Reviewed | Days Since | Status |
|---------|-----|---------------|------------|--------|
| Operations/Runbooks | 3 days | 2026-01-03 | 2 days | 🟢 Green (within SLA) |
| Getting Started | 1 week | 2025-12-30 | 6 days | 🟡 Yellow (approaching, 86% elapsed) |
| Architecture | 2 weeks | 2025-12-15 | 21 days | 🔴 Red (overdue by 7 days) |

### Auto-Reminder (Future Enhancement)

**Planned implementation** (not yet active):
- GitHub Action creates issue 2 weeks before review due
- Issue assigned to owner team automatically
- Reminder in team Slack channel
- Escalation if SLA exceeded by 50%

## Incident Docs and Runbooks Change Policy

### Fast-Track for Operational Emergencies

Critical operational content requires expedited review process during incidents.

#### When to Use Fast-Track

**Use fast-track for:**
- Active production incident requiring new runbook steps
- Security vulnerability requiring immediate documentation
- System failure with new recovery procedures
- Critical monitoring alert requiring response documentation

**Do NOT use fast-track for:**
- Routine runbook improvements
- Post-incident documentation (use standard 3-day SLA)
- Clarification updates
- Formatting changes

#### Fast-Track Process Details

1. **Create PR with `[URGENT]` prefix**
   ```
   Title: [URGENT] Add runbook for Redis failover procedure
   Labels: urgent, runbook, operations
   ```

2. **Notify owner team immediately**
   - Post in team Slack channel: `#operations` or `#sre-oncall`
   - Tag owner team: `@operations-team urgent PR needs review`
   - Include incident ticket reference if applicable

3. **Self-review + automated checks**
   - Complete self-review checklist
   - Ensure automated tests pass
   - Verify no security issues
   - No peer review required initially

4. **Owner approval within 4 hours**
   - Owner reviews for accuracy and completeness
   - Checks alignment with operational procedures
   - Approves or requests critical changes only
   - Merges if approved

5. **Post-merge peer review**
   - Peer review completed within 24 hours after merge
   - Focus on quality improvements
   - Create follow-up PR if issues found
   - Document lessons learned

#### Standard Process for Non-Urgent Operations Content

For **non-urgent** operational content (routine updates, improvements):

1. **Standard PR creation**
   - Clear title describing change
   - Appropriate labels (operations, runbook, etc.)
   - Link to related issues

2. **Peer review required**
   - At least 1 team member reviews
   - Focus on technical accuracy and clarity
   - Verify testing and validation

3. **Owner approval required**
   - Owner confirms alignment with standards
   - Checks for consistency
   - Approves merge

4. **3-day SLA for review/merge**
   - Reviewer responds within 3 days
   - Owner approves within 3 days
   - Merge after all approvals

### Runbook Quality Standards

All runbooks (fast-track or standard) must meet these requirements:

**Required sections:**
- Clear problem statement
- Prerequisites and access requirements
- Step-by-step procedures
- Validation steps
- Rollback procedures
- Escalation contacts

**Quality checklist:**
- [ ] Commands tested in appropriate environment
- [ ] All parameters explained
- [ ] Expected outputs documented
- [ ] Error conditions handled
- [ ] Recovery steps included
- [ ] Ownership and last-reviewed date present

## Ownership Change Process

### When Ownership Changes Needed

Ownership reassignment may be needed when:
- Team structure changes
- Expertise shifts between teams
- Workload rebalancing required
- Repository archived or deprecated

### Change Request Process

1. **Submit ownership change request**
   - Create issue in ai-control-plane-workspace
   - Title: `[OWNERSHIP] Request ownership change for [section/repo]`
   - Explain rationale for change
   - Tag current and proposed owners

2. **Discussion and approval**
   - Current owner acknowledges
   - Proposed owner confirms acceptance
   - Platform lead reviews and approves
   - Governance team validates

3. **Update ownership documentation**
   - Update this Ownership Matrix page
   - Update docs/wiki-planning/OWNERSHIP-MATRIX.md
   - Update CODEOWNERS if applicable
   - Announce in team channels

4. **Knowledge transfer**
   - Current owner conducts handoff meeting
   - Share context, pain points, improvements needed
   - Transfer access if required
   - Schedule follow-up after 30 days

### Escalation for Ownership Disputes

If teams disagree on ownership assignments:

1. **Level 1**: Team leads discuss and attempt resolution
2. **Level 2**: Engineering manager mediates
3. **Level 3**: Architecture team provides technical guidance
4. **Level 4**: Platform Governance Board makes final decision

## Contact Information

### Team Aliases
- **Platform Team**: platform-team@company.com | [Slack: #platform-team]
- **DevOps Team**: devops-team@company.com | [Slack: #devops]
- **SRE Team**: sre-team@company.com | [Slack: #sre-oncall]
- **Frontend Team**: frontend-team@company.com | [Slack: #frontend]
- **Governance Team**: governance-team@company.com | [Slack: #governance]
- **Security Team**: security-team@company.com | [Slack: #security]
- **Compliance Team**: compliance-team@company.com | [Slack: #compliance]
- **Operations Team**: operations-team@company.com | [Slack: #operations]
- **Documentation Team**: documentation-team@company.com | [Slack: #docs]
- **API Team**: api-team@company.com | [Slack: #api]
- **Product Team**: product-team@company.com | [Slack: #product]
- **Architecture Team**: architecture-team@company.com | [Slack: #architecture]
- **AI/ML Team**: ai-ml-team@company.com | [Slack: #ai-ml]

### On-Call Contacts
- **SRE On-Call**: See PagerDuty schedule
- **Platform On-Call**: See PagerDuty schedule
- **Security On-Call**: security-oncall@company.com

## See Also

- [Contribution Guide](Contribution-Guide) - How to contribute and review process
- [Change Management](Change-Management) - Change approval process
- [Operations Overview](../Operations/Overview) - Operational procedures
- [Incident Response](../Operations/Runbooks/Incident-Response) - Incident handling (coming soon)
- [IA Map](../../docs/wiki-planning/IA-MAP.md) - Wiki information architecture
- [WIKI_CONTRIBUTING.md](../../WIKI_CONTRIBUTING.md) - Detailed wiki contribution workflow

---

**Last Updated**: 2026-01-05  
**Owner**: @governance-team  
**Review Cycle**: Quarterly (Q2)
