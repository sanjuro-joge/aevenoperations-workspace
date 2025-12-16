# Repository Quick Reference

## 🎯 Which Repository Should I Use?

### I want to...

| Task | Repository | Path |
|------|-----------|------|
| Deploy VM infrastructure | `vmpatching` | `cd vmpatching` |
| Modify Terraform/Bicep | `vmpatching` | `cd vmpatching` |
| Update CI/CD workflows | `vmpatching` | `cd vmpatching` |
| Work on SAP automation | `vmpatching` | `cd vmpatching` |
| **Architecture documentation** | **`ai-control-plane`** | **`cd ai-control-plane`** |
| **Control plane presentations** | **`ai-control-plane`** | **`cd ai-control-plane`** |
| **Governance diagrams** | **`ai-control-plane`** | **`cd ai-control-plane`** |
| Build documentation API | `control-plane-docs-service` | `cd control-plane-docs-service` |
| Fix PDF/DOCX conversion | `control-plane-docs-service` | `cd control-plane-docs-service` |
| Update microservice Docker | `control-plane-docs-service` | `cd control-plane-docs-service` |

## 📦 Repository Profiles

### vmpatching
```yaml
Color:    🔵 Blue
Type:     Operations & Infrastructure
Focus:    VM patching, SAP automation, Infrastructure as Code
Teams:    Operations, Infrastructure, SAP
Stack:    Terraform, Bicep, PowerShell, GitHub Actions
```

### ai-control-plane
```yaml
Color:    🟡 Yellow
Type:     Documentation & Architecture
Focus:    AI Control Plane architecture, governance, presentations
Teams:    Solution Architects, Management
Stack:    Markdown, Mermaid, Documentation
```

### control-plane-docs-service
```yaml
Color:    🟢 Green
Type:     Microservice
Focus:    Document conversion, API service, Mermaid rendering
Teams:    Platform Engineering, DevOps
Stack:    Python, FastAPI, Docker, Kubernetes
```

## 🚀 Quick Commands

### Check Current Repository
```powershell
# Method 1: Read repo info
Get-Content .repo-info.json | ConvertFrom-Json

# Method 2: Validation script
..\scripts\Confirm-Repository.ps1

# Method 3: Git remote
git remote get-url origin
```

### Navigate Between Repositories
```powershell
# From any repo
cd ..\vmpatching                   # Blue - Operations
cd ..\ai-control-plane              # Yellow - Architecture
cd ..\control-plane-docs-service    # Green - Microservice

# From aevenoperation root
cd vmpatching
cd ai-control-plane
cd control-plane-docs-service
```

### Open All in VS Code
```powershell
# From aevenoperation directory
code ai-control-plane.code-workspace
```

## 🔍 Identifying Your Current Repository

### Terminal Indicators
After installing hooks and prompt:
```
[ai-control-plane @ main] PS C:\...\ai-control-plane>
                ↑               ↑
            Repo Name      Git Branch
```

### README Badges
Look for the colored badge at the top of README.md:
- 🟡 Yellow badge = ai-control-plane
- 🔵 Blue badge = vmpatching  
- 🟢 Green badge = control-plane-docs-service

### Directory Structure Clues
```
vmpatching/
├── infra/terraform/     ← Terraform files? You're in vmpatching
├── .github/workflows/   ← Many workflows? You're in vmpatching

ai-control-plane/
├── docs/presentations/  ← Presentations? You're in ai-control-plane
├── docs/diagrams/       ← Diagram files? You're in ai-control-plane

control-plane-docs-service/
├── src/api/            ← FastAPI? You're in docs-service
├── src/cli/            ← Click CLI? You're in docs-service
├── docker-compose.yml  ← Microservice setup? You're in docs-service
```

## ⚠️ Common Mistakes

| Mistake | Solution |
|---------|----------|
| Committing to wrong repo | Install Git hooks - shows repo name before commit |
| Editing wrong README | Check badge color at top of file |
| Running wrong scripts | Use `..\scripts\Confirm-Repository.ps1` first |
| Lost in directory structure | Enable repository-aware prompt |
| Unclear which branch | Git hooks show branch on checkout |

## 🛠️ Setup Your Environment

### One-Time Setup (Recommended)
```powershell
# From aevenoperation directory
cd scripts

# Install Git hooks (shows repo context on commits/checkouts)
.\Install-GitHooks.ps1

# Optional: Add to PowerShell profile for colored prompts
# Add this line to $PROFILE:
# . C:\Users\joge\source\repos\aevenoperation\scripts\Set-RepoPrompt.ps1
```

### Daily Usage
```powershell
# Before starting work
..\scripts\Confirm-Repository.ps1 -ExpectedRepo "ai-control-plane"

# Or just check where you are
..\scripts\Confirm-Repository.ps1
```

## 📞 Need Help?

**Still unsure which repository to use?**
1. Read the task description carefully
2. Check the table at the top of this document
3. Use `Confirm-Repository.ps1` to verify
4. Ask your team lead if still uncertain

**Repository not behaving as expected?**
1. Check `.repo-info.json` exists
2. Verify Git remote: `git remote get-url origin`
3. Confirm branch: `git branch --show-current`
