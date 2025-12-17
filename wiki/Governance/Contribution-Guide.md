# Contribution Guide

**Navigation**: [Home](../Home) > [Governance](../Governance) > Contribution Guide

## Overview

This guide explains how to contribute code, documentation, and improvements to the AI Control Plane platform. All contributions are welcome!

## Before You Start

### 1. Check Ownership
Review [Ownership Matrix](Ownership-Matrix) to identify the right team for your contribution.

### 2. Search for Existing Work
- Check GitHub issues for duplicates
- Search pull requests for similar changes
- Review roadmap for planned work

### 3. Understand Standards
- Code style guidelines
- Testing requirements
- Documentation standards

## Contribution Process

### Step 1: Create an Issue
```markdown
**Title**: Clear, descriptive title
**Type**: Bug fix / Feature / Documentation
**Description**: 
- What problem does this solve?
- Proposed solution
- Impact and scope
```

### Step 2: Fork Repository (External Contributors)
```bash
# Fork via GitHub UI, then clone your fork
# Replace YOUR-USERNAME and REPO-NAME with your GitHub username and the repository name
git clone https://github.com/YOUR-USERNAME/REPO-NAME.git
cd REPO-NAME

# Add upstream remote (replace REPO-NAME with actual repository name)
git remote add upstream https://github.com/aevenoperation/REPO-NAME.git
```

### Step 3: Create Feature Branch
```bash
# Update main branch
git checkout main
git pull upstream main

# Create feature branch
git checkout -b feature/your-feature-name
```

### Step 4: Make Changes
- Follow coding standards
- Write/update tests
- Update documentation
- Keep commits focused

### Step 5: Test Your Changes
```powershell
# Run tests
dotnet test

# Run linting
dotnet format --verify-no-changes

# Run validation
.\.automation\scripts\validate-repos.ps1 -repo YOUR-REPO
```

### Step 6: Commit Changes
```bash
# Stage changes
git add .

# Commit with clear message
git commit -m "feat: add cost optimization dashboard"
```

**Commit Message Format**:
```
type: brief description

Detailed explanation (optional)

Fixes #123
```

**Types**: `feat`, `fix`, `docs`, `style`, `refactor`, `test`, `chore`

### Step 7: Push and Create PR
```bash
# Push to your fork
git push origin feature/your-feature-name

# Create PR via GitHub UI
```

**PR Template**:
```markdown
## Description
Clear description of changes

## Type of Change
- [ ] Bug fix
- [ ] New feature
- [ ] Documentation update
- [ ] Performance improvement

## Testing
- [ ] Unit tests added/updated
- [ ] Integration tests pass
- [ ] Manual testing completed

## Checklist
- [ ] Code follows style guidelines
- [ ] Tests pass
- [ ] Documentation updated
- [ ] No breaking changes (or documented)
```

### Step 8: Code Review
- Address reviewer feedback promptly
- Keep discussions focused and professional
- Make requested changes
- Re-request review after updates

### Step 9: Merge
Once approved:
- PR will be merged by maintainers
- Delete feature branch
- Update local repository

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

## Common Contribution Types

### Bug Fixes
1. Create issue describing bug
2. Include reproduction steps
3. Fix and add regression test
4. Verify fix works

### New Features
1. Discuss in issue first
2. Get design approval
3. Implement with tests
4. Update documentation

### Documentation
1. Identify outdated/missing docs
2. Update content
3. Verify links work
4. Request review

### Performance Improvements
1. Document baseline performance
2. Implement optimization
3. Measure improvement
4. Add performance tests

## Getting Help

### Questions?
- Ask in GitHub Discussions
- Contact repository owner team
- Join team chat channels

### Stuck on Review?
- Ping reviewers after 2 business days
- Ask in team channel
- Contact team lead if urgent

## Recognition

Contributors are recognized in:
- PR merge acknowledgments
- Release notes
- Quarterly contribution highlights
- Annual contributor awards

## See Also

- [Ownership Matrix](Ownership-Matrix) - Team responsibilities
- [Change Management](Change-Management) - Approval process
- [Getting Started](../Getting-Started) - Setup guide
- [Common Workflows](../Getting-Started/Common-Workflows) - Development workflows (coming soon)

---

**Last Updated**: December 16, 2025  
**Owner**: Platform Team
