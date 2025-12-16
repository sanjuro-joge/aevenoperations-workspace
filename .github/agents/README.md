# GitHub Copilot Agent Instructions

This directory contains GitHub Copilot agent instruction files that define specialized agent behaviors for different engineering roles.

## Agent Files

| Agent | Description | Character Count |
|-------|-------------|-----------------|
| **security-engineer.md** | Security architecture, vulnerability management, compliance | 17,876 chars |
| **platform-engineer.md** | API design, SDK development, developer experience | 10,443 chars |
| **devops-engineer.md** | CI/CD automation, deployment pipelines, infrastructure | 22,668 chars |
| **sre.md** | Site reliability, monitoring, incident response | 21,681 chars |
| **senior-cloud-developer.md** | Cloud architecture, multi-cloud solutions | 18,410 chars |
| **junior-developer.md** | Development best practices, learning resources | 20,873 chars |
| **infrastructure.md** | Infrastructure as Code, Terraform, resource management | 16,871 chars |
| **release-engineering.md** | Release management, versioning, deployment strategies | 15,188 chars |
| **terraformexpert.md** | Terraform expertise, IaC patterns | 5,942 chars |

## File Size Guidelines

**Maximum file size**: 30,000 characters per agent instruction file

This limit ensures optimal performance and prevents truncation by GitHub Copilot.

## Extension Files

Large agent instruction files have been refactored into main files with extension subdirectories:

### Security Engineer Extensions

```
security-engineer/
├── zero-trust-architecture.md    # Identity-based access, network isolation (3,247 chars)
├── secrets-management.md          # Azure Key Vault, secret rotation (3,600 chars)
├── security-scanning.md           # CodeQL, Trivy, Checkov integration (3,307 chars)
├── compliance.md                  # GDPR, DORA, NIS2 compliance (6,199 chars)
└── incident-response.md           # Security incident procedures (2,812 chars)
```

### Platform Engineer Extensions

```
platform-engineer/
├── api-patterns.md                # ASP.NET Core Minimal APIs (8,682 chars)
├── sdk-development.md             # Client library design, NuGet (7,733 chars)
├── observability.md               # Application Insights, tracing (3,954 chars)
└── versioning.md                  # API versioning strategies (1,080 chars)
```

## Validation

### Manual Validation

Run the validation script to check all agent files:

```bash
.github/scripts/validate-agent-files.sh
```

### CI/CD Validation

Agent file sizes are validated in CI/CD pipelines to prevent oversized files from being merged.

## Refactoring Guidelines

When an agent file exceeds 30,000 characters:

1. **Identify large sections**: Use character counting tools to find sections > 3,000 chars
2. **Create extension directory**: `mkdir .github/agents/<agent-name>/`
3. **Extract sections**: Move detailed content to extension files
4. **Update main file**: Replace extracted sections with references
5. **Keep core content**: Maintain essential principles and quick reference in main file

### Example Refactoring

**Before** (35,000 chars):
```markdown
## Best Practices

### Zero Trust Architecture
[3,000+ chars of detailed content]

### Secrets Management
[3,500+ chars of detailed content]
```

**After** (main file, 18,000 chars):
```markdown
## Best Practices

### Reference Documentation

- **[Zero Trust Architecture](security-engineer/zero-trust-architecture.md)**: Details...
- **[Secrets Management](security-engineer/secrets-management.md)**: Details...

### Core Principles

1. **Zero Trust Architecture**
   - Brief overview
   - Key points only
```

**Extension file** (`security-engineer/zero-trust-architecture.md`):
```markdown
### Zero Trust Architecture

[Full detailed content from original file]
```

## Best Practices

1. **Keep main files focused**: Core responsibilities, key principles, quick reference
2. **Use extension files for details**: Examples, code snippets, detailed procedures
3. **Link clearly**: Provide descriptive links to extension files
4. **Maintain consistency**: Use similar structure across all agent files
5. **Validate regularly**: Run validation script before committing changes

## References

- [GitHub Copilot Agent Documentation](https://docs.github.com/en/copilot/customizing-copilot/adding-custom-instructions-for-github-copilot)
- [Contributing Guidelines](../../CONTRIBUTING.md#agent-instruction-file-guidelines)
- [Validation Script](.github/scripts/validate-agent-files.sh)

---

**Last Updated**: 2025-12-08  
**Maintained By**: Platform Engineering Team
