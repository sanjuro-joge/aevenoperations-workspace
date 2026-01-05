# Wiki Ownership Matrix

**Version**: 1.0  
**Last Updated**: 2026-01-05  
**Purpose**: Defines ownership, review SLAs, and maintenance responsibilities for wiki content

---

## Overview

This document defines ownership assignments, review expectations, and maintenance processes for all sections of the AI Control Plane Wiki. It serves as the authoritative source for wiki governance and complements the [IA Map](IA-MAP.md) with operational ownership details.

### Key Objectives

1. **Accountability**: Clear ownership ensures content is maintained and accurate
2. **Quality**: SLAs and review processes maintain high documentation standards
3. **Timeliness**: Update cadences keep content current and relevant
4. **Responsiveness**: Fast-track processes enable rapid updates during incidents

---

## Wiki Section Ownership

Map wiki sections to responsible teams/roles with clear SLAs and update expectations:

| Wiki Section | Primary Owner | Secondary Owner | Review SLA | Update Cadence | Quarterly Review |
|--------------|---------------|-----------------|------------|----------------|------------------|
| **Overview** | @platform-team | @documentation-team | 2 weeks | Quarterly | Q1 (January) |
| **Getting Started** | @platform-team | @operations-team | 1 week | Monthly | Q3 (July) |
| **Architecture** | @platform-team | @security-team | 2 weeks | Quarterly | Q1 (January) |
| **Operations** | @operations-team | @platform-team | 1 week | Monthly | Q4 (October) |
| **Operations/Runbooks** | @operations-team | @sre-team | 3 days | Bi-weekly | Q4 (October) |
| **Governance** | @security-team | @compliance-team | 1 week | Quarterly | Q2 (April) |
| **Reference** | @platform-team | @api-team | 2 weeks | Per release | Q3 (July) |
| **Roadmap** | @platform-team | @product-team | 1 week | Monthly | Q2 (April) |

### Rationale for Ownership Assignments

#### Overview Section → Platform Team
**Reasoning**: Platform team has the broadest understanding of the entire system and strategic vision. They are best positioned to maintain high-level overview content that introduces the platform to new users and stakeholders.

**Key Responsibilities**:
- Platform vision and strategy communication
- Multi-cloud strategy documentation
- Repository ecosystem overview
- Glossary and key concepts

#### Getting Started → Platform Team
**Reasoning**: Platform team designs the developer experience and understands the complete onboarding journey. They own the tools and processes that new users interact with first.

**Key Responsibilities**:
- Onboarding documentation
- Quick start guides
- Environment setup instructions
- Common workflows

#### Architecture → Platform Team
**Reasoning**: Platform team architects the system design and makes key technical decisions. They have the deepest understanding of component interactions and design patterns.

**Secondary Owner**: Security team provides security architecture review and ensures security considerations are properly documented.

**Key Responsibilities**:
- System architecture documentation
- Component models and interactions
- Design patterns and decisions
- Technical diagrams

#### Operations → Operations Team
**Reasoning**: Operations team runs the platform day-to-day and responds to operational issues. They have first-hand experience with operational procedures and pain points.

**Key Responsibilities**:
- Operational procedures
- Monitoring guidance
- General troubleshooting
- Dashboard documentation

#### Operations/Runbooks → Operations Team
**Reasoning**: Operations team creates and maintains runbooks based on incident experience. They are on-call and use these runbooks to respond to production issues.

**Secondary Owner**: SRE team provides reliability engineering perspective and validates runbook effectiveness.

**Key Responsibilities**:
- Incident response procedures
- Failure detection and diagnosis
- Recovery procedures
- Escalation paths

**Special Considerations**:
- Fastest SLA (3 days) due to critical nature
- Fast-track process available for emergencies
- Most frequent updates (bi-weekly)

#### Governance → Security Team
**Reasoning**: Security team owns governance policies and compliance frameworks. They ensure platform adheres to regulatory requirements and security standards.

**Secondary Owner**: Compliance team provides regulatory expertise and audit support.

**Key Responsibilities**:
- Governance policies
- Compliance frameworks
- Security standards
- Audit procedures

#### Reference → Platform Team
**Reasoning**: Platform team develops APIs, CLIs, and tools that require technical reference documentation. They maintain the authoritative specifications.

**Secondary Owner**: API team provides API design expertise and ensures documentation completeness.

**Key Responsibilities**:
- API documentation
- CLI reference
- Configuration schemas
- Technical specifications

**Update Cadence**: Aligned with software releases to keep documentation synchronized with code changes.

#### Roadmap → Platform Team
**Reasoning**: Platform team coordinates strategic direction and maintains roadmap visibility. While platform lead provides input, having team ownership ensures continuity during leadership transitions.

**Secondary Owner**: Product team provides market perspective and customer feedback.

**Key Responsibilities**:
- Feature roadmap
- Release planning
- Changelog maintenance
- Strategic vision

---

## SLA Definitions

### Review SLA Explanation

Review SLA defines the maximum time allowed between content reviews to ensure accuracy and currency:

- **3 days**: Critical operations content (runbooks, incidents)
  - **Why**: Used during active incidents, must be current
  - **Impact if outdated**: Failed incident response, extended outages
  
- **1 week**: Frequently accessed content (getting started, operations)
  - **Why**: High traffic from new users and daily operations
  - **Impact if outdated**: Poor onboarding experience, operational confusion
  
- **2 weeks**: Technical architecture and reference docs
  - **Why**: Technical content that changes with releases
  - **Impact if outdated**: Incorrect implementations, architecture drift
  
- **Quarterly**: Strategic content (overview, governance, roadmap)
  - **Why**: High-level content that changes less frequently
  - **Impact if outdated**: Misalignment with strategic direction

### Update Cadence Explanation

Update cadence defines when content should be reviewed for updates:

- **Bi-weekly**: Operational runbooks requiring frequent updates
  - After each incident (as needed)
  - Proactive review every 2 weeks
  
- **Monthly**: User-facing guides and roadmap content
  - Getting Started after major feature releases
  - Roadmap at end of each month
  
- **Quarterly**: Strategic and architectural documentation
  - Architecture after major design changes
  - Governance after policy updates
  - Overview at strategic planning milestones
  
- **Per release**: Technical reference tied to software releases
  - API docs with each API version
  - CLI reference with tool updates
  - Configuration schemas when formats change

---

## Review and Approval Process

### Standard Review Process

All wiki content updates follow this process unless fast-track criteria are met:

#### Step 1: Self-Review
Author completes before requesting review:
- [ ] Template compliance (headers, metadata, structure)
- [ ] Link validation (no broken links, correct anchors)
- [ ] Spelling and grammar check
- [ ] Code samples tested in appropriate environment
- [ ] Screenshots current and accurate
- [ ] "Last Reviewed" metadata updated

#### Step 2: Peer Review
At least 1 team member from same team reviews:
- Technical accuracy of content
- Clarity and readability
- Completeness (all required sections present)
- Consistency with existing content style
- Security considerations addressed
- No sensitive information exposed

#### Step 3: Owner Approval
Section owner (from Wiki Section Ownership table) provides final approval:
- Content aligns with section goals and standards
- Meets SLA requirements
- No policy conflicts or contradictions
- Appropriate level of technical detail
- Cross-references are correct

#### Step 4: Merge and Publish
After all approvals:
- Merge pull request
- Verify wiki page updated correctly
- Announce significant changes in relevant channels
- Update related documentation if needed

### Fast-Track Process (Emergencies Only)

For **operational emergencies** requiring immediate documentation updates:

#### Criteria for Fast-Track

Use fast-track **only** when:
- ✅ Active production incident requiring new procedures
- ✅ Critical security vulnerability requiring immediate documentation
- ✅ System failure with new recovery steps discovered
- ✅ Critical monitoring alert requiring response documentation

Do **not** use fast-track for:
- ❌ Routine runbook improvements or clarifications
- ❌ Post-incident documentation (use standard 3-day SLA)
- ❌ Formatting changes or link fixes
- ❌ New features or non-urgent updates

#### Fast-Track Steps

1. **Create PR with `[URGENT]` prefix**
   ```
   Title: [URGENT] Update Redis failover runbook for new cluster topology
   Labels: urgent, runbook, operations, incident-12345
   
   Reason: Active P1 incident - new recovery procedure needed immediately
   Incident: https://incident-tracker/12345
   ```

2. **Notify owner team immediately**
   - Slack: `@operations-team URGENT PR needs review: [link]`
   - Email: operations-team@company.com with HIGH priority
   - Include incident ticket reference
   - Explain urgency and impact

3. **Self-review + automated checks only**
   - Complete self-review checklist
   - Ensure automated tests/checks pass
   - Verify no security issues introduced
   - **Peer review NOT required initially**

4. **Owner approval within 4 hours**
   - Owner reviews for critical accuracy
   - Checks operational correctness
   - Approves or requests **critical** changes only
   - Minor issues can be addressed post-merge
   - Merges immediately upon approval

5. **Post-merge peer review within 24 hours**
   - Peer review completed after merge
   - Focus on quality improvements
   - Create follow-up PR if issues found
   - Document in incident post-mortem

#### Fast-Track Decision Matrix

| Situation | Process | Review Time | Approvals Required |
|-----------|---------|-------------|-------------------|
| Active P1 incident | Fast-Track | 4 hours | Self + Owner |
| Security CVE response | Fast-Track | 4 hours | Self + Owner |
| Critical system down | Fast-Track | 4 hours | Self + Owner |
| Post-incident update | Standard | 3 days | Self + Peer + Owner |
| Runbook improvement | Standard | 3 days | Self + Peer + Owner |
| Documentation clarification | Standard | Per SLA | Self + Peer + Owner |

---

## Quarterly Review Schedule

### Review Calendar

| Quarter | Months | Sections to Review | Completion Deadline |
|---------|--------|-------------------|---------------------|
| **Q1** | Jan-Mar | Overview, Architecture | January 31 |
| **Q2** | Apr-Jun | Governance, Roadmap | April 30 |
| **Q3** | Jul-Sep | Getting Started, Reference | July 31 |
| **Q4** | Oct-Dec | Operations, All Runbooks | October 31 |

### Comprehensive Review Process

Each quarterly review follows this structured process:

#### Week 1-2: Audit All Pages
Owner team reviews every page in assigned sections:
- Read through entire page for accuracy
- Test all code samples and commands
- Click every internal and external link
- View all screenshots and diagrams
- Check for outdated version references
- Identify missing or incomplete content

#### Week 2-3: Update Metadata
Update "Last Reviewed" on all pages:
```markdown
> **Last Reviewed**: 2026-01-15 | **Owner**: @platform-team
```
- Note any major changes made during review
- Flag pages needing significant future updates
- Document technical debt or improvement opportunities

#### Week 3: Fix Issues
Address problems found during audit:
- Repair broken links (update or remove)
- Update version numbers and references
- Refresh screenshots if UI changed
- Correct outdated procedures
- Update deprecated APIs or commands
- Clarify confusing sections

#### Week 3-4: Archive Obsolete Content
Handle content no longer relevant:
1. Add deprecation notice to page
2. Explain what replaced it (if applicable)
3. Create redirect to replacement page
4. Move to archive section or delete if truly obsolete
5. Update all pages that linked to archived content

#### Week 4: Report Results
Submit review summary to platform-lead:

```markdown
## Q1 2026 Review: Architecture Section

**Team**: Platform Team  
**Reviewer**: @john-architect  
**Review Date**: January 15-28, 2026  
**Status**: ✅ Complete

### Summary
- **Pages Reviewed**: 6
- **Pages Updated**: 4
- **Pages Archived**: 0
- **Broken Links Fixed**: 3
- **Screenshots Updated**: 2

### Pages Reviewed
1. ✅ Architecture/System-Overview - Updated component diagram
2. ✅ Architecture/Component-Model - Current, no changes needed
3. ✅ Architecture/Hub-Spoke-Topology - Updated for new repos
4. ✅ Architecture/Security-Architecture - Added zero-trust details
5. ✅ Architecture/Multi-Cloud-Architecture - Current, no changes
6. ✅ Architecture/Data-Architecture - Updated backup strategy

### Issues Found and Fixed
1. Broken link to Terraform registry - Updated to current URL
2. Component diagram outdated - Added 2 new services
3. Screenshot of Azure portal outdated - Refreshed with current UI

### Outstanding Items
- Security Architecture needs deeper zero-trust documentation (tracked in issue #234)
- Multi-Cloud Architecture should include GCP details after Q2 expansion

### Recommendations
- Consider adding Mermaid diagrams for component interactions
- Create video walkthrough for System Overview
- Schedule deeper dive session on data architecture changes
```

---

## Last-Reviewed Metadata Policy

### Metadata Requirements

**Every wiki page must include** this metadata block immediately after the title:

```markdown
# Page Title

> **Last Reviewed**: YYYY-MM-DD | **Owner**: @team-name

Brief page description...
```

### Format Specifications

- **Date Format**: ISO 8601 (YYYY-MM-DD), e.g., `2026-01-05`
- **Owner Format**: GitHub team handle with @ prefix, e.g., `@platform-team`
- **Optional**: Add individual reviewer: `**Reviewer**: @username`
- **Placement**: Immediately after H1 title, before any other content

### Example Implementations

**Minimal (required):**
```markdown
# Deployment Runbook

> **Last Reviewed**: 2026-01-05 | **Owner**: @operations-team

This runbook describes...
```

**With Individual Reviewer:**
```markdown
# API Reference

> **Last Reviewed**: 2026-01-05 | **Owner**: @platform-team | **Reviewer**: @jane-dev

Complete API documentation...
```

**With Navigation (recommended):**
```markdown
# Security Architecture

**Navigation**: Home > Architecture > Security Architecture

> **Last Reviewed**: 2026-01-05 | **Owner**: @platform-team

Overview of security design...
```

### Review Status Calculation

Status is calculated based on section SLA and days since last review:

| Status | Calculation | Meaning |
|--------|-------------|---------|
| 🟢 **Green** | Days since review ≤ SLA | Within SLA, no action needed |
| 🟡 **Yellow** | Days since review > 80% of SLA | Approaching deadline, schedule review soon |
| 🔴 **Red** | Days since review > SLA | Overdue, immediate review required |

**Example Calculations:**

```
Section: Operations/Runbooks (SLA: 3 days)
Last Reviewed: 2026-01-03
Today: 2026-01-05
Days Since: 2 days
Status: 🟢 Green (2 ≤ 3)

Section: Getting Started (SLA: 7 days)
Last Reviewed: 2025-12-30
Today: 2026-01-05
Days Since: 6 days
Percentage: 85% (6/7)
Status: 🟡 Yellow (> 80% threshold)

Section: Architecture (SLA: 14 days)
Last Reviewed: 2025-12-15
Today: 2026-01-05
Days Since: 21 days
Status: 🔴 Red (21 > 14, overdue by 7 days)
```

### Future Enhancement: Auto-Reminders

**Planned implementation** (not yet active):

#### Automated Reminder System
- GitHub Action runs daily to check review status
- Creates issue 2 weeks before quarterly review due
- Assigns issue to owner team automatically
- Posts reminder in team Slack channel
- Escalates if SLA exceeded by 50%

#### Reminder Issue Template
```markdown
Title: [REVIEW DUE] Quarterly review needed: Architecture section

**Section**: Architecture  
**Owner**: @platform-team  
**Due Date**: January 31, 2026  
**Days Remaining**: 14

## Pages Requiring Review
- [ ] Architecture/System-Overview (last: 2025-10-15)
- [ ] Architecture/Component-Model (last: 2025-10-12)
- [ ] Architecture/Hub-Spoke-Topology (last: 2025-10-18)
- [ ] Architecture/Security-Architecture (last: 2025-10-20)
- [ ] Architecture/Multi-Cloud-Architecture (last: 2025-10-14)
- [ ] Architecture/Data-Architecture (last: 2025-10-16)

## Action Items
1. Schedule team review session
2. Audit all pages for accuracy
3. Test all links and examples
4. Update metadata after review
5. Submit completion report

See [Quarterly Review Process](#quarterly-review-schedule) for details.
```

---

## Escalation Paths

### Escalation for Technical Disputes

When teams disagree on content accuracy or technical approach:

1. **Level 1: Team Discussion** (1-2 days)
   - Owner and contributor discuss technical points
   - Review documentation and code
   - Attempt to reach consensus

2. **Level 2: Team Lead Review** (2-3 days)
   - Escalate to owner team lead
   - Team leads from both sides meet
   - Technical lead provides guidance

3. **Level 3: Architecture Team** (3-5 days)
   - Architecture team reviews technical merits
   - Provides authoritative technical guidance
   - Decision binding unless escalated further

4. **Level 4: Platform Governance Board** (1 week)
   - Final authority on technical disputes
   - Strategic and business impact considered
   - Decision is final

### Escalation for Ownership Disputes

When teams disagree on ownership assignments:

1. **Level 1: Team Leads** (1 week)
   - Current and proposed owner team leads discuss
   - Review workload and expertise
   - Attempt to reach agreement

2. **Level 2: Engineering Manager** (1 week)
   - Engineering manager mediates discussion
   - Reviews team capacity and skills
   - Proposes compromise solution

3. **Level 3: Architecture Team** (1 week)
   - Architecture team provides technical perspective
   - Evaluates which team is best positioned
   - Recommends ownership assignment

4. **Level 4: Platform Governance Board** (2 weeks)
   - Final decision on ownership
   - Considers strategic implications
   - Approves knowledge transfer plan

### Escalation for SLA Violations

When content review SLAs are consistently missed:

1. **First Occurrence**: Reminder notification
   - Automated reminder to owner team
   - No formal escalation

2. **Second Occurrence (within quarter)**: Team Lead Notification
   - Owner team lead notified
   - Request explanation and corrective action

3. **Third Occurrence (within quarter)**: Engineering Manager Review
   - Review team capacity and priorities
   - Consider reassigning ownership
   - Provide additional resources if needed

4. **Pattern of Violations**: Governance Board Review
   - Evaluate if ownership model needs adjustment
   - Consider workload rebalancing
   - May mandate ownership changes

---

## Ownership Change Process

### When Ownership Changes Are Needed

Ownership reassignment may be necessary when:

#### Organizational Changes
- Team restructuring or reorganization
- Team renamed or merged
- Department realignment
- Headcount changes affecting capacity

#### Expertise Shifts
- Team develops new expertise area
- Original owner team loses expertise (attrition)
- New technology adoption requires different skills
- Specialization increases in specific domain

#### Workload Rebalancing
- Team overloaded with responsibilities
- Uneven distribution of ownership
- New priorities require focus shift
- Capacity constraints identified

#### Content Changes
- Section scope expands beyond original team
- Content no longer aligns with team focus
- Repository archived or deprecated
- New section created requiring ownership

### Step-by-Step Change Process

#### 1. Submit Ownership Change Request

Create issue in ai-control-plane-workspace repository:

```markdown
Title: [OWNERSHIP] Request ownership change: Operations/Runbooks → SRE Team

**Current Owner**: @operations-team  
**Proposed Owner**: @sre-team  
**Section**: Operations/Runbooks  

**Rationale**:
SRE team now has primary on-call responsibility and creates most runbooks based on 
incident response. Operations team supports but is not primarily responsible for 
runbook maintenance. This change aligns ownership with operational reality.

**Impact Assessment**:
- SRE team confirms they have capacity
- Operations team agrees and will remain as secondary owner
- No gaps in coverage during transition
- SRE team already familiar with content

**Proposed Timeline**:
- Week 1: Approval and announcement
- Week 2: Knowledge transfer session
- Week 3: Documentation updates
- Week 4: Handoff complete

**Approval**:
- [ ] @operations-team (current owner acknowledges)
- [ ] @sre-team (proposed owner accepts)
- [ ] @platform-lead (approves change)
- [ ] @governance-team (validates process)
```

#### 2. Discussion and Approval

**Current Owner Responsibilities**:
- Acknowledge request within 3 business days
- Provide context on current state
- Identify any concerns or risks
- Suggest improvements to transition plan

**Proposed Owner Responsibilities**:
- Confirm acceptance within 3 business days
- Verify team has capacity
- Identify resource needs
- Commit to ownership responsibilities

**Platform Lead Review**:
- Evaluate strategic alignment
- Consider workload balance
- Assess impact on other priorities
- Approve or request modifications

**Governance Team Validation**:
- Ensure process followed correctly
- Verify documentation will be updated
- Check for any compliance implications
- Add to governance meeting agenda if needed

#### 3. Update Ownership Documentation

After approval, update all relevant documentation:

**Required Updates**:
1. This file (docs/wiki-planning/OWNERSHIP-MATRIX.md)
   - Update ownership table
   - Update rationale section
   - Add change to history log

2. Wiki page (wiki/Governance/Ownership-Matrix.md)
   - Update Wiki Section Ownership table
   - Update last reviewed date

3. CODEOWNERS file (if applicable)
   - Update GitHub CODEOWNERS for any related repositories
   - Ensures proper PR review routing

4. Team documentation
   - Update team runbooks
   - Update on-call procedures
   - Update escalation contacts

**Change Announcement**:
```markdown
Subject: Ownership Change: Operations/Runbooks → SRE Team

Effective Date: January 15, 2026

We are updating ownership of the Operations/Runbooks wiki section:

**Old**: @operations-team (primary), @sre-team (secondary)  
**New**: @sre-team (primary), @operations-team (secondary)

**Reason**: Aligns ownership with on-call responsibility and current runbook authors.

**Impact**: 
- Future runbook changes should be reviewed by SRE team
- Operations team remains as backup reviewer
- No change to existing runbooks

**Questions**: Contact @sre-team-lead or @platform-lead

Posted to: #sre-oncall, #operations, #platform-team, #governance
```

#### 4. Knowledge Transfer

Structured handoff ensures smooth transition:

**Knowledge Transfer Meeting** (2 hours):
- Current owner presents:
  - Section overview and history
  - Current pain points
  - Improvement opportunities
  - Common issues and questions
  - Important links and resources

- Proposed owner asks:
  - Clarifying questions
  - Process questions
  - Tool and access questions
  - Identifies knowledge gaps

- Document action items:
  - Access provisioning needed
  - Documentation gaps to fill
  - Follow-up meetings needed

**Transfer Checklist**:
- [ ] Knowledge transfer meeting completed
- [ ] Access to tools and systems provisioned
- [ ] Editor permissions on wiki granted
- [ ] Added to relevant Slack channels
- [ ] Added to relevant email lists
- [ ] Introduced to key stakeholders
- [ ] Review quarterly schedule
- [ ] Set up 30-day follow-up meeting

**30-Day Follow-Up**:
- Review how transition went
- Address any issues encountered
- Answer remaining questions
- Adjust process if needed
- Document lessons learned

### Change History Log

Document all ownership changes for future reference:

| Date | Section | Old Owner | New Owner | Reason | Issue |
|------|---------|-----------|-----------|--------|-------|
| 2026-01-05 | Initial | N/A | Various | Initial ownership assignments | N/A |
| TBD | TBD | TBD | TBD | TBD | TBD |

---

## Repository Ownership

For completeness, repository ownership is also documented here (cross-reference with wiki):

| Repository | Primary Owner | Backup Owner | Key Responsibilities |
|------------|---------------|--------------|---------------------|
| **ai-control-plane-workspace** | @platform-team | @devops-team | Central orchestration, automation, documentation |
| **ai-control-plane** | @platform-team | @architecture-team | Core governance engine, policy management |
| **AISolution** | @ai-ml-team | @platform-team | AI solution implementation, model deployment |
| **ai-control-plane-ui** | @frontend-team | @platform-team | User interface, dashboards, UX |
| **control-plane-docs-service** | @devops-team | @platform-team | Documentation services, content management |
| **vmpatching** | @operations-team | @sre-team | Infrastructure operations, VM patching |

---

## Contact Information

### Owner Team Contacts

| Team | Email | Slack | On-Call |
|------|-------|-------|---------|
| **Platform Team** | platform-team@company.com | #platform-team | PagerDuty schedule |
| **DevOps Team** | devops-team@company.com | #devops | Business hours |
| **SRE Team** | sre-team@company.com | #sre-oncall | PagerDuty schedule |
| **Operations Team** | operations-team@company.com | #operations | Business hours |
| **Frontend Team** | frontend-team@company.com | #frontend | Business hours |
| **Security Team** | security-team@company.com | #security | security-oncall@company.com |
| **Governance Team** | governance-team@company.com | #governance | Business hours |
| **Compliance Team** | compliance-team@company.com | #compliance | Business hours |
| **Documentation Team** | documentation-team@company.com | #docs | Business hours |
| **API Team** | api-team@company.com | #api | Business hours |
| **Product Team** | product-team@company.com | #product | Business hours |
| **Architecture Team** | architecture-team@company.com | #architecture | Business hours |
| **AI/ML Team** | ai-ml-team@company.com | #ai-ml | Business hours |

### Escalation Contacts

| Role | Contact | Use Case |
|------|---------|----------|
| **Platform Lead** | platform-lead@company.com | Strategic decisions, ownership disputes |
| **Engineering Manager** | engineering-manager@company.com | Resource allocation, team issues |
| **Architecture Lead** | architecture-lead@company.com | Technical disputes, design decisions |
| **Security On-Call** | security-oncall@company.com | Security incidents, vulnerabilities |
| **SRE On-Call** | See PagerDuty | Production incidents, system outages |

---

## Related Documents

- [IA Map](IA-MAP.md) - Wiki information architecture and structure
- [Migration Plan](MIGRATION-PLAN.md) - Wiki content migration strategy
- [Wiki Governance Page](../../wiki/Governance/Ownership-Matrix.md) - Published wiki version
- [Contribution Guide](../../wiki/Governance/Contribution-Guide.md) - How to contribute
- [WIKI_CONTRIBUTING.md](../../WIKI_CONTRIBUTING.md) - Detailed contribution workflow

---

## Document History

| Version | Date | Author | Changes |
|---------|------|--------|---------|
| 1.0 | 2026-01-05 | @governance-team | Initial ownership matrix creation for Phase 3 |

---

**Document Owner**: @governance-team  
**Review Cycle**: Quarterly (Q2 - April)  
**Next Review**: 2026-04-30
