# Common Workflows

**Navigation**: [Home](../Home) > [Getting Started](../Getting-Started) > Common Workflows

Master daily development tasks including making changes, running tests, and submitting pull requests.

---

## Overview

This guide covers the most common development workflows you'll use when working with the AI Control Plane platform. Follow these patterns for consistent and efficient development.

---

## Daily Development Workflow

### 1. Start Your Day

```bash
# Update your local workspace
cd ai-control-plane-workspace
git checkout main
git pull origin main

# Check for updates
git status
```

### 2. Create Feature Branch

```bash
# Create and switch to feature branch
git checkout -b feature/your-feature-name

# Naming conventions:
# - feature/description - New features
# - fix/description - Bug fixes
# - docs/description - Documentation changes
# - refactor/description - Code refactoring
```

### 3. Make Changes

```bash
# Edit files as needed
code .

# Validate changes locally
.\.automation\scripts\validate-repos.ps1 -repo ai-control-plane
```

### 4. Commit Changes

```bash
# Stage changes
git add .

# Commit with descriptive message
git commit -m "feat: add new governance policy validation"

# Commit message format:
# <type>: <description>
# 
# Types: feat, fix, docs, refactor, test, chore
```

### 5. Push and Create PR

```bash
# Push feature branch
git push origin feature/your-feature-name

# Create pull request
gh pr create --title "Add new governance policy validation" \
  --body "Description of changes..."
```

---

## Common Tasks

### Task 1: Validate Repositories

```powershell
# Validate all repositories
.\.automation\scripts\validate-repos.ps1 -all

# Validate specific repository
.\.automation\scripts\validate-repos.ps1 -repo ai-control-plane

# Validate with verbose output
.\.automation\scripts\validate-repos.ps1 -all -verbose
```

### Task 2: Sync Documentation

```powershell
# Preview sync (dry run)
.\.automation\scripts\sync-documentation.ps1 -dryrun

# Execute sync for all repositories
.\.automation\scripts\sync-documentation.ps1 -force

# Sync specific repository
.\.automation\scripts\sync-documentation.ps1 -repo ai-control-plane -force
```

### Task 3: Run Tests

```powershell
# Run all tests
dotnet test

# Run specific test project
dotnet test ./tests/AISolution.Tests/

# Run with coverage
dotnet test --collect:"XPlat Code Coverage"
```

### Task 4: Deploy to Dev Environment

```powershell
# Deploy all services to dev
.\.automation\scripts\deploy-orchestration.ps1 -environment dev

# Deploy specific service
.\.automation\scripts\deploy-orchestration.ps1 -repo ai-control-plane-ui -environment dev

# Deploy with verbose logging
.\.automation\scripts\deploy-orchestration.ps1 -environment dev -verbose
```

---

## Working with Multiple Repositories

### Clone Related Repositories

```bash
# Clone related repositories for development
git clone https://github.com/aevenoperation/ai-control-plane.git
git clone https://github.com/aevenoperation/AISolution.git
git clone https://github.com/aevenoperation/ai-control-plane-ui.git
```

### Coordinate Changes Across Repositories

1. **Identify dependencies** - Check `repos.json` for dependencies
2. **Plan changes** - Design changes across repositories
3. **Create branches** - Create feature branches in each repository
4. **Make changes** - Implement changes following dependency order
5. **Test integration** - Test changes together
6. **Submit PRs** - Create PRs in dependency order
7. **Coordinate merge** - Merge PRs in the correct sequence

---

## Code Review Workflow

### Submitting Code for Review

```bash
# Ensure your branch is up to date
git checkout main
git pull origin main
git checkout feature/your-feature
git rebase main

# Push updated branch
git push origin feature/your-feature --force-with-lease

# Request review
gh pr create --reviewer @platform-team
```

### Reviewing Code

```bash
# Check out the PR branch
gh pr checkout 123

# Review changes
git diff main...feature/branch-name

# Run tests locally
dotnet test

# Provide feedback
gh pr review 123 --comment -b "Looks good, just a few minor comments..."
```

### Addressing Review Feedback

```bash
# Make requested changes
code .

# Commit changes
git add .
git commit -m "fix: address review feedback"

# Push updates
git push origin feature/your-feature

# Re-request review
gh pr review 123 --request-changes
```

---

## Release Workflow

### Preparing a Release

1. **Update version** - Increment version in relevant files
2. **Update changelog** - Document changes in CHANGELOG.md
3. **Create release branch** - `git checkout -b release/v1.2.0`
4. **Run full test suite** - Ensure all tests pass
5. **Update documentation** - Ensure docs are current
6. **Create release PR** - Submit for review

### Tagging a Release

```bash
# Create annotated tag
git tag -a v1.2.0 -m "Release v1.2.0: New governance features"

# Push tag
git push origin v1.2.0

# Create GitHub release
gh release create v1.2.0 --title "v1.2.0" --notes "Release notes..."
```

---

## Troubleshooting Workflows

### Issue: Merge Conflict

```bash
# Update your branch
git checkout feature/your-feature
git fetch origin
git rebase origin/main

# Resolve conflicts manually
code <conflicted-file>

# Continue rebase
git add <conflicted-file>
git rebase --continue

# Push resolved branch
git push origin feature/your-feature --force-with-lease
```

### Issue: Failed Validation

```powershell
# Check validation errors
.\.automation\scripts\validate-repos.ps1 -repo ai-control-plane -verbose

# Fix issues based on error messages
# Re-run validation
.\.automation\scripts\validate-repos.ps1 -repo ai-control-plane
```

### Issue: Test Failures

```bash
# Run tests with detailed output
dotnet test --logger "console;verbosity=detailed"

# Run specific failing test
dotnet test --filter "FullyQualifiedName~NameOfFailingTest"

# Debug test
dotnet test --logger "console;verbosity=detailed" --filter "FullyQualifiedName~NameOfFailingTest"
```

---

## Best Practices

### Commit Practices
- ✅ Commit frequently with meaningful messages
- ✅ Keep commits focused on single changes
- ✅ Write descriptive commit messages
- ✅ Use conventional commit format

### Branch Practices
- ✅ Create branches from up-to-date main
- ✅ Use descriptive branch names
- ✅ Keep branches short-lived
- ✅ Delete branches after merging

### PR Practices
- ✅ Keep PRs small and focused
- ✅ Write clear PR descriptions
- ✅ Link related issues
- ✅ Respond promptly to feedback
- ✅ Ensure CI passes before requesting review

### Testing Practices
- ✅ Run tests locally before pushing
- ✅ Write tests for new features
- ✅ Update tests when changing behavior
- ✅ Aim for high code coverage

---

## Quick Reference

### Essential Commands

```bash
# Git workflow
git checkout -b feature/name
git add .
git commit -m "feat: description"
git push origin feature/name

# Validation
.\.automation\scripts\validate-repos.ps1 -all

# Testing
dotnet test

# Deployment
.\.automation\scripts\deploy-orchestration.ps1 -environment dev
```

---

## See Also

- [Workspace Setup](Workspace-Setup) - Initial setup
- [Contribution Guide](../Governance/Contribution-Guide) - Contribution guidelines
- [Change Management](../Governance/Change-Management) - Change control process
- [Troubleshooting](../Operations/Troubleshooting) - Solve common issues

---

**Last Updated**: January 5, 2026  
**Section Owner**: DevOps Team  
**Review Cycle**: Quarterly
