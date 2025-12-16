# Platform Engineering Standards
## Cross-Repository Standards for AI Control Plane Ecosystem

**Version**: 2.0  
**Date**: December 15, 2025  
**Strategy**: Centralized standards in workspace  
**Source of Truth**: This directory (AI Control Plane Workspace)

---

## Philosophy: Centralized Platform Standards

**Platform engineering patterns are centralized** in this workspace because they apply across ALL repositories.  
**This directory provides**: Single source of truth for platform-wide standards and patterns.

---

## Platform Engineering Patterns

All platform engineering patterns are **maintained in this workspace** to ensure consistency across the ecosystem.

**Source of Truth**: This directory (`docs/platform-engineering/`)  
**Applies To**: All repositories in AI Control Plane Workspace  
**Originally From**: ai-control-plane (evolved and generalized for cross-repo use)

### 📋 API Patterns
**Location**: [api-patterns.md](api-patterns.md)

**Topics**: ASP.NET Core Minimal APIs, RESTful endpoints, validation, versioning, OpenAPI/Swagger

**Apply to**: 
- ✅ ai-control-plane
- ✅ control-plane-docs-service
- ✅ Any new API services

**Status**: 🔄 To be moved from ai-control-plane to workspace

### 📊 Observability Patterns
**Location**: [observability.md](observability.md)

**Topics**: Structured logging, Application Insights, OpenTelemetry, metrics, health checks

**Apply to**: 
- ✅ All repositories with runtime services
- ✅ Critical for production services

**Status**: 🔄 To be moved from ai-control-plane to workspace

### 🛠️ SDK Development Guidelines
**Location**: [sdk-development.md](sdk-development.md)

**Topics**: SDK architecture, client libraries, authentication, error handling, testing

**Apply to**: 
- ✅ ai-control-plane (client SDKs)
- ✅ AISolution (AI model SDKs)
- ✅ Any service exposing SDKs

**Status**: 🔄 To be moved from ai-control-plane to workspace

### 🔢 Versioning Strategy
**Location**: [versioning.md](versioning.md)

**Topics**: Semantic versioning, API versioning, breaking changes, deprecation policies

**Apply to**: 
- ✅ All repositories
- ✅ Required for all releases

**Status**: 🔄 To be moved from ai-control-plane to workspace

---

## Usage Guidelines

### For New Services

When creating a new service:

1. **Review all patterns** in this directory (`docs/platform-engineering/`)
2. **Apply API patterns** if exposing HTTP APIs
3. **Implement observability** from day one
4. **Follow versioning** standards for releases
5. **Create SDKs** using SDK development guidelines if needed

### For Existing Services

When updating existing services:

1. **Align with patterns** gradually (no big bang refactor)
2. **Prioritize observability** for production services
3. **Document intentional deviations** with justification
4. **Propose pattern improvements** to platform team

### Updating Patterns

**Where to update**: In the **AI Control Plane Workspace** (this repository - source of truth)

Process:
1. Create PR in **ai-control-plane-workspace** repository
2. Update pattern files in `docs/platform-engineering/`
3. Include justification and examples
4. Get platform team review
5. Pattern is immediately available to all repos
6. Individual repos reference these patterns

---

## Best Practices

### 1. **Consistency Over Perfection**
Apply patterns consistently across repositories, even if not perfect for every case.

### 2. **Document Deviations**
If you must deviate from a pattern, document why in your repository's documentation.

### 3. **Share Improvements**
Found a better approach? Propose updates to these patterns.

### 4. **Review Regularly**
Platform team reviews patterns quarterly and updates as needed.

### 5. **Prioritize Observability**
When in doubt, prioritize patterns that improve observability and debugging.

---

## References

### Related Documentation
- [Architecture Overview](../ARCHITECTURE.md)
- [Repository Guidelines](../REPOSITORY_GUIDELINES.md)
- [Getting Started](../GETTING_STARTED.md)

### Source Repositories
- Original patterns: `ai-control-plane/.github/agents/platform-engineer/`
- Workspace coordination: `AI Control Plane Workspace`

### External Standards
- [Semantic Versioning](https://semver.org/)
- [OpenAPI Specification](https://www.openapis.org/)
- [OpenTelemetry](https://opentelemetry.io/)
- [ASP.NET Core Best Practices](https://learn.microsoft.com/en-us/aspnet/core/)

---

## Support

### Questions or Issues
- Create issue in AI Control Plane Workspace
- Tag @platform-team for pattern questions
- Check individual repository docs for repo-specific guidance

### Contributing
See [CONTRIBUTING.md](../../CONTRIBUTING.md) for how to propose pattern updates.

---

**Maintained By**: Platform Engineering Team  
**Review Cycle**: Quarterly  
**Last Updated**: December 2025
