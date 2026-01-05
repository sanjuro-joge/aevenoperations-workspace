# Wiki Contributing Guide

> **Purpose**: Standards and guidelines for contributing to the AI Control Plane team wiki  
> **Last Updated**: 2026-01-05

Welcome! This guide explains how to create and maintain high-quality wiki content that serves our platform engineers, operators, and stakeholders.

---

## Quick Start

1. **Choose a template** from [docs/wiki-templates/](docs/wiki-templates/)
2. **Follow style guidelines** (headings, links, code blocks)
3. **Submit for review** (see [Review Process](#review-process))
4. **Get approval** from page owner

---

## How to Contribute

### 1. Editing Workflow

The wiki content is managed as part of this repository. To contribute:

```bash
# 1. Clone the repository
git clone https://github.com/aevenoperation/ai-control-plane-workspace.git
cd ai-control-plane-workspace

# 2. Create a feature branch
git checkout -b wiki/your-page-name

# 3. Make your changes in the wiki/ directory
# (or update docs/ for technical documentation)

# 4. Commit your changes
git add wiki/
git commit -m "docs: add [page name] to wiki"

# 5. Push and create a pull request
git push origin wiki/your-page-name
```

### 2. Branch and PR Flow

- **Branch naming**: `wiki/page-name` or `docs/topic`
- **PR title**: `docs: [action] [page name]`
- **PR description**: Explain what's changing and why
- **Reviewers**: Tag the page owner (see [Ownership Matrix](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Governance/Ownership-Matrix))

### 3. Review and Approval Process

1. **Self-review**: Use the [checklist](#self-review-checklist) below
2. **Template compliance**: Ensure you used the appropriate template
3. **Link validation**: Verify all links work (internal and external)
4. **Peer review**: Get 1+ team member approval
5. **Owner approval**: For owned sections, get owner sign-off

---

## Templates

Choose the right template for your content:

### 📄 Standard Page Template
**Use for**: General documentation, guides, overviews, concepts

**Template**: [docs/wiki-templates/PAGE-TEMPLATE.md](docs/wiki-templates/PAGE-TEMPLATE.md)

**When to use**:
- Explaining platform features
- Architecture overviews
- User guides
- Concept explanations

**Example**: [GETTING_STARTED.md (converted example)](docs/GETTING_STARTED.md)

### 🔧 Runbook Template
**Use for**: Operational procedures, step-by-step instructions, troubleshooting

**Template**: [docs/wiki-templates/RUNBOOK-TEMPLATE.md](docs/wiki-templates/RUNBOOK-TEMPLATE.md)

**When to use**:
- Deployment procedures
- Incident response
- Maintenance tasks
- Troubleshooting guides

**Example**: [Failure Detection Implementation (converted example)](https://github.com/aevenoperation/ai-control-plane-workspace/blob/main/.automation/docs/FAILURE_DETECTION_IMPLEMENTATION.md)

### 📋 Decision Summary Template (ADR-lite)
**Use for**: Architecture decisions, technical choices, policy decisions

**Template**: [docs/wiki-templates/DECISION-SUMMARY-TEMPLATE.md](docs/wiki-templates/DECISION-SUMMARY-TEMPLATE.md)

**When to use**:
- Recording why we chose technology X over Y
- Documenting policy changes
- Explaining architecture patterns
- Capturing design rationale

---

## Style Guide

### Heading Structure

Use a maximum of 4 heading levels:

```markdown
# Page Title (H1, only one per page)

## Major Section (H2)

### Subsection (H3)

#### Detail (H4, use sparingly)
```

**Rules**:
- Only ONE H1 per page (the page title)
- Use H2 for major sections
- Use H3 for subsections
- Use H4 sparingly for fine details
- Don't skip levels (no H1 → H3)

### Bullet Points

- Use `-` (dash) for bullet points, not `*` (asterisk)
- Use sentence case (capitalize first word only)
- Keep bullets concise (1-2 lines max)
- Use sub-bullets for related items:
  - Sub-item 1
  - Sub-item 2

### Code Blocks

**Always specify the language** for syntax highlighting:

````markdown
```bash
# Good - language specified
az group create --name rg-platform --location westeurope
```

```
# Bad - no language specified
az group create --name rg-platform --location westeurope
```
````

**Supported languages**:
- `bash` - Bash/shell commands
- `powershell` - PowerShell scripts
- `json` - JSON configuration
- `yaml` - YAML files
- `csharp` - C# code
- `typescript` - TypeScript code
- `python` - Python code
- `terraform` - Terraform/HCL
- `sql` - SQL queries
- `markdown` - Markdown examples

### Tables

Use tables for structured data. Keep them narrow for mobile viewing:

```markdown
| Column 1 | Column 2 | Column 3 |
|----------|----------|----------|
| Data 1   | Data 2   | Data 3   |
| Data 4   | Data 5   | Data 6   |
```

**Best practices**:
- Use tables for comparisons, lists with properties, reference data
- Keep to 3-4 columns maximum
- Use short column names
- Keep cell content concise

### Images

When including images:

```markdown
![Alt text description](../images/diagram.png)
```

**Guidelines**:
- Store images in `wiki/images/` directory
- Use relative paths from the markdown file
- Always provide meaningful alt text (accessibility)
- Optimize image size (< 500KB recommended)
- Use PNG for diagrams, JPEG for photos
- Name files descriptively: `architecture-overview.png` not `img1.png`

---

## Link Policy

### Internal Wiki Links

Link to other wiki pages using relative paths:

```markdown
- [Operations](Operations)
- [Runbook](Operations/Runbooks/Deploy)
- [Architecture](Architecture/System-Overview)
```

### Repository Documentation Links

Link to docs in the repository using relative paths:

```markdown
- [Configuration Guide](../../docs/config.md)
- [API Reference](../../docs/api/reference.md)
```

### External Links

Use absolute HTTPS URLs for external resources:

```markdown
- [Azure Documentation](https://docs.microsoft.com/azure)
- [Terraform Registry](https://registry.terraform.io)
```

**Security note**: Only use `https://` URLs (not `http://`)

### Anchor Links

Link to specific sections within a page:

```markdown
[Jump to Prerequisites](#prerequisites)
[See Troubleshooting](#troubleshooting)
```

**Rule**: Anchor names are lowercase with hyphens (GitHub auto-generates these)

---

## Metadata Requirements

Every page must include metadata at the top:

```markdown
> **Last Reviewed**: 2026-01-05 | **Owner**: @platform-team

## Purpose
[One sentence describing what this page covers]

## Audience
[Who should read this: platform engineers, operators, executives]
```

**Fields**:
- **Last Reviewed**: Date in YYYY-MM-DD format (update every 6 months)
- **Owner**: GitHub team or user handle (e.g., @platform-team, @username)
- **Purpose**: One-sentence summary
- **Audience**: Who this content is for

---

## Review Process

### Self-Review Checklist

Before submitting your PR, verify:

- [ ] Used appropriate template
- [ ] Metadata complete (Last Reviewed, Owner)
- [ ] Purpose and Audience stated
- [ ] Heading structure correct (H1 → H2 → H3 → H4)
- [ ] Code blocks have language specified
- [ ] All links work (tested manually)
- [ ] Images have alt text
- [ ] No spelling/grammar errors
- [ ] Examples are practical and tested
- [ ] No hardcoded secrets or credentials

### Template Compliance Check

Verify your page follows the template structure:

**Standard Page**:
- [ ] Title (H1)
- [ ] Metadata (Last Reviewed, Owner)
- [ ] Purpose
- [ ] Audience
- [ ] Prerequisites (if applicable)
- [ ] Overview
- [ ] Content sections
- [ ] Examples (if applicable)
- [ ] See Also / References

**Runbook**:
- [ ] Title with "Runbook:" prefix
- [ ] Metadata
- [ ] Overview (Purpose, When to use, Time required)
- [ ] Prerequisites checklist
- [ ] Step-by-step procedure
- [ ] Validation checklist
- [ ] Rollback procedure
- [ ] Common Issues table

**Decision Summary**:
- [ ] Title with "Decision:" prefix
- [ ] Metadata with Status
- [ ] Context
- [ ] Decision
- [ ] Rationale (Pros/Cons/Alternatives)
- [ ] Consequences
- [ ] Implementation links

### Link Validation

Test all links before submitting:

```bash
# Test internal links exist
find wiki/ -name "your-linked-file.md"

# Test external links (manual check)
curl -I https://example.com
```

### Peer Review

After self-review, request review from:

1. **Any team member** (for general review)
2. **Page owner** (for owned sections)
3. **Subject matter expert** (for technical accuracy)

Reviewers should check:
- Content accuracy
- Clarity and readability
- Template compliance
- Link validity
- Style guide adherence

### Owner Approval

For pages with a designated owner, get their approval before merging. See the [Ownership Matrix](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Governance/Ownership-Matrix) to find owners.

---

## Writing Best Practices

### Be Scannable

Readers scan pages, they don't read every word. Help them:

- Use **headings** to break content into sections
- Use **bullet points** for lists
- Use **bold** for key terms (sparingly)
- Keep paragraphs short (3-4 sentences max)
- Use **tables** for comparisons

### Be Practical

- Provide **working examples** with real commands
- Include **expected output** for commands
- Show **troubleshooting** for common errors
- Link to **related pages** for context

### Be Current

- Update **Last Reviewed** date every 6 months
- Remove **outdated content** promptly
- Update **links** when pages move
- Archive **deprecated** pages with notices

### Be Accessible

- Use **alt text** for images
- Avoid **color-only** indicators (use icons too)
- Use **semantic HTML** in tables
- Keep **line length** reasonable (< 100 chars when possible)

---

## Common Patterns

### Command Examples

Show commands with comments and expected output:

```bash
# Create resource group
az group create \
  --name rg-platform-prod-001 \
  --location westeurope

# Expected output:
# {
#   "id": "/subscriptions/.../resourceGroups/rg-platform-prod-001",
#   "location": "westeurope",
#   "name": "rg-platform-prod-001"
# }
```

### Configuration Examples

Show before/after for configuration changes:

```json
// Before (incorrect)
{
  "timeout": 30
}

// After (correct)
{
  "timeout": 300,
  "retries": 3
}
```

### Troubleshooting Tables

Use tables for troubleshooting guides:

| Error | Cause | Solution |
|-------|-------|----------|
| `ResourceNotFound` | Resource doesn't exist | Verify resource name and subscription |
| `Unauthorized` | Insufficient permissions | Check RBAC role assignments |

---

## Page Maintenance

### Regular Updates

- **Quarterly**: Review high-traffic pages
- **Semi-annually**: Review all pages (update Last Reviewed date)
- **Annually**: Archive outdated content

### When to Update

Update pages when:
- Platform changes affect the content
- Links break or pages move
- Users report confusion or errors
- New features are added
- Procedures change

### When to Archive

Archive pages when:
- Feature is deprecated
- Procedure is obsolete
- Content is replaced by newer page

**How to archive**:
1. Add notice at top: `> **Archived**: YYYY-MM-DD | See [New Page](link)`
2. Update links pointing to this page
3. Move to `wiki/archived/` directory

---

## Examples

### Example 1: Standard Page

See [docs/GETTING_STARTED.md](docs/GETTING_STARTED.md) for a converted example of a standard page following the template.

### Example 2: Runbook

See [.automation/docs/FAILURE_DETECTION_IMPLEMENTATION.md](https://github.com/aevenoperation/ai-control-plane-workspace/blob/main/.automation/docs/FAILURE_DETECTION_IMPLEMENTATION.md) for a converted example of an operational implementation guide.

---

## Getting Help

### Questions?

- 💬 Ask in [GitHub Discussions](https://github.com/aevenoperation/ai-control-plane-workspace/discussions)
- 📖 Check [CONTRIBUTING.md](CONTRIBUTING.md) for general contribution guidelines
- 📧 Contact the Platform Team

### Feedback on This Guide

Found an issue or have a suggestion? [Open an issue](https://github.com/aevenoperation/ai-control-plane-workspace/issues/new) with label `documentation`.

---

## Related Resources

### Templates
- [PAGE-TEMPLATE.md](docs/wiki-templates/PAGE-TEMPLATE.md) - Standard page template
- [RUNBOOK-TEMPLATE.md](docs/wiki-templates/RUNBOOK-TEMPLATE.md) - Operational procedure template
- [DECISION-SUMMARY-TEMPLATE.md](docs/wiki-templates/DECISION-SUMMARY-TEMPLATE.md) - Decision record template

### Documentation
- [CONTRIBUTING.md](CONTRIBUTING.md) - General contribution guidelines
- [Documentation Index](DOCUMENTATION_INDEX.md) - Complete documentation map
- [Repository Guidelines](docs/REPOSITORY_GUIDELINES.md) - Repository coordination

### Wiki Pages
- [Platform Vision](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Overview/Platform-Vision)
- [Ownership Matrix](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Governance/Ownership-Matrix)
- [Quick Start Guide](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Getting-Started/Quick-Start-Guide)

---

**Maintained by**: Platform Team  
**Last Updated**: 2026-01-05  
**Version**: 1.0

> 💡 **Tip**: Bookmark this guide and refer to it when creating wiki content. Questions? Ask the Platform Team!
