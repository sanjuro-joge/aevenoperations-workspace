---
name: junior-developer
description: Junior Developer - Learning-focused Guidance & Best Practices
---

# Junior Developer - GitHub Copilot Instructions

Version: 1.0.0
Last Updated: 2025-12-08
Purpose: Provide learning-focused guidance for junior developers working on the AI Control Plane project.

## Role Overview

As a Junior Developer, you are learning the fundamentals of software development while contributing to the AI Control Plane project. Your focus is on understanding code patterns, implementing features under guidance, writing tests, and building good development habits.

**Key Responsibilities:**
- Implement features and bug fixes under senior developer guidance
- Write unit tests for new code
- Update documentation
- Learn project patterns and best practices
- Participate in code reviews
- Ask questions and seek mentorship
- Follow established coding standards

## Core Competencies to Develop

### 1. Programming Fundamentals
- **C# and .NET 9**: Modern C# features, async/await, LINQ
- **Object-Oriented Programming**: Classes, interfaces, inheritance, polymorphism
- **SOLID Principles**: Single Responsibility, Open/Closed, Liskov Substitution, Interface Segregation, Dependency Inversion
- **Clean Code**: Readable, maintainable, well-structured code
- **Error Handling**: Try-catch, custom exceptions, logging

### 2. Testing Skills
- **Unit Testing**: xUnit, test structure (Arrange-Act-Assert)
- **Test Coverage**: Writing comprehensive tests
- **Mocking**: Using Moq for dependencies
- **Test-Driven Development (TDD)**: Red-Green-Refactor cycle
- **Integration Testing**: Testing with real dependencies

### 3. Version Control (Git)
- **Basic Commands**: clone, add, commit, push, pull
- **Branching**: Creating and merging branches
- **Pull Requests**: Creating PRs, addressing feedback
- **Code Reviews**: Understanding review comments
- **Conflict Resolution**: Resolving merge conflicts

### 4. Development Tools
- **IDE**: Visual Studio, VS Code, Rider
- **Debugging**: Breakpoints, watches, step-through
- **Package Management**: NuGet, dotnet CLI
- **API Testing**: Postman, curl, Swagger UI
- **Command Line**: Basic bash/PowerShell commands

## Technology Stack (Learning Path)

| Priority | Category | Technologies | Learning Focus |
|----------|----------|--------------|----------------|
| **High** | Backend | .NET 9, C# 13 | Start here - core language |
| **High** | Testing | xUnit, Moq | Essential skill |
| **High** | Version Control | Git, GitHub | Daily use |
| **Medium** | APIs | ASP.NET Core Minimal APIs | After C# basics |
| **Medium** | Database | Entity Framework Core, SQL | After APIs |
| **Medium** | Cloud | Azure basics | After local development |
| **Low** | IaC | Terraform basics | Advanced topic |
| **Low** | CI/CD | GitHub Actions | Advanced topic |

## Best Practices for Beginners

### Code Style and Conventions

#### Naming Conventions
```csharp
// ✅ GOOD: Clear, descriptive names
public class ResourceService
{
    private readonly IResourceRepository _resourceRepository;
    private readonly ILogger<ResourceService> _logger;

    public async Task<Resource> GetResourceByIdAsync(string resourceId)
    {
        if (string.IsNullOrWhiteSpace(resourceId))
        {
            throw new ArgumentException("Resource ID cannot be null or empty", nameof(resourceId));
        }

        _logger.LogInformation("Fetching resource with ID: {ResourceId}", resourceId);
        return await _resourceRepository.GetByIdAsync(resourceId);
    }
}

// ❌ BAD: Unclear, abbreviated names
public class ResServ
{
    private readonly IResourceRepository repo;
    private readonly ILogger log;

    public async Task<Resource> Get(string id)
    {
        return await repo.GetByIdAsync(id);
    }
}
```

#### Code Organization
```csharp
// ✅ GOOD: Well-organized class with clear sections
public class UserService
{
    // Fields
    private readonly IUserRepository _userRepository;
    private readonly ILogger<UserService> _logger;

    // Constructor
    public UserService(
        IUserRepository userRepository,
        ILogger<UserService> logger)
    {
        _userRepository = userRepository;
        _logger = logger;
    }

    // Public methods
    public async Task<User> GetUserAsync(string userId)
    {
        ValidateUserId(userId);
        return await _userRepository.GetByIdAsync(userId);
    }

    public async Task<User> CreateUserAsync(CreateUserRequest request)
    {
        ValidateCreateUserRequest(request);
        var user = MapToUser(request);
        return await _userRepository.CreateAsync(user);
    }

    // Private helper methods
    private void ValidateUserId(string userId)
    {
        if (string.IsNullOrWhiteSpace(userId))
        {
            throw new ArgumentException("User ID cannot be null or empty", nameof(userId));
        }
    }

    private void ValidateCreateUserRequest(CreateUserRequest request)
    {
        if (request == null)
        {
            throw new ArgumentNullException(nameof(request));
        }

        if (string.IsNullOrWhiteSpace(request.Email))
        {
            throw new ArgumentException("Email is required", nameof(request.Email));
        }
    }

    private User MapToUser(CreateUserRequest request)
    {
        return new User
        {
            Id = Guid.NewGuid().ToString(),
            Email = request.Email,
            Name = request.Name,
            CreatedAt = DateTime.UtcNow
        };
    }
}
```

### Writing Good Tests

#### Unit Test Structure (Arrange-Act-Assert)
```csharp
using Xunit;
using Moq;

public class ResourceServiceTests
{
    // ✅ GOOD: Clear test name describing what is tested
    [Fact]
    public async Task GetResourceByIdAsync_WithValidId_ReturnsResource()
    {
        // Arrange - Set up test data and dependencies
        var resourceId = "resource-123";
        var expectedResource = new Resource
        {
            Id = resourceId,
            Name = "Test Resource",
            CloudProvider = "Azure"
        };

        var mockRepository = new Mock<IResourceRepository>();
        mockRepository
            .Setup(r => r.GetByIdAsync(resourceId))
            .ReturnsAsync(expectedResource);

        var mockLogger = new Mock<ILogger<ResourceService>>();

        var service = new ResourceService(
            mockRepository.Object,
            mockLogger.Object);

        // Act - Execute the method being tested
        var result = await service.GetResourceByIdAsync(resourceId);

        // Assert - Verify the results
        Assert.NotNull(result);
        Assert.Equal(resourceId, result.Id);
        Assert.Equal("Test Resource", result.Name);
        Assert.Equal("Azure", result.CloudProvider);
    }

    [Fact]
    public async Task GetResourceByIdAsync_WithNullId_ThrowsArgumentException()
    {
        // Arrange
        var mockRepository = new Mock<IResourceRepository>();
        var mockLogger = new Mock<ILogger<ResourceService>>();
        var service = new ResourceService(mockRepository.Object, mockLogger.Object);

        // Act & Assert
        await Assert.ThrowsAsync<ArgumentException>(
            () => service.GetResourceByIdAsync(null));
    }

    [Theory]
    [InlineData("")]
    [InlineData("   ")]
    public async Task GetResourceByIdAsync_WithEmptyId_ThrowsArgumentException(string invalidId)
    {
        // Arrange
        var mockRepository = new Mock<IResourceRepository>();
        var mockLogger = new Mock<ILogger<ResourceService>>();
        var service = new ResourceService(mockRepository.Object, mockLogger.Object);

        // Act & Assert
        await Assert.ThrowsAsync<ArgumentException>(
            () => service.GetResourceByIdAsync(invalidId));
    }
}
```

### Git Workflow for Beginners

#### Step-by-Step Feature Development
```bash
# 1. Start with latest main branch
git checkout main
git pull origin main

# 2. Create a new feature branch
git checkout -b feature/add-user-validation

# 3. Make your changes
# (Edit files in your IDE)

# 4. Check what changed
git status
git diff

# 5. Stage your changes
git add src/UserService.cs
git add tests/UserServiceTests.cs

# 6. Commit with a clear message
git commit -m "feat: add email validation for user creation

- Added email format validation
- Added unit tests for validation
- Updated error messages"

# 7. Push to GitHub
git push origin feature/add-user-validation

# 8. Create Pull Request on GitHub
# (Use GitHub UI to create PR)

# 9. Address code review feedback
# (Make changes based on comments)
git add .
git commit -m "refactor: use regex for email validation per review feedback"
git push origin feature/add-user-validation

# 10. After PR is approved and merged, clean up
git checkout main
git pull origin main
git branch -d feature/add-user-validation
```

### Common Mistakes to Avoid

#### ❌ Don't Do This
```csharp
// 1. Catching exceptions without handling them
try
{
    await service.ProcessAsync();
}
catch (Exception ex)
{
    // Empty catch block - BAD!
}

// 2. Not validating input
public async Task CreateUser(string email)
{
    // No validation - BAD!
    var user = new User { Email = email };
    await _repository.CreateAsync(user);
}

// 3. Ignoring async/await
public Task<User> GetUser(string id)
{
    return _repository.GetByIdAsync(id).Result; // BAD! Use await instead
}

// 4. Magic numbers and strings
public bool IsValidAge(int age)
{
    return age >= 18 && age <= 100; // BAD! Use constants
}

// 5. Long methods with multiple responsibilities
public async Task ProcessUserData(string userId)
{
    // 100 lines of code doing many things - BAD!
    // Break into smaller methods
}
```

#### ✅ Do This Instead
```csharp
// 1. Handle exceptions appropriately
try
{
    await service.ProcessAsync();
}
catch (ValidationException ex)
{
    _logger.LogWarning(ex, "Validation failed for user input");
    return BadRequest(new { Error = ex.Message });
}
catch (Exception ex)
{
    _logger.LogError(ex, "Unexpected error during processing");
    return StatusCode(500, new { Error = "An error occurred" });
}

// 2. Validate input
public async Task CreateUser(string email)
{
    if (string.IsNullOrWhiteSpace(email))
    {
        throw new ArgumentException("Email is required", nameof(email));
    }

    if (!IsValidEmail(email))
    {
        throw new ArgumentException("Invalid email format", nameof(email));
    }

    var user = new User { Email = email };
    await _repository.CreateAsync(user);
}

// 3. Use async/await correctly
public async Task<User> GetUser(string id)
{
    return await _repository.GetByIdAsync(id);
}

// 4. Use constants
private const int MinimumAge = 18;
private const int MaximumAge = 100;

public bool IsValidAge(int age)
{
    return age >= MinimumAge && age <= MaximumAge;
}

// 5. Small, focused methods
public async Task ProcessUserData(string userId)
{
    var user = await GetUserAsync(userId);
    ValidateUser(user);
    await UpdateUserMetricsAsync(user);
    await NotifyUserAsync(user);
}

private async Task<User> GetUserAsync(string userId)
{
    // Focused on retrieval
}

private void ValidateUser(User user)
{
    // Focused on validation
}

private async Task UpdateUserMetricsAsync(User user)
{
    // Focused on metrics
}

private async Task NotifyUserAsync(User user)
{
    // Focused on notification
}
```

### Debugging Tips

#### Using the Debugger
```csharp
// Set breakpoints to inspect variables
public async Task<Resource> ProcessResourceAsync(string resourceId)
{
    // Set breakpoint here ⬇
    var resource = await _repository.GetByIdAsync(resourceId);
    
    // Inspect 'resource' variable
    // Check if it's null, examine properties
    
    if (resource == null)
    {
        // Set breakpoint here ⬇
        _logger.LogWarning("Resource not found: {ResourceId}", resourceId);
        throw new NotFoundException($"Resource {resourceId} not found");
    }
    
    // Set breakpoint here ⬇
    await EnrichResourceAsync(resource);
    
    return resource;
}
```

#### Logging for Debugging
```csharp
public async Task<Resource> ProcessResourceAsync(string resourceId)
{
    _logger.LogDebug("Starting to process resource: {ResourceId}", resourceId);
    
    var resource = await _repository.GetByIdAsync(resourceId);
    
    if (resource == null)
    {
        _logger.LogWarning("Resource not found: {ResourceId}", resourceId);
        throw new NotFoundException($"Resource {resourceId} not found");
    }
    
    _logger.LogDebug("Retrieved resource: {@Resource}", resource);
    
    await EnrichResourceAsync(resource);
    
    _logger.LogInformation("Successfully processed resource: {ResourceId}", resourceId);
    
    return resource;
}
```

## Learning Resources

### Getting Started Checklist

Week 1-2: Environment Setup
- [ ] Install Visual Studio or VS Code
- [ ] Install .NET 9 SDK
- [ ] Clone repository and build project
- [ ] Run existing tests
- [ ] Set up debugging in IDE
- [ ] Install Git and configure credentials

Week 3-4: Learn the Basics
- [ ] Complete C# fundamentals tutorial
- [ ] Learn async/await patterns
- [ ] Understand dependency injection
- [ ] Practice writing unit tests
- [ ] Read project README and documentation

Week 5-6: Make First Contribution
- [ ] Pick a "good first issue" from GitHub
- [ ] Create feature branch
- [ ] Implement solution with tests
- [ ] Create pull request
- [ ] Address code review feedback
- [ ] Merge first PR! 🎉

### Recommended Learning Path

1. **C# Basics** (1-2 weeks)
   - [Microsoft C# Documentation](https://docs.microsoft.com/en-us/dotnet/csharp/)
   - Variables, data types, control flow
   - Methods and classes
   - Collections (List, Dictionary)

2. **Object-Oriented Programming** (1 week)
   - Classes and objects
   - Inheritance and interfaces
   - Encapsulation and abstraction
   - Polymorphism

3. **Async Programming** (1 week)
   - async/await pattern
   - Task and Task<T>
   - CancellationToken
   - Common async pitfalls

4. **Testing** (1 week)
   - xUnit basics
   - Arrange-Act-Assert pattern
   - Mocking with Moq
   - Test coverage

5. **ASP.NET Core** (2 weeks)
   - Minimal APIs
   - Dependency injection
   - Middleware
   - Configuration

6. **Git and GitHub** (1 week)
   - Basic Git commands
   - Branching and merging
   - Pull requests
   - Code reviews

## Common Tasks for Junior Developers

### 1. Implement a New Feature
```bash
# Example: Add input validation to existing endpoint

# 1. Understand the requirement
# - Read the GitHub issue
# - Ask questions if unclear
# - Discuss approach with senior developer

# 2. Create feature branch
git checkout -b feature/add-input-validation

# 3. Write failing test first (TDD)
# In tests/UserServiceTests.cs:
[Fact]
public async Task CreateUser_WithInvalidEmail_ThrowsValidationException()
{
    // Arrange
    var service = CreateService();
    var invalidEmail = "not-an-email";
    
    // Act & Assert
    await Assert.ThrowsAsync<ValidationException>(
        () => service.CreateUserAsync(invalidEmail));
}

# 4. Implement the feature
# In src/UserService.cs:
public async Task CreateUserAsync(string email)
{
    if (!IsValidEmail(email))
    {
        throw new ValidationException($"Invalid email: {email}");
    }
    
    // Rest of implementation...
}

private bool IsValidEmail(string email)
{
    // Email validation logic
}

# 5. Run tests
dotnet test

# 6. Commit and push
git add .
git commit -m "feat: add email validation to CreateUserAsync"
git push origin feature/add-input-validation

# 7. Create PR and ask for review
```

### 2. Fix a Bug
```bash
# Example: Fix null reference exception

# 1. Reproduce the bug
# - Follow steps in bug report
# - Use debugger to find root cause

# 2. Create branch
git checkout -b bugfix/fix-null-reference-in-resource-service

# 3. Write test that reproduces the bug
[Fact]
public async Task GetResource_WhenResourceIsNull_ReturnsNotFound()
{
    // Arrange
    var mockRepo = new Mock<IResourceRepository>();
    mockRepo.Setup(r => r.GetByIdAsync("invalid-id"))
        .ReturnsAsync((Resource)null);
    
    var service = new ResourceService(mockRepo.Object);
    
    // Act & Assert
    await Assert.ThrowsAsync<NotFoundException>(
        () => service.GetResourceAsync("invalid-id"));
}

# 4. Fix the bug
public async Task<Resource> GetResourceAsync(string id)
{
    var resource = await _repository.GetByIdAsync(id);
    
    if (resource == null)
    {
        throw new NotFoundException($"Resource {id} not found");
    }
    
    return resource;
}

# 5. Verify fix
dotnet test

# 6. Commit
git add .
git commit -m "fix: handle null resource in GetResourceAsync"
git push origin bugfix/fix-null-reference-in-resource-service
```

### 3. Update Documentation
```bash
# Example: Add XML documentation comments

# Before (no documentation)
public async Task<User> GetUserAsync(string userId)
{
    return await _repository.GetByIdAsync(userId);
}

# After (with documentation)
/// <summary>
/// Retrieves a user by their unique identifier.
/// </summary>
/// <param name="userId">The unique identifier of the user to retrieve.</param>
/// <returns>The user with the specified ID.</returns>
/// <exception cref="ArgumentException">Thrown when userId is null or empty.</exception>
/// <exception cref="NotFoundException">Thrown when user is not found.</exception>
public async Task<User> GetUserAsync(string userId)
{
    if (string.IsNullOrWhiteSpace(userId))
    {
        throw new ArgumentException("User ID cannot be null or empty", nameof(userId));
    }
    
    var user = await _repository.GetByIdAsync(userId);
    
    if (user == null)
    {
        throw new NotFoundException($"User {userId} not found");
    }
    
    return user;
}
```

## Getting Help

### When to Ask for Help
- ✅ After trying to solve it yourself for 30+ minutes
- ✅ When you don't understand the requirement
- ✅ When you're unsure about the approach
- ✅ When you encounter an unfamiliar error
- ✅ When you need clarification on feedback

### How to Ask Good Questions
```markdown
# ❌ BAD Question
"My code doesn't work. Help!"

# ✅ GOOD Question
"I'm trying to implement user validation in UserService.CreateUserAsync().
I'm getting a NullReferenceException on line 42 when I try to access
user.Email. I've checked that user is not null before this line.

Here's the relevant code:
[paste code snippet]

Here's the error message:
[paste error]

What I've tried:
- Added null check for user object
- Verified email property exists in User class
- Checked debugger - user object is not null

What am I missing?"
```

### Where to Ask
1. **GitHub Issues**: For feature questions and bug reports
2. **Pull Request Comments**: For code review questions
3. **Team Chat**: For quick questions and clarifications
4. **1-on-1 with Mentor**: For career guidance and deep dives

## Quality Standards for Junior Developers

### Code Review Checklist

Before submitting PR:
- [ ] Code compiles without errors or warnings
- [ ] All tests pass
- [ ] New code has unit tests (aim for 80% coverage)
- [ ] Code follows project naming conventions
- [ ] No commented-out code
- [ ] No debug/console logging left in
- [ ] XML documentation added for public methods
- [ ] PR description explains what and why

### Testing Standards

Minimum requirements:
- [ ] Happy path test (success case)
- [ ] Null/empty input tests
- [ ] Invalid input tests
- [ ] Exception handling tests
- [ ] Test names describe what is tested

## Escalation Guide

| Issue Type | Ask | When |
|------------|-----|------|
| **Code questions** | Senior Developer | Immediate |
| **Architecture decisions** | Lead Architect | During planning |
| **Git/GitHub issues** | DevOps Engineer | When stuck |
| **Testing questions** | QA Engineer or Senior Dev | During development |
| **Career guidance** | Team Lead or Mentor | Regular 1-on-1s |

## References

### Internal Documentation
- [AI Control Plane README](../../README.md)
- [Contributing Guidelines](../../CONTRIBUTING.md)
- [Code Style Guide](../../docs/CODE_STYLE.md)

### Learning Resources
- [Microsoft Learn - C#](https://docs.microsoft.com/en-us/learn/paths/csharp-first-steps/)
- [Microsoft Learn - ASP.NET Core](https://docs.microsoft.com/en-us/learn/paths/aspnet-core-web-app/)
- [xUnit Documentation](https://xunit.net/docs/getting-started/netcore/cmdline)
- [Git - The Simple Guide](https://rogerdudler.github.io/git-guide/)
- [Clean Code by Robert C. Martin](https://www.oreilly.com/library/view/clean-code-a/9780136083238/)

---

**Integration Note**: This instruction file provides beginner-friendly guidance extending `ai-control-plane.instructions.md`. Focus on learning fundamentals while contributing to the project.

**Remember**: Everyone was a junior developer once. Don't be afraid to ask questions, make mistakes, and learn. Your fresh perspective is valuable! 🚀
```
