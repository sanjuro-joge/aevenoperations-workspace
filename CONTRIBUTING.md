# Contributing to AI Control Plane

> **Also available**: [Wiki Contribution Guide](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Governance/Contribution-Guide) (may be more current for operational guidelines)

Thank you for your interest in contributing to the AI Control Plane platform! This guide will help you get started with contributing code, documentation, and improvements.

---

## Quick Start

1. 🔍 **Read**: [Contribution Guide (Wiki)](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Governance/Contribution-Guide) - Complete contribution process
2. 👥 **Check**: [Ownership Matrix](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Governance/Ownership-Matrix) - Find the right team
3. 🚀 **Get Started**: [Quick Start Guide](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Getting-Started/Quick-Start-Guide) - Set up your environment

---

## Before You Contribute

### 1. Search for Existing Work
- Check [GitHub issues](https://github.com/aevenoperation/ai-control-plane-workspace/issues) for duplicates
- Search [pull requests](https://github.com/aevenoperation/ai-control-plane-workspace/pulls) for similar changes
- Review [roadmap](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Roadmap) for planned work

### 2. Understand the Platform
- Read [Platform Vision](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Overview/Platform-Vision)
- Review [System Architecture](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Architecture/System-Overview)
- Check [Repository Guidelines](docs/REPOSITORY_GUIDELINES.md)

### 3. Set Up Your Environment
- Follow [Prerequisites](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Getting-Started/Prerequisites)
- Clone the repository
- Install required tools

---

## Contribution Process

### Step 1: Create an Issue

Before starting work, create an issue describing your contribution:

```markdown
**Title**: Clear, descriptive title

**Type**: Bug fix / Feature / Documentation

**Description**: 
- What problem does this solve?
- Proposed solution
- Impact and scope
```

### Step 2: Fork and Branch

```bash
# Fork the repository via GitHub UI (external contributors)
# Or clone directly (team members)
git clone https://github.com/aevenoperation/ai-control-plane-workspace.git
cd ai-control-plane-workspace

# Create feature branch
git checkout -b feature/your-feature-name
```

### Step 3: Make Changes

- Follow [coding standards](#code-style-guidelines)
- Write/update tests
- Update documentation
- Keep commits focused and atomic

### Step 4: Test Your Changes

```powershell
# Run validation
.\.automation\scripts\validate-repos.ps1 -all

# Run tests (if applicable)
dotnet test

# Run linting
dotnet format --verify-no-changes
```

### Step 5: Commit and Push

```bash
# Stage changes
git add .

# Commit with clear message
git commit -m "feat: add your feature description"

# Push to your branch
git push origin feature/your-feature-name
```

**Commit Message Format**:
```
type: brief description

Detailed explanation (optional)

Fixes #123
```

**Types**: `feat`, `fix`, `docs`, `style`, `refactor`, `test`, `chore`

### Step 6: Create Pull Request

1. Go to the repository on GitHub
2. Click "New Pull Request"
3. Select your branch
4. Fill in the PR template
5. Submit for review

**PR Checklist**:
- [ ] Code follows style guidelines
- [ ] Tests pass
- [ ] Documentation updated
- [ ] No breaking changes (or documented)
- [ ] Security scan passing
- [ ] Linked to relevant issue(s)

### Step 7: Code Review

- Address reviewer feedback promptly
- Keep discussions focused and professional
- Make requested changes
- Re-request review after updates

---

## Quality Standards

### Code Quality
- ✅ Follows style guidelines (enforced by linters)
- ✅ Well-structured and readable
- ✅ Properly commented (complex logic only)
- ✅ Error handling implemented
- ✅ No hardcoded secrets or credentials

### Testing
- ✅ Unit tests for new functions
- ✅ Integration tests for workflows
- ✅ Minimum 80% code coverage
- ✅ All tests passing
- ✅ Manual testing performed

### Documentation
- ✅ Code documented (XML comments for public APIs)
- ✅ README updated if needed
- ✅ Wiki pages updated
- ✅ Examples provided
- ✅ Breaking changes documented

### Security
- ✅ Security scan passing
- ✅ No hardcoded secrets
- ✅ Dependencies up to date
- ✅ Secure coding practices followed

---

## Code Style Guidelines

### C# / .NET

```csharp
// Follow standard .NET conventions
public class ExampleService : IExampleService
{
    private readonly ILogger<ExampleService> _logger;
    
    public ExampleService(ILogger<ExampleService> logger)
    {
        _logger = logger;
    }
    
    public async Task<Result> ProcessAsync(Request request)
    {
        // Implementation
    }
}
```

### PowerShell

```powershell
# Use approved verbs and PascalCase for functions
function Get-PlatformHealth {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$ResourceGroup
    )
    
    # Implementation
}
```

### TypeScript / React

```typescript
// Use functional components and hooks
export const Dashboard: React.FC<DashboardProps> = ({ data }) => {
  const [loading, setLoading] = useState(false);
  
  return (
    <div className="dashboard">
      {/* Implementation */}
    </div>
  );
};
```

---

## Common Contribution Types

### 🐛 Bug Fixes
1. Create issue describing bug
2. Include reproduction steps
3. Fix and add regression test
4. Verify fix works

### ✨ New Features
1. Discuss in issue first
2. Get design approval
3. Implement with tests
4. Update documentation

### 📖 Documentation
1. Identify outdated/missing docs
2. Update content
3. Verify links work
4. Request review

### ⚡ Performance Improvements
1. Document baseline performance
2. Implement optimization
3. Measure improvement
4. Add performance tests

---

## Documentation Guidelines

### Where to Update Documentation

#### Team Wiki (Operational, Cross-Repo)
Update the [Team Wiki](https://github.com/aevenoperation/ai-control-plane-workspace/wiki) for:
- Runbooks and procedures
- Getting started guides
- Governance policies
- Troubleshooting guides

**See**: [WIKI_CONTRIBUTING.md](WIKI_CONTRIBUTING.md) for detailed wiki contribution guidelines, including:
- Review and approval workflows
- Owner responsibilities
- Fast-track exception process
- Quarterly review requirements
- Quality standards

#### docs/ Directory (Technical, Versioned)
Update `docs/` for:
- Technical architecture
- Implementation details
- API specifications
- Build/deployment configs

See [Documentation Index](DOCUMENTATION_INDEX.md) for complete structure.

---

## Getting Help

### Questions?
- 💬 Ask in GitHub [Discussions](https://github.com/aevenoperation/ai-control-plane-workspace/discussions)
- 📖 Check [Common Issues](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Operations/Troubleshooting/Common-Issues)
- 📧 Contact repository owner team

### Stuck on Review?
- Ping reviewers after 2 business days
- Ask in team chat channels
- Contact team lead if urgent

---

## Recognition

Contributors are recognized in:
- PR merge acknowledgments
- Release notes
- Quarterly contribution highlights
- Annual contributor awards

---

## Additional Resources

### Platform Documentation
- [Team Wiki Home](https://github.com/aevenoperation/ai-control-plane-workspace/wiki) - Knowledge base
- [Documentation Index](DOCUMENTATION_INDEX.md) - Complete documentation map
- [Repository Guidelines](docs/REPOSITORY_GUIDELINES.md) - Repository coordination

### Wiki Contributions
- [WIKI_CONTRIBUTING.md](WIKI_CONTRIBUTING.md) - Comprehensive wiki contribution guide
- [Ownership Matrix](wiki/Governance/Ownership-Matrix.md) - Wiki ownership and SLAs
- [Wiki Contribution Guide](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Governance/Contribution-Guide) - Published wiki guide

### Getting Started
- [Quick Start Guide](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Getting-Started/Quick-Start-Guide) - 5-minute setup
- [Prerequisites](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Getting-Started/Prerequisites) - Required tools
- [Workspace Guide](CENTRAL_WORKSPACE_GUIDE.md) - Workspace structure

### Governance
- [Ownership Matrix](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Governance/Ownership-Matrix) - Team responsibilities
- [Platform Vision](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Overview/Platform-Vision) - Strategic objectives

---

**Last Updated**: 2026-01-05  
**Maintained By**: Platform Team & Governance Team  
**Version**: 1.1

> **Note**: For the most current operational guidelines, always refer to the [Wiki Contribution Guide](https://github.com/aevenoperation/ai-control-plane-workspace/wiki/Governance/Contribution-Guide) and [WIKI_CONTRIBUTING.md](WIKI_CONTRIBUTING.md) for wiki-specific workflows.
