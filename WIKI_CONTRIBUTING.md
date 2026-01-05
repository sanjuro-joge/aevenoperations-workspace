# Wiki Contributing Guide

**Version**: 1.0  
**Last Updated**: 2026-01-05  
**Purpose**: Comprehensive guide for contributing to the AI Control Plane Wiki

---

## Quick Links

- 📋 [Ownership Matrix](wiki/Governance/Ownership-Matrix.md) - Who owns what
- 🏗️ [IA Map](docs/wiki-planning/IA-MAP.md) - Wiki structure
- 📖 [Contribution Guide](wiki/Governance/Contribution-Guide.md) - General contribution process
- 🔒 [Security Policy](SECURITY.md) - Security guidelines

---

## Overview

This guide explains how to contribute to the AI Control Plane Wiki, including ownership responsibilities, review processes, quality standards, and emergency procedures.

**Who should read this:**
- Wiki content contributors
- Section owners and reviewers
- Documentation maintainers
- Anyone updating wiki content

---

## Before You Start

### 1. Understand Wiki Ownership

Review the [Ownership Matrix](docs/wiki-planning/OWNERSHIP-MATRIX.md) to:
- Identify the owner of the section you want to update
- Understand review SLAs for that section
- Know who to contact for questions

### 2. Check Wiki Structure

Consult the [IA Map](docs/wiki-planning/IA-MAP.md) to:
- Understand overall wiki organization
- Find where your content belongs
- Follow naming conventions
- Maintain consistent structure

### 3. Review Quality Standards

Ensure your contribution meets:
- Technical accuracy requirements
- Writing style guidelines
- Template compliance
- Security standards

---

## Contributing to Wiki Content

### Standard Contribution Process

Follow this process for all non-emergency wiki updates:

#### Step 1: Create an Issue (Optional but Recommended)

For significant changes, create an issue first:

```markdown
Title: [WIKI] Update deployment runbook for Kubernetes 1.28

**Section**: Operations/Runbooks/Deployment-Orchestration  
**Type**: Update  
**Owner**: @operations-team

**Description**:
Update deployment runbook to reflect Kubernetes 1.28 changes:
- New kubectl syntax for rollout commands
- Updated health check procedures
- New troubleshooting section for 1.28-specific issues

**Impact**: 
- Affects all users deploying to Kubernetes clusters
- Prevents confusion from deprecated commands
```

#### Step 2: Navigate to Wiki Section

GitHub wikis are Git repositories:

```bash
# Clone the wiki repository
git clone https://github.com/aevenoperation/ai-control-plane-workspace.wiki.git

# Or if already cloned
cd ai-control-plane-workspace.wiki
git pull origin main
```

#### Step 3: Create a Branch

```bash
# Create feature branch
git checkout -b update/deployment-runbook-k8s-1.28

# Or for new pages
git checkout -b new/security-incident-runbook
```

#### Step 4: Make Changes

Edit wiki pages following these guidelines:

**Required Metadata** (top of page):
```markdown
# Page Title

> **Last Reviewed**: 2026-01-05 | **Owner**: @team-name

Brief description of the page...
```

**Standard Page Structure**:
```markdown
# Page Title

> **Last Reviewed**: YYYY-MM-DD | **Owner**: @team-name

Brief description (1-2 sentences)

## Quick Links (optional)
- [Related Page 1](../Section/Page1)
- [Related Page 2](./Page2)

## Main Content

### Section 1
Content...

### Section 2
Content...

## Examples (if applicable)
Practical examples...

## Troubleshooting (if applicable)
Common issues and solutions...

## See Also
- [Related Topic](../Section/Page)
- [External Resource](https://example.com)

---

**Last Updated**: YYYY-MM-DD  
**Owner**: @team-name
```

#### Step 5: Self-Review

Complete this checklist before submitting:

**Self-Review Checklist**:
- [ ] **Metadata**: Last Reviewed date and Owner present
- [ ] **Template**: Follows standard page structure
- [ ] **Links**: All internal links work (test each one)
- [ ] **External Links**: External links valid and accessible
- [ ] **Code Samples**: All code tested and working
- [ ] **Commands**: All commands verified in appropriate environment
- [ ] **Screenshots**: Current and accurate (if applicable)
- [ ] **Spelling**: No spelling errors (use spell checker)
- [ ] **Grammar**: Clear and grammatically correct
- [ ] **Security**: No secrets, credentials, or sensitive data
- [ ] **Accuracy**: Technical content verified
- [ ] **Completeness**: All sections complete, no TODOs

#### Step 6: Commit Changes

```bash
# Stage changes
git add .

# Commit with clear message
git commit -m "docs: update deployment runbook for Kubernetes 1.28

- Updated kubectl commands for 1.28 syntax
- Added new health check procedures
- Added 1.28-specific troubleshooting section

Refs: #123"

# Push to remote
git push origin update/deployment-runbook-k8s-1.28
```

**Commit Message Format**:
```
type: brief description

Detailed explanation (optional)

Refs: #issue-number
```

**Types**: `docs`, `fix`, `update`, `new`, `archive`

#### Step 7: Create Pull Request

Create PR in wiki repository:

**PR Title Format**:
```
[WIKI] Update deployment runbook for Kubernetes 1.28
```

**PR Description Template**:
```markdown
## Description
Clear description of what changed and why

## Section
Operations/Runbooks/Deployment-Orchestration

## Owner
@operations-team

## Type of Change
- [ ] New page
- [x] Update existing page
- [ ] Archive page
- [ ] Fix links/formatting

## Self-Review Checklist
- [x] Metadata updated (Last Reviewed, Owner)
- [x] Links validated
- [x] Code samples tested
- [x] Spelling and grammar checked
- [x] No sensitive information

## Testing
- Tested kubectl commands in dev cluster
- Verified health check procedure
- Validated troubleshooting steps

## Related Issue
Refs: #123
```

#### Step 8: Request Review

**Peer Review** (from same team):
- Tag a team member: `@teammate please review`
- Address feedback promptly
- Make requested changes
- Re-request review after changes

**Owner Approval** (from section owner):
- Tag owner team: `@operations-team ready for owner review`
- Owner verifies alignment with standards
- Owner checks for policy conflicts
- Owner approves merge

#### Step 9: Merge and Verify

After all approvals:
1. Merge pull request
2. Verify wiki page updated correctly
3. Check formatting rendered properly
4. Test links from published wiki
5. Announce in relevant channels if significant

---

## Review and Approval

### Owner Responsibilities

Section owners (from [Ownership Matrix](docs/wiki-planning/OWNERSHIP-MATRIX.md)) have these responsibilities:

#### Review Changes
- Review all changes to owned sections within SLA
- Verify technical accuracy
- Check alignment with section goals
- Ensure consistency with existing content

#### Approve or Request Changes
- Approve high-quality contributions
- Request changes for issues
- Provide constructive feedback
- Guide contributors to success

#### Conduct Quarterly Audits
- Complete quarterly reviews on schedule
- Audit all pages in owned sections
- Fix broken links and outdated content
- Update metadata after review

#### Maintain Quality
- Ensure section meets quality standards
- Address gaps in documentation
- Coordinate with other section owners
- Escalate issues when needed

### Review SLAs by Section

| Section | Owner | Review SLA |
|---------|-------|------------|
| Overview | @platform-team | 2 weeks |
| Getting Started | @platform-team | 1 week |
| Architecture | @platform-team | 2 weeks |
| Operations | @operations-team | 1 week |
| Operations/Runbooks | @operations-team | 3 days |
| Governance | @security-team | 1 week |
| Reference | @platform-team | 2 weeks |
| Roadmap | @platform-lead | 1 week |

### Review Checklist

Use this checklist when reviewing wiki contributions:

**Content Quality**:
- [ ] Technical accuracy verified
- [ ] Appropriate level of detail
- [ ] Clear and understandable
- [ ] No jargon without explanation
- [ ] Examples included where helpful

**Structure and Format**:
- [ ] Follows template structure
- [ ] Proper heading hierarchy (H1 → H2 → H3)
- [ ] Consistent formatting
- [ ] Code blocks have language specified
- [ ] Tables formatted properly

**Links and References**:
- [ ] All internal links work
- [ ] External links valid
- [ ] Cross-references appropriate
- [ ] "See Also" section included

**Metadata and Standards**:
- [ ] Last Reviewed date current
- [ ] Owner correctly identified
- [ ] Navigation breadcrumb present
- [ ] Page name follows conventions

**Security**:
- [ ] No secrets or credentials
- [ ] No sensitive internal information
- [ ] No personal data (GDPR compliance)
- [ ] Security best practices followed

---

## Fast-Track Exception Process

### When to Use Fast-Track

Use fast-track **only** for operational emergencies:

**Eligible Scenarios**:
- ✅ Active production incident requiring new procedures
- ✅ Critical security vulnerability needing immediate documentation
- ✅ System failure with newly discovered recovery steps
- ✅ Critical alert requiring response documentation

**Ineligible Scenarios**:
- ❌ Routine runbook improvements
- ❌ Post-incident documentation (use standard 3-day SLA)
- ❌ Clarification or formatting changes
- ❌ New features or non-urgent updates

### Fast-Track Process

#### 1. Create Urgent PR

```markdown
Title: [URGENT] Add Redis failover runbook for new cluster topology

Labels: urgent, runbook, operations, incident-12345

**Reason**: Active P1 incident - Redis cluster failover procedure needs 
immediate documentation for on-call team.

**Incident**: https://incident-tracker.company.com/12345

**Impact**: Without this runbook, recovery time increases by 30+ minutes
```

#### 2. Notify Owner Immediately

**Slack Notification**:
```
@operations-team URGENT PR needs review: [PR link]

Active P1 incident - need immediate approval for Redis failover runbook.
Incident: INC-12345
Impact: On-call team needs this NOW for recovery.
```

**Email Notification** (if no Slack response in 15 min):
```
To: operations-team@company.com
Subject: [URGENT] Wiki PR needs immediate review - P1 incident
Priority: HIGH

PR: [link]
Incident: INC-12345
Reason: Active P1 incident requiring new runbook
```

#### 3. Complete Self-Review Only

- ✅ Complete self-review checklist
- ✅ Ensure automated checks pass
- ✅ Verify no security issues
- ❌ Peer review **NOT** required initially

#### 4. Owner Approval Within 4 Hours

Owner reviews for:
- Critical accuracy (commands work)
- Operational correctness
- Security concerns
- **NOT** nitpicking formatting or style

Owner either:
- **Approves** → Merge immediately
- **Requests critical changes** → Author fixes, resubmit
- **Minor issues** → Note in comment, merge anyway, fix post-merge

#### 5. Post-Merge Peer Review

Within 24 hours after merge:
- Peer reviews for quality
- Identifies improvements
- Creates follow-up PR if needed
- Documents in incident post-mortem

### Fast-Track Decision Matrix

| Situation | Process | Timeline | Approvals |
|-----------|---------|----------|-----------|
| Active P1 incident | Fast-Track | 4 hours | Self + Owner |
| Critical security CVE | Fast-Track | 4 hours | Self + Owner |
| System down, new procedure | Fast-Track | 4 hours | Self + Owner |
| Post-incident update | Standard | 3 days | Self + Peer + Owner |
| Runbook clarification | Standard | 3 days | Self + Peer + Owner |

---

## Quality Standards

### Writing Style Guidelines

**Voice and Tone**:
- ✅ Use active voice: "Run the command" not "The command should be run"
- ✅ Use present tense: "The system validates" not "The system will validate"
- ✅ Be direct: Get to the point quickly
- ✅ Be concise: Remove unnecessary words

**Structure**:
- ✅ Use headings for scannability
- ✅ Use bullet lists for steps or items
- ✅ Use numbered lists for sequences
- ✅ Use tables for comparisons
- ✅ Use code blocks for commands/code

**Examples and Clarity**:
- ✅ Show examples, don't just describe
- ✅ Include expected output
- ✅ Explain error conditions
- ✅ Define acronyms on first use
- ✅ Link to related content

### Code Samples

Always specify language for syntax highlighting:

````markdown
```bash
# Bash example
kubectl get pods -n production
```

```powershell
# PowerShell example
Get-Service -Name "AzureMonitor*"
```

```yaml
# YAML configuration
apiVersion: v1
kind: Service
metadata:
  name: my-service
```

```csharp
// C# example
public class ExampleService
{
    public async Task<Result> ProcessAsync()
    {
        // Implementation
    }
}
```
````

### Link Formatting

**Internal Wiki Links** (relative):
```markdown
[Getting Started](../Getting-Started/Quick-Start-Guide)
[Runbooks](Runbooks/Failure-Detection)
```

**Repository Docs** (relative from wiki):
```markdown
[Architecture Guide](../docs/ARCHITECTURE.md)
[IA Map](../docs/wiki-planning/IA-MAP.md)
```

**External Links** (absolute):
```markdown
[Kubernetes Documentation](https://kubernetes.io/docs/)
[Azure Portal](https://portal.azure.com)
```

### Screenshot Guidelines

**When to include screenshots**:
- UI workflows requiring multiple steps
- Configuration screens with many options
- Dashboard views
- Error messages

**Screenshot requirements**:
- Current UI (no outdated screenshots)
- Sensitive data removed/blurred
- Annotations if needed (arrows, highlights)
- Alt text for accessibility
- Reasonable file size (<500KB)

**Format**:
```markdown
![Dashboard Overview](../assets/dashboard-overview.png)
*Figure 1: Platform health dashboard showing system metrics*
```

---

## Common Contribution Scenarios

### Scenario 1: Update Existing Runbook

**Context**: Procedure changed, runbook needs update

**Process**:
1. Clone wiki repository
2. Create branch: `update/runbook-name`
3. Edit runbook with changes
4. Update "Last Reviewed" date
5. Test all commands/procedures
6. Commit: `docs: update [runbook] for [change]`
7. Create PR, request reviews
8. Merge after approvals

**Review SLA**: 3 days (Operations/Runbooks)

### Scenario 2: Create New Wiki Page

**Context**: Need new documentation page

**Process**:
1. Check IA Map for proper location
2. Create branch: `new/section/page-name`
3. Create page from template
4. Add to section index if needed
5. Link from related pages
6. Complete self-review checklist
7. Request peer + owner review
8. Merge after approvals

**Review SLA**: Depends on section (1-2 weeks typically)

### Scenario 3: Fix Broken Links

**Context**: Found broken links in wiki

**Process**:
1. Create branch: `fix/broken-links-section`
2. Fix all broken links in section
3. Verify all links work
4. Commit: `fix: repair broken links in [section]`
5. Create PR (may not need full review for simple fixes)
6. Owner approves
7. Merge

**Review SLA**: Fast (not emergency, but simple)

### Scenario 4: Quarterly Section Review

**Context**: Quarterly review due for your section

**Process**:
1. Schedule review session with team
2. Review all pages in section systematically
3. Create branch: `review/q1-2026-section-name`
4. Fix issues found (links, outdated info, etc.)
5. Update all "Last Reviewed" dates
6. Create comprehensive PR with summary
7. Owner approves
8. Submit review report to platform-lead
9. Merge

**Timeline**: Complete within quarter deadline

### Scenario 5: Emergency Runbook Update

**Context**: Active incident, need runbook NOW

**Process**:
1. Create branch: `urgent/incident-12345-runbook`
2. Add/update runbook with critical info
3. Complete self-review only
4. Create PR with `[URGENT]` prefix
5. Notify owner team in Slack immediately
6. Owner reviews and approves within 4 hours
7. Merge immediately
8. Peer review post-merge (24 hours)

**Timeline**: 4 hours maximum

---

## Quarterly Review Guidelines

Section owners must conduct quarterly reviews on schedule. See [Ownership Matrix](docs/wiki-planning/OWNERSHIP-MATRIX.md#quarterly-review-schedule) for your section's quarter.

### Review Process Summary

**Week 1-2**: Audit all pages
- Read through every page
- Test all code/commands
- Check all links
- Validate screenshots

**Week 2-3**: Update metadata
- Set "Last Reviewed" to current date
- Note changes made
- Flag future improvements

**Week 3**: Fix issues
- Repair broken links
- Update outdated info
- Refresh screenshots
- Clarify confusing sections

**Week 3-4**: Archive obsolete content
- Add deprecation notices
- Create redirects
- Move to archive

**Week 4**: Report results
- Submit summary to platform-lead
- Document changes made
- Note outstanding items

### Quarterly Review Report Template

```markdown
## Q1 2026 Review: [Section Name]

**Reviewer**: @username  
**Team**: @team-name  
**Review Dates**: January 15-28, 2026  
**Status**: ✅ Complete

### Summary
- **Pages Reviewed**: 6
- **Pages Updated**: 4
- **Pages Archived**: 0
- **Links Fixed**: 3
- **Screenshots Updated**: 2

### Pages Reviewed
- [x] Page 1 - Updated, links verified
- [x] Page 2 - Current, no changes
- [x] Page 3 - Updated commands
- [x] Page 4 - Refreshed screenshots
- [x] Page 5 - Current, no changes
- [x] Page 6 - Fixed broken links

### Issues Found and Fixed
1. Broken link to external docs - Updated
2. Outdated kubectl commands - Updated for v1.28
3. Screenshot of old UI - Refreshed

### Outstanding Items
- Page 3 needs deeper documentation (tracked in #234)
- Consider video tutorial for Page 1

### Recommendations
- Add more examples to Page 2
- Create troubleshooting section for Page 4
```

---

## Getting Help

### Questions About Process

**General wiki questions**:
- Check this guide first
- Review [Ownership Matrix](docs/wiki-planning/OWNERSHIP-MATRIX.md)
- Ask in #documentation Slack channel

**Section-specific questions**:
- Contact section owner team
- Check [Contact Information](docs/wiki-planning/OWNERSHIP-MATRIX.md#contact-information)

**Technical questions**:
- Ask in relevant technical Slack channel
- Contact subject matter experts
- Review existing documentation

### Stuck on Review

**If review is taking too long**:
- Ping reviewers after 2 business days (polite reminder)
- Check reviewer availability (vacation, other priorities)
- Contact team lead if approaching SLA deadline
- Escalate to owner team lead if SLA exceeded

**If reviewer requests unclear changes**:
- Ask for clarification in PR comments
- Request specific examples
- Schedule sync discussion if needed
- Involve team lead if disagreement

### Ownership Questions

**If unsure who owns section**:
- Check [Ownership Matrix](docs/wiki-planning/OWNERSHIP-MATRIX.md#wiki-section-ownership)
- Contact @governance-team
- Ask in #governance Slack channel

**If ownership should change**:
- Review [Ownership Change Process](docs/wiki-planning/OWNERSHIP-MATRIX.md#ownership-change-process)
- Create ownership change request issue
- Follow escalation process

---

## Tools and Automation

### Wiki Repository

GitHub wiki is a Git repository:

```bash
# Clone wiki
git clone https://github.com/aevenoperation/ai-control-plane-workspace.wiki.git

# Or add as remote to main repo
git remote add wiki https://github.com/aevenoperation/ai-control-plane-workspace.wiki.git
```

### Link Checking

Validate links before submitting:

```bash
# Install markdown-link-check
npm install -g markdown-link-check

# Check a file
markdown-link-check wiki/Operations/Runbooks/Deployment.md

# Check all files in section
find wiki/Operations -name "*.md" -exec markdown-link-check {} \;
```

### Spell Checking

Use spell checker before committing:

```bash
# Install aspell
apt-get install aspell # Ubuntu/Debian
brew install aspell    # macOS

# Check spelling
aspell check wiki/Operations/Runbooks/Deployment.md
```

### Preview Changes Locally

Preview markdown rendering:

```bash
# Install grip (GitHub-flavored markdown viewer)
pip install grip

# Preview file
grip wiki/Operations/Runbooks/Deployment.md
# Opens in browser at http://localhost:6419
```

---

## Best Practices

### Do's ✅

- **Do** read the ownership matrix before contributing
- **Do** create issues for significant changes
- **Do** test all code samples and commands
- **Do** update "Last Reviewed" metadata
- **Do** include examples in documentation
- **Do** link to related content
- **Do** ask questions if unsure
- **Do** respond to review feedback promptly
- **Do** use fast-track process appropriately
- **Do** conduct quarterly reviews on time

### Don'ts ❌

- **Don't** commit secrets or credentials
- **Don't** skip self-review checklist
- **Don't** use fast-track for non-emergencies
- **Don't** leave broken links
- **Don't** include outdated screenshots
- **Don't** forget to update metadata
- **Don't** ignore review feedback
- **Don't** merge without required approvals
- **Don't** create pages outside IA structure
- **Don't** duplicate existing content

---

## Related Documentation

### Wiki Documentation
- [Ownership Matrix (Published)](wiki/Governance/Ownership-Matrix.md) - Published wiki page
- [Ownership Matrix (Planning)](docs/wiki-planning/OWNERSHIP-MATRIX.md) - Detailed planning doc
- [IA Map](docs/wiki-planning/IA-MAP.md) - Information architecture
- [Migration Plan](docs/wiki-planning/MIGRATION-PLAN.md) - Content migration strategy

### Repository Documentation
- [CONTRIBUTING.md](CONTRIBUTING.md) - General contribution guide
- [Code of Conduct](CODE_OF_CONDUCT.md) - Community guidelines (if exists)
- [Security Policy](SECURITY.md) - Security guidelines

### Platform Documentation
- [Documentation Index](DOCUMENTATION_INDEX.md) - Complete documentation map
- [Repository Guidelines](docs/REPOSITORY_GUIDELINES.md) - Multi-repo coordination

---

## Feedback and Improvements

### Improve This Guide

This guide is a living document. To suggest improvements:

1. Create issue: `[WIKI] Suggestion for WIKI_CONTRIBUTING.md`
2. Describe improvement and rationale
3. Tag @governance-team
4. Follow standard contribution process

### Improve Wiki Process

To suggest process improvements:

1. Create issue: `[PROCESS] Wiki process improvement`
2. Describe current pain point
3. Propose solution
4. Tag @governance-team and @platform-lead
5. Discussion in governance meeting

---

**Document Owner**: @governance-team  
**Review Cycle**: Quarterly (Q2 - April)  
**Next Review**: 2026-04-30  
**Version**: 1.0
