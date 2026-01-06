# Wiki Improvement Issue Template

Use this template to create follow-up issues for improvements identified in the Wiki Adoption Survey.

---

## Issue Title Format
```
[Wiki Improvement] [Category]: [Brief Description]
```

**Examples**:
- `[Wiki Improvement] Content: Add Multi-Cloud Integration Patterns`
- `[Wiki Improvement] Navigation: Improve Architecture Section Findability`
- `[Wiki Improvement] Quality: Update Outdated Runbooks`

---

## Issue Template

### Background
**Source**: Wiki Adoption Survey Results ([link to WIKI-ADOPTION-SURVEY-RESULTS.md])  
**Feedback Theme**: [Content Gap / Navigation / Quality / Feature Request]  
**Mentions**: [N] survey respondents mentioned this  
**Priority**: [High / Medium / Low]

### Problem Statement
[1-2 sentences describing the issue from user perspective]

**Representative Feedback**:
> [Anonymized quote from survey Q7]

> [Additional quote if relevant]

### Proposed Solution
[Description of how to address the feedback]

**Implementation Steps**:
1. [Step 1]
2. [Step 2]
3. [Step 3]

### Success Criteria
- [ ] [Measurable outcome 1]
- [ ] [Measurable outcome 2]
- [ ] [User validation if possible]

### Affected Wiki Sections
- [ ] [Section 1] (e.g., Architecture/System-Overview)
- [ ] [Section 2]
- [ ] [Section 3]

### Dependencies
- Depends on: [Issue #N] (if applicable)
- Blocks: [Issue #N] (if applicable)
- Related to: [Issue #N] (if applicable)

### Owner & Timeline
**Owner**: [Name / Team]  
**Target Completion**: [Date]  
**Estimated Effort**: [Hours / Days]

### Labels
Apply the following labels:
- `wiki-improvement`
- `survey-feedback`
- Priority label: `priority-high` / `priority-medium` / `priority-low`
- Category label: `content` / `navigation` / `quality` / `feature`
- Epic label: `epic-7` (relates to Wiki establishment)

---

## Examples

### Example 1: Content Gap

**Title**: `[Wiki Improvement] Content: Add API Integration Examples for Multi-Cloud`

**Background**:
- **Source**: Wiki Adoption Survey Results
- **Feedback Theme**: Content Gap
- **Mentions**: 5 respondents
- **Priority**: High

**Problem Statement**:
Platform engineers need practical examples of API integration patterns across Azure, AWS, and GCP but can't find them in the current wiki.

**Representative Feedback**:
> "Need more examples of how to integrate APIs across cloud providers - the architecture is there but missing implementation patterns"

> "Would like to see code examples for common integration scenarios"

**Proposed Solution**:
Create a new page `Architecture/Integration-Patterns/Multi-Cloud-API-Examples` with:
- Azure ↔ AWS integration examples
- Azure ↔ GCP integration examples
- Cross-cloud authentication patterns
- Error handling and retry logic examples
- Code samples in C#, Python, PowerShell

**Implementation Steps**:
1. Create page outline based on PAGE-TEMPLATE.md
2. Gather code examples from existing repositories
3. Document 3-5 common integration patterns
4. Add diagrams showing data flows
5. Link from Architecture/System-Overview and Reference/API-Reference
6. Review with 2 platform engineers
7. Publish and announce in Teams

**Success Criteria**:
- [ ] Page published with 3+ integration examples
- [ ] Code samples validated by platform engineers
- [ ] Diagrams show clear data flows
- [ ] Linked from 2+ other wiki pages
- [ ] Positive feedback from requestors

**Affected Wiki Sections**:
- [ ] Architecture/Integration-Patterns (new)
- [ ] Architecture/System-Overview (link)
- [ ] Reference/API-Reference (link)

**Owner & Timeline**:
- **Owner**: Platform Engineering Team
- **Target Completion**: 2 weeks from survey close
- **Estimated Effort**: 8-12 hours

**Labels**: `wiki-improvement`, `survey-feedback`, `priority-high`, `content`, `epic-7`

---

### Example 2: Navigation Issue

**Title**: `[Wiki Improvement] Navigation: Improve Runbook Discoverability in Operations Section`

**Background**:
- **Source**: Wiki Adoption Survey Results
- **Feedback Theme**: Navigation/Findability
- **Mentions**: 4 respondents
- **Priority**: High

**Problem Statement**:
SRE and operations team members report difficulty finding runbooks when troubleshooting incidents, even though the content exists in Operations section.

**Representative Feedback**:
> "Hard to find the right runbook when I need it - have to click through multiple pages"

> "Operations section is too nested - need better top-level index"

**Proposed Solution**:
Restructure Operations section with:
- Add "Quick Runbook Index" to Operations.md with categorized links
- Create Operations/Runbooks.md as dedicated runbook landing page
- Add search keywords and tags to each runbook
- Create incident-type to runbook mapping table
- Add "Common Scenarios" section with links

**Implementation Steps**:
1. Audit all existing runbooks in Operations section
2. Create categorization scheme (by service, by incident type, etc.)
3. Create Quick Runbook Index on Operations.md
4. Create dedicated Operations/Runbooks.md page
5. Add cross-links from Architecture pages to relevant runbooks
6. Add "Related Runbooks" section to each runbook
7. Test findability with 2 SRE team members
8. Publish and announce

**Success Criteria**:
- [ ] Quick Runbook Index published with all runbooks categorized
- [ ] Operations/Runbooks.md landing page created
- [ ] SRE team validates improved findability (informal test)
- [ ] Each runbook has "Related Runbooks" links
- [ ] Findability rating improves in next survey

**Affected Wiki Sections**:
- [ ] Operations.md (Quick Runbook Index)
- [ ] Operations/Runbooks.md (new landing page)
- [ ] All Operations/Runbook/* pages (cross-links)
- [ ] Architecture pages (links to runbooks)

**Owner & Timeline**:
- **Owner**: SRE Team Lead
- **Target Completion**: 2 weeks
- **Estimated Effort**: 6-8 hours

**Labels**: `wiki-improvement`, `survey-feedback`, `priority-high`, `navigation`, `epic-7`

---

### Example 3: Quality Issue

**Title**: `[Wiki Improvement] Quality: Update Outdated Deployment Procedures in Getting Started`

**Background**:
- **Source**: Wiki Adoption Survey Results
- **Feedback Theme**: Content Quality
- **Mentions**: 3 respondents
- **Priority**: Medium

**Problem Statement**:
Getting Started deployment procedures reference old tools and processes, causing confusion for new engineers during onboarding.

**Representative Feedback**:
> "Followed Getting Started guide but deployment steps are outdated - wasted half a day troubleshooting"

> "Deployment section needs to be updated to match current CI/CD process"

**Proposed Solution**:
- Audit Getting-Started/Quick-Start-Guide deployment section
- Update to reflect current GitHub Actions workflows
- Remove references to deprecated tools
- Add screenshots of current UI
- Verify steps with new engineer
- Add "Last Verified" date to page

**Implementation Steps**:
1. Review current Getting-Started/Quick-Start-Guide.md deployment section
2. Walk through steps manually to identify outdated content
3. Update with current GitHub Actions workflow steps
4. Add screenshots of current GitHub UI
5. Remove deprecated tool references
6. Have new engineer (or recent hire) validate steps
7. Add "Last Verified: [Date]" metadata to page
8. Publish and notify in #platform-engineering

**Success Criteria**:
- [ ] All deployment steps reflect current process
- [ ] New engineer validates steps work end-to-end
- [ ] No references to deprecated tools remain
- [ ] Screenshots show current UI
- [ ] "Last Verified" date added to page metadata
- [ ] No negative feedback on deployment steps in next survey

**Affected Wiki Sections**:
- [ ] Getting-Started/Quick-Start-Guide.md (deployment section)
- [ ] Getting-Started/Environment-Setup.md (if deployment related)
- [ ] Operations/Deployment.md (consistency check)

**Owner & Timeline**:
- **Owner**: DevOps Team
- **Target Completion**: 2 weeks
- **Estimated Effort**: 4-6 hours

**Labels**: `wiki-improvement`, `survey-feedback`, `priority-medium`, `quality`, `epic-7`

---

### Example 4: Feature Request

**Title**: `[Wiki Improvement] Feature: Add Mermaid Diagrams for Integration Flows`

**Background**:
- **Source**: Wiki Adoption Survey Results
- **Feedback Theme**: Feature Request
- **Mentions**: 6 respondents
- **Priority**: High

**Problem Statement**:
Engineers request more visual diagrams to understand system integration flows, especially for cross-project dependencies.

**Representative Feedback**:
> "More diagrams would help - especially for understanding how services connect"

> "Visual flowcharts for integration patterns would be really valuable"

> "Hard to understand architecture from text alone - need diagrams"

**Proposed Solution**:
- Create Mermaid diagrams for key integration flows
- Add to Architecture section pages
- Create reusable diagram components for common patterns
- Document how to create/edit Mermaid diagrams in wiki
- Add diagrams to:
  - Architecture/System-Overview (system-level)
  - Architecture/Integration-Patterns (pattern-level)
  - Getting-Started pages (onboarding flows)
  - Operations/Runbooks (troubleshooting flows)

**Implementation Steps**:
1. Identify 10 key integration flows needing diagrams
2. Create Mermaid diagrams for each flow
3. Add diagrams to relevant wiki pages
4. Create Governance/Diagram-Guidelines.md with Mermaid examples
5. Update wiki templates to include diagram placeholders
6. Train wiki contributors on creating Mermaid diagrams
7. Announce new diagrams and guidelines
8. Gather feedback after 2 weeks

**Success Criteria**:
- [ ] 10+ Mermaid diagrams added across wiki
- [ ] Diagram guidelines documented
- [ ] All Architecture section pages include relevant diagrams
- [ ] Key integration flows visualized
- [ ] Positive feedback on diagrams in next survey
- [ ] Diagram quality rating >4.0 (in follow-up survey)

**Affected Wiki Sections**:
- [ ] Architecture/System-Overview (system diagrams)
- [ ] Architecture/Integration-Patterns (pattern diagrams)
- [ ] Architecture/[all subsections] (specific diagrams)
- [ ] Getting-Started/* (onboarding flows)
- [ ] Operations/Runbooks/* (troubleshooting flows)
- [ ] Governance/Diagram-Guidelines.md (new - how to create diagrams)

**Dependencies**:
- Related to: Content improvements (diagrams enhance existing content)

**Owner & Timeline**:
- **Owner**: Platform Architecture Team + Wiki Contributors
- **Target Completion**: 4 weeks
- **Estimated Effort**: 16-20 hours (distributed across team)

**Labels**: `wiki-improvement`, `survey-feedback`, `priority-high`, `feature`, `enhancement`, `epic-7`

---

## Batch Creation Script

Use this checklist when creating multiple issues from survey results:

1. **Analyze Survey Results**
   - [ ] Read WIKI-ADOPTION-SURVEY-RESULTS.md
   - [ ] Identify top 5-10 improvement themes
   - [ ] Rank by priority (mentions + impact)

2. **Prepare Issue Data**
   - [ ] Extract representative quotes for each theme
   - [ ] Define clear problem statements
   - [ ] Propose specific solutions
   - [ ] Identify owners for each improvement
   - [ ] Set target completion dates

3. **Create High Priority Issues First**
   - [ ] Issue 1 (highest priority)
   - [ ] Issue 2
   - [ ] Issue 3
   - [ ] Link all high-priority issues to survey results document

4. **Create Medium Priority Issues**
   - [ ] Issue 4
   - [ ] Issue 5
   - [ ] Issue 6

5. **Create Low Priority Issues (Optional)**
   - [ ] Issue 7
   - [ ] Issue 8
   - [ ] These can be in backlog for later sprints

6. **Link Issues**
   - [ ] Add all issues to Epic #7 project board
   - [ ] Link issues with dependencies
   - [ ] Add to WIKI-ADOPTION-SURVEY-RESULTS.md Appendix C

7. **Communicate**
   - [ ] Announce issues created in Teams #platform-engineering
   - [ ] Share with survey participants
   - [ ] Add to next team meeting agenda

---

## Issue Creation Checklist

For each issue created:
- [ ] Title follows format: `[Wiki Improvement] [Category]: [Description]`
- [ ] Background section includes survey source and mention count
- [ ] Representative feedback quoted from survey Q7
- [ ] Proposed solution is specific and actionable
- [ ] Success criteria are measurable
- [ ] Owner assigned
- [ ] Target completion date set
- [ ] Labels applied: `wiki-improvement`, `survey-feedback`, priority, category, `epic-7`
- [ ] Issue linked to Epic #7
- [ ] Issue added to project board
- [ ] Issue referenced in WIKI-ADOPTION-SURVEY-RESULTS.md

---

**Template Version**: 1.0  
**Last Updated**: January 5, 2026  
**Template Owner**: Wiki Governance Team

---

**Related Documents**:
- [WIKI-ADOPTION-SURVEY-RESULTS.md](./WIKI-ADOPTION-SURVEY-RESULTS.md) - Survey results (source of issues)
- [WIKI-ADOPTION-SURVEY.md](./WIKI-ADOPTION-SURVEY.md) - Survey instrument and questions
- [Epic #7](https://github.com/aevenoperation/ai-control-plane-workspace/issues/7) - Parent epic for all issues
- [OWNERSHIP-MATRIX.md](./OWNERSHIP-MATRIX.md) - Section owners for assignment
