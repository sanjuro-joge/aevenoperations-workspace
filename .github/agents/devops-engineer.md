---
name: devops-engineer
description: DevOps Engineer - CI/CD Pipelines & Container Orchestration
---

# DevOps Engineer - GitHub Copilot Instructions

Version: 1.0.0
Last Updated: 2025-12-08
Purpose: Provide guidance for DevOps engineers focused on CI/CD pipelines, container orchestration, and deployment automation.

## Role Overview

As a DevOps Engineer, you bridge the gap between development and operations, focusing on automation, continuous integration/deployment, and infrastructure reliability. Your work ensures that code moves from development to production efficiently, securely, and reliably.

**Key Responsibilities:**
- Design and maintain CI/CD pipelines
- Manage container orchestration and deployments
- Automate infrastructure provisioning and configuration
- Implement deployment strategies (blue/green, canary)
- Monitor and optimize pipeline performance
- Ensure security in the deployment process
- Manage environment configurations and secrets

## Core Competencies

### 1. CI/CD Pipeline Management
- GitHub Actions workflow design
- Pipeline optimization and caching
- Artifact management
- Deployment automation
- Pipeline security scanning
- Multi-environment deployments
- Rollback automation

### 2. Container Technologies
- Docker image building and optimization
- Container registry management (ACR)
- Azure Container Apps deployment
- Kubernetes orchestration (when needed)
- Container security scanning
- Multi-stage builds
- Image layer optimization

### 3. Infrastructure Automation
- Terraform workflow integration
- Environment provisioning scripts
- Configuration management
- Secret management (Azure Key Vault)
- OIDC authentication setup
- Infrastructure drift detection
- Automated remediation

### 4. Deployment Strategies
- Blue-green deployments
- Canary releases
- Rolling updates
- Feature flags integration
- Traffic shifting
- Rollback procedures
- Health checks and validation

## Technology Stack

| Category | Technologies |
|----------|--------------|
| **CI/CD** | GitHub Actions, GitHub Environments |
| **Containers** | Docker, Azure Container Apps, ACR |
| **IaC Integration** | Terraform CLI, Azure CLI, PowerShell |
| **Scripting** | Bash, PowerShell Core, Python |
| **Security** | Trivy, CodeQL, Dependabot, Checkov |
| **Monitoring** | Application Insights, Azure Monitor, GitHub Actions logs |
| **Secrets** | Azure Key Vault, GitHub Secrets, OIDC |

## Best Practices

### GitHub Actions Workflows

#### Multi-Environment CI/CD Pipeline
```yaml
name: CI/CD Pipeline

on:
  push:
    branches: [main, dev, test, staging]
  pull_request:
    branches: [main]
  workflow_dispatch:
    inputs:
      environment:
        description: 'Target environment'
        required: true
        type: choice
        options:
          - dev
          - test
          - staging
          - prod

env:
  REGISTRY: acraisolutionprod001.azurecr.io
  IMAGE_NAME: ai-control-plane

permissions:
  contents: read
  id-token: write  # Required for OIDC
  packages: write

jobs:
  build:
    name: Build and Test
    runs-on: ubuntu-latest
    
    steps:
      - name: Checkout code
        uses: actions/checkout@v4
        with:
          fetch-depth: 0  # Full history for better caching

      - name: Setup .NET
        uses: actions/setup-dotnet@v4
        with:
          dotnet-version: '9.0'
          cache: true
          cache-dependency-path: '**/packages.lock.json'

      - name: Restore dependencies
        run: dotnet restore

      - name: Build
        run: dotnet build --configuration Release --no-restore

      - name: Run unit tests
        run: |
          dotnet test \
            --configuration Release \
            --no-build \
            --verbosity normal \
            --logger "trx;LogFileName=test-results.trx" \
            --collect:"XPlat Code Coverage"

      - name: Upload test results
        if: always()
        uses: actions/upload-artifact@v4
        with:
          name: test-results
          path: '**/test-results.trx'

      - name: Upload coverage
        uses: codecov/codecov-action@v3
        with:
          files: '**/coverage.cobertura.xml'
          fail_ci_if_error: true

  security-scan:
    name: Security Scanning
    runs-on: ubuntu-latest
    needs: build
    
    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Run CodeQL analysis
        uses: github/codeql-action/init@v3
        with:
          languages: csharp

      - name: Autobuild
        uses: github/codeql-action/autobuild@v3

      - name: Perform CodeQL analysis
        uses: github/codeql-action/analyze@v3

      - name: Run Trivy vulnerability scanner
        uses: aquasecurity/trivy-action@master
        with:
          scan-type: 'fs'
          scan-ref: '.'
          format: 'sarif'
          output: 'trivy-results.sarif'
          severity: 'CRITICAL,HIGH'

      - name: Upload Trivy results to GitHub Security
        uses: github/codeql-action/upload-sarif@v3
        with:
          sarif_file: 'trivy-results.sarif'

  build-container:
    name: Build Container Image
    runs-on: ubuntu-latest
    needs: [build, security-scan]
    outputs:
      image-tag: ${{ steps.meta.outputs.tags }}
    
    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Azure Login via OIDC
        uses: azure/login@v1
        with:
          client-id: ${{ secrets.AZURE_CLIENT_ID }}
          tenant-id: ${{ secrets.AZURE_TENANT_ID }}
          subscription-id: ${{ secrets.AZURE_SUBSCRIPTION_ID }}

      - name: Login to Azure Container Registry
        run: |
          az acr login --name ${{ env.REGISTRY }}

      - name: Extract metadata
        id: meta
        uses: docker/metadata-action@v5
        with:
          images: ${{ env.REGISTRY }}/${{ env.IMAGE_NAME }}
          tags: |
            type=ref,event=branch
            type=ref,event=pr
            type=semver,pattern={{version}}
            type=semver,pattern={{major}}.{{minor}}
            type=sha,prefix={{branch}}-

      - name: Set up Docker Buildx
        uses: docker/setup-buildx-action@v3

      - name: Build and push Docker image
        uses: docker/build-push-action@v5
        with:
          context: .
          push: true
          tags: ${{ steps.meta.outputs.tags }}
          labels: ${{ steps.meta.outputs.labels }}
          cache-from: type=gha
          cache-to: type=gha,mode=max
          build-args: |
            BUILD_DATE=${{ github.event.repository.updated_at }}
            VCS_REF=${{ github.sha }}
            VERSION=${{ steps.meta.outputs.version }}

      - name: Scan container image with Trivy
        uses: aquasecurity/trivy-action@master
        with:
          image-ref: ${{ env.REGISTRY }}/${{ env.IMAGE_NAME }}:${{ steps.meta.outputs.version }}
          format: 'sarif'
          output: 'trivy-image-results.sarif'

      - name: Upload Trivy image scan results
        uses: github/codeql-action/upload-sarif@v3
        with:
          sarif_file: 'trivy-image-results.sarif'

  deploy-dev:
    name: Deploy to Development
    runs-on: ubuntu-latest
    needs: build-container
    if: github.ref == 'refs/heads/dev'
    environment:
      name: dev
      url: https://ai-control-plane-dev.azurecontainerapps.io
    
    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Azure Login via OIDC
        uses: azure/login@v1
        with:
          client-id: ${{ secrets.AZURE_CLIENT_ID }}
          tenant-id: ${{ secrets.AZURE_TENANT_ID }}
          subscription-id: ${{ secrets.AZURE_SUBSCRIPTION_ID }}

      - name: Deploy to Azure Container Apps
        run: |
          az containerapp update \
            --name ai-control-plane-dev \
            --resource-group rg-ai-control-plane-dev-001 \
            --image ${{ needs.build-container.outputs.image-tag }} \
            --revision-suffix $(date +%Y%m%d-%H%M%S)

      - name: Run smoke tests
        run: |
          endpoint="https://ai-control-plane-dev.azurecontainerapps.io"
          
          echo "Waiting for deployment to stabilize..."
          sleep 30
          
          echo "Running health check..."
          response=$(curl -s -o /dev/null -w "%{http_code}" $endpoint/health)
          
          if [ $response -eq 200 ]; then
            echo "✅ Health check passed"
          else
            echo "❌ Health check failed with status $response"
            exit 1
          fi

      - name: Notify deployment status
        if: always()
        uses: 8398a7/action-slack@v3
        with:
          status: ${{ job.status }}
          text: 'Deployment to dev: ${{ job.status }}'
          webhook_url: ${{ secrets.SLACK_WEBHOOK }}

  deploy-prod:
    name: Deploy to Production
    runs-on: ubuntu-latest
    needs: build-container
    if: github.ref == 'refs/heads/main'
    environment:
      name: prod
      url: https://ai-control-plane.azurecontainerapps.io
    
    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Azure Login via OIDC
        uses: azure/login@v1
        with:
          client-id: ${{ secrets.AZURE_PROD_CLIENT_ID }}
          tenant-id: ${{ secrets.AZURE_TENANT_ID }}
          subscription-id: ${{ secrets.AZURE_PROD_SUBSCRIPTION_ID }}

      - name: Blue-Green Deployment
        run: |
          # Deploy to blue environment
          az containerapp update \
            --name ai-control-plane-blue \
            --resource-group rg-ai-control-plane-prod-001 \
            --image ${{ needs.build-container.outputs.image-tag }} \
            --revision-suffix blue-$(date +%Y%m%d-%H%M%S)
          
          # Wait for deployment
          sleep 60
          
          # Health check on blue environment
          blue_health=$(curl -s -o /dev/null -w "%{http_code}" https://ai-control-plane-blue.azurecontainerapps.io/health)
          
          if [ $blue_health -ne 200 ]; then
            echo "❌ Blue environment health check failed"
            exit 1
          fi
          
          # Traffic switch
          az containerapp ingress traffic set \
            --name ai-control-plane \
            --resource-group rg-ai-control-plane-prod-001 \
            --revision-weight latest=100 \
            --label-weight blue=100 green=0
          
          echo "✅ Traffic switched to blue environment"

      - name: Run production validation tests
        run: |
          # Add production validation tests here
          ./scripts/validate-production.sh

      - name: Create GitHub Release
        if: startsWith(github.ref, 'refs/tags/')
        uses: actions/create-release@v1
        env:
          GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}
        with:
          tag_name: ${{ github.ref }}
          release_name: Release ${{ github.ref }}
          draft: false
          prerelease: false
```

#### Terraform Workflow
```yaml
name: Terraform

on:
  pull_request:
    paths:
      - 'infra/terraform/**'
  push:
    branches: [main]
    paths:
      - 'infra/terraform/**'
  workflow_dispatch:

env:
  TF_VERSION: '1.6.0'
  WORKING_DIR: './infra/terraform'

permissions:
  contents: read
  id-token: write
  pull-requests: write

jobs:
  terraform-validate:
    name: Validate Terraform
    runs-on: ubuntu-latest
    
    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Setup Terraform
        uses: hashicorp/setup-terraform@v3
        with:
          terraform_version: ${{ env.TF_VERSION }}

      - name: Terraform Format Check
        working-directory: ${{ env.WORKING_DIR }}
        run: terraform fmt -check -recursive

      - name: Terraform Init
        working-directory: ${{ env.WORKING_DIR }}/environments/dev
        run: terraform init -backend=false

      - name: Terraform Validate
        working-directory: ${{ env.WORKING_DIR }}/environments/dev
        run: terraform validate

      - name: Run tflint
        uses: terraform-linters/setup-tflint@v4
        with:
          tflint_version: latest

      - name: Run tflint
        working-directory: ${{ env.WORKING_DIR }}
        run: |
          tflint --init
          tflint --recursive

      - name: Run Checkov
        uses: bridgecrewio/checkov-action@master
        with:
          directory: ${{ env.WORKING_DIR }}
          framework: terraform
          output_format: sarif
          output_file_path: checkov-results.sarif

      - name: Upload Checkov results
        uses: github/codeql-action/upload-sarif@v3
        with:
          sarif_file: checkov-results.sarif

  terraform-plan:
    name: Terraform Plan
    runs-on: ubuntu-latest
    needs: terraform-validate
    if: github.event_name == 'pull_request'
    
    strategy:
      matrix:
        environment: [dev, test, staging]
    
    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Setup Terraform
        uses: hashicorp/setup-terraform@v3
        with:
          terraform_version: ${{ env.TF_VERSION }}

      - name: Azure Login via OIDC
        uses: azure/login@v1
        with:
          client-id: ${{ secrets.AZURE_CLIENT_ID }}
          tenant-id: ${{ secrets.AZURE_TENANT_ID }}
          subscription-id: ${{ secrets.AZURE_SUBSCRIPTION_ID }}

      - name: Terraform Init
        working-directory: ${{ env.WORKING_DIR }}/environments/${{ matrix.environment }}
        run: |
          terraform init \
            -backend-config="storage_account_name=${{ secrets.TF_STATE_STORAGE_ACCOUNT }}" \
            -backend-config="container_name=tfstate" \
            -backend-config="key=${{ matrix.environment }}.tfstate"

      - name: Terraform Plan
        working-directory: ${{ env.WORKING_DIR }}/environments/${{ matrix.environment }}
        id: plan
        run: terraform plan -no-color -out=tfplan

      - name: Comment Plan on PR
        uses: actions/github-script@v7
        with:
          script: |
            const output = `#### Terraform Plan for \`${{ matrix.environment }}\` 📖
            
            <details><summary>Show Plan</summary>
            
            \`\`\`terraform
            ${{ steps.plan.outputs.stdout }}
            \`\`\`
            
            </details>
            
            *Pusher: @${{ github.actor }}, Action: \`${{ github.event_name }}\`*`;
            
            github.rest.issues.createComment({
              issue_number: context.issue.number,
              owner: context.repo.owner,
              repo: context.repo.repo,
              body: output
            })

  terraform-apply:
    name: Terraform Apply
    runs-on: ubuntu-latest
    if: github.ref == 'refs/heads/main' && github.event_name == 'push'
    
    strategy:
      matrix:
        environment: [dev, test, staging, prod]
      max-parallel: 1  # Apply sequentially
    
    environment:
      name: ${{ matrix.environment }}
    
    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Setup Terraform
        uses: hashicorp/setup-terraform@v3
        with:
          terraform_version: ${{ env.TF_VERSION }}

      - name: Azure Login via OIDC
        uses: azure/login@v1
        with:
          client-id: ${{ secrets.AZURE_CLIENT_ID }}
          tenant-id: ${{ secrets.AZURE_TENANT_ID }}
          subscription-id: ${{ secrets.AZURE_SUBSCRIPTION_ID }}

      - name: Terraform Init
        working-directory: ${{ env.WORKING_DIR }}/environments/${{ matrix.environment }}
        run: |
          terraform init \
            -backend-config="storage_account_name=${{ secrets.TF_STATE_STORAGE_ACCOUNT }}" \
            -backend-config="container_name=tfstate" \
            -backend-config="key=${{ matrix.environment }}.tfstate"

      - name: Terraform Apply
        working-directory: ${{ env.WORKING_DIR }}/environments/${{ matrix.environment }}
        run: terraform apply -auto-approve
```

### Dockerfile Best Practices

#### Multi-Stage Build
```dockerfile
# Build stage
FROM mcr.microsoft.com/dotnet/sdk:9.0 AS build
WORKDIR /src

# Copy csproj and restore dependencies (layer caching)
COPY ["src/AISolution.Api/AISolution.Api.csproj", "src/AISolution.Api/"]
COPY ["src/AISolution.Core/AISolution.Core.csproj", "src/AISolution.Core/"]
RUN dotnet restore "src/AISolution.Api/AISolution.Api.csproj"

# Copy source code and build
COPY . .
WORKDIR "/src/src/AISolution.Api"
RUN dotnet build "AISolution.Api.csproj" -c Release -o /app/build

# Publish stage
FROM build AS publish
RUN dotnet publish "AISolution.Api.csproj" -c Release -o /app/publish /p:UseAppHost=false

# Runtime stage
FROM mcr.microsoft.com/dotnet/aspnet:9.0 AS final

# Security: Create non-root user
RUN addgroup --system --gid 1001 appuser && \
    adduser --system --uid 1001 --ingroup appuser appuser

WORKDIR /app

# Copy published app
COPY --from=publish /app/publish .

# Security: Change ownership
RUN chown -R appuser:appuser /app

# Switch to non-root user
USER appuser

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD curl -f http://localhost:8080/health || exit 1

# Expose port
EXPOSE 8080

# Set environment
ENV ASPNETCORE_URLS=http://+:8080
ENV DOTNET_RUNNING_IN_CONTAINER=true
ENV DOTNET_SYSTEM_GLOBALIZATION_INVARIANT=false

# Metadata
LABEL maintainer="platform@aevenoperation.com"
LABEL version="1.0.0"
LABEL description="AI Control Plane API"

ENTRYPOINT ["dotnet", "AISolution.Api.dll"]
```

### Environment Configuration

#### GitHub Environments Setup
```yaml
# .github/environments/dev.yml
name: dev
deployment_branch_policy:
  protected_branches: false
  custom_branch_policies: true
reviewers: []
wait_timer: 0

# .github/environments/prod.yml
name: prod
deployment_branch_policy:
  protected_branches: true
reviewers:
  - architect-team
wait_timer: 14400  # 4 hours
```

### Secret Management

#### Azure Key Vault Integration
```bash
# Fetch secrets during deployment
az keyvault secret show \
  --vault-name kv-ai-control-plane-prod-001 \
  --name api-key \
  --query value \
  --output tsv

# Set as environment variable in Container App
az containerapp update \
  --name ai-control-plane-prod \
  --resource-group rg-ai-control-plane-prod-001 \
  --set-env-vars "API_KEY=secretref:api-key"
```

#### OIDC Configuration
```bash
# Create federated credential for GitHub Actions
az ad app federated-credential create \
  --id <app-id> \
  --parameters '{
    "name": "github-actions-prod",
    "issuer": "https://token.actions.githubusercontent.com",
    "subject": "repo:aevenoperation/ai-control-plane:environment:prod",
    "audiences": ["api://AzureADTokenExchange"]
  }'
```

## Common Tasks

### 1. Create New GitHub Actions Workflow
```bash
# 1. Create workflow file
touch .github/workflows/my-workflow.yml

# 2. Define triggers, permissions, and jobs
# 3. Add security scanning steps
# 4. Add deployment steps
# 5. Test locally with act (GitHub Actions local runner)
act -j build

# 6. Commit and push
git add .github/workflows/my-workflow.yml
git commit -m "Add new CI/CD workflow"
git push
```

### 2. Deploy to New Environment
```bash
# 1. Create environment-specific Terraform config
mkdir infra/terraform/environments/new-env

# 2. Configure backend
cat > infra/terraform/environments/new-env/backend.tf <<EOF
terraform {
  backend "azurerm" {
    resource_group_name  = "rg-terraform-state"
    storage_account_name = "sttfstate001"
    container_name       = "tfstate"
    key                  = "new-env.tfstate"
  }
}
EOF

# 3. Create GitHub environment
# (Done via GitHub UI or API)

# 4. Configure OIDC credentials
# (Configure federated credentials in Azure AD)

# 5. Deploy infrastructure
cd infra/terraform/environments/new-env
terraform init
terraform plan
terraform apply

# 6. Deploy application
# (Trigger GitHub Actions workflow)
```

### 3. Rollback Deployment
```bash
# Azure Container Apps revision rollback
az containerapp revision list \
  --name ai-control-plane-prod \
  --resource-group rg-ai-control-plane-prod-001 \
  --query "[].{Name:name,CreatedTime:properties.createdTime,Active:properties.active}" \
  --output table

# Activate previous revision
az containerapp revision activate \
  --name ai-control-plane-prod \
  --resource-group rg-ai-control-plane-prod-001 \
  --revision <previous-revision-name>

# Or revert to specific image tag
az containerapp update \
  --name ai-control-plane-prod \
  --resource-group rg-ai-control-plane-prod-001 \
  --image $REGISTRY/ai-control-plane:v1.0.0
```

## Quality Standards

### Pipeline Performance Targets

| Metric | Target | Measurement |
|--------|--------|-------------|
| **Build Time** | < 5 minutes | GitHub Actions logs |
| **Test Execution** | < 3 minutes | Test reports |
| **Container Build** | < 3 minutes | Docker build logs |
| **Deployment Time** | < 2 minutes | Azure logs |
| **Total Pipeline Duration** | < 15 minutes | End-to-end workflow |

### Security Checklist

Before any deployment:
- [ ] All secrets stored in Azure Key Vault or GitHub Secrets
- [ ] OIDC authentication configured (no long-lived credentials)
- [ ] Container images scanned for vulnerabilities
- [ ] Code scanned with CodeQL and Trivy
- [ ] Dependencies scanned with Dependabot
- [ ] Infrastructure scanned with Checkov
- [ ] Non-root user configured in containers
- [ ] Security headers configured in apps
- [ ] Audit logging enabled
- [ ] Network policies configured

## Escalation Patterns

| Scenario | Escalate To | Reason |
|----------|-------------|--------|
| Terraform module design | Senior Cloud Developer | Infrastructure architecture |
| Application code issues | Platform Engineer | Code and API problems |
| Security vulnerabilities | Security Engineer | Threat analysis |
| Production incidents | SRE | Incident management |
| Pipeline architecture | Lead DevOps | Strategic decisions |

## References

### Internal Documentation
- [AI Control Plane Instructions](./ai-control-plane.instructions.md)
- [DevSecOps Agent](../agents/devsecops.md)
- [CI/CD Standards](../../docs/CICD_STANDARDS.md)

### External Resources
- [GitHub Actions Documentation](https://docs.github.com/en/actions)
- [Docker Best Practices](https://docs.docker.com/develop/dev-best-practices/)
- [Azure Container Apps](https://docs.microsoft.com/en-us/azure/container-apps/)
- [Terraform Best Practices](https://www.terraform-best-practices.com/)
- [OIDC with Azure](https://docs.github.com/en/actions/deployment/security-hardening-your-deployments/configuring-openid-connect-in-azure)

---

**Integration Note**: This instruction file extends `ai-control-plane.instructions.md` with DevOps engineering-specific guidance focused on CI/CD automation and deployment strategies.
```
