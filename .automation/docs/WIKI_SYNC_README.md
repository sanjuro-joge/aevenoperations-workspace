# Wiki Sync Automation - README

**Version**: 1.1  
**Issue**: [#11 - Phase 4 Automation](https://github.com/aevenoperation/ai-control-plane-workspace/issues/11)  
**Requirements**: TA-AUTO-001, TA-AUTO-002

---

## Overview

The Wiki Sync automation provides a safe, configuration-driven way to synchronize documentation from the main repository to the GitHub Wiki. This implements Phase 2 (Script) and Phase 3 (Workflow) of the Wiki Sync Automation project.

**🆕 Phase 3**: GitHub Actions workflow now available for automated syncing via UI!

### Key Features

- ✅ **Configuration-Driven**: Define mappings in `wiki-sync.json`
- ✅ **Dry-Run Mode**: Preview changes before applying
- ✅ **Metadata Injection**: Automatically track source and sync date
- ✅ **Selective Sync**: Sync specific mappings only
- ✅ **Safe Operation**: Manual dispatch only, no automatic triggers
- ✅ **Error Handling**: Comprehensive validation and error messages

---

## Quick Start

### Option 1: GitHub Actions Workflow (Recommended)

**Easiest method** - no local setup required!

1. Go to **Actions** tab in GitHub
2. Select **"Wiki Sync Automation"** workflow  
3. Click **"Run workflow"**
4. Keep `dry_run = true` for preview
5. Review logs, then re-run with `dry_run = false` to apply

### Option 2: Local Script Execution

**For development and testing**

#### Prerequisites

1. **PowerShell 7+**: Script requires PowerShell Core
2. **Wiki Repository**: Clone the wiki repository locally

```bash
# Clone the wiki repository
git clone https://github.com/aevenoperation/ai-control-plane-workspace.wiki.git wiki
```

#### Basic Usage

```powershell
# Navigate to repository root
cd ai-control-plane-workspace

# Preview what would be synced (recommended first step)
.automation/scripts/Sync-Wiki.ps1 -DryRun

# Sync all enabled mappings
.automation/scripts/Sync-Wiki.ps1

# Sync specific mapping only
.automation/scripts/Sync-Wiki.ps1 -Mapping getting-started

# Use custom wiki path
.automation/scripts/Sync-Wiki.ps1 -WikiPath ../my-wiki-clone
```

---

## Configuration

### Configuration File

Location: `.automation/configs/wiki-sync.json`

```json
{
  "version": "1.0",
  "description": "Configuration for docs to wiki synchronization automation",
  "sync_metadata": {
    "inject_metadata": true,
    "metadata_template": "> **Source**: This content is mirrored from [{source_file}](../blob/main/{source_path})\n> **Last Synced**: {sync_date}\n\n",
    "update_last_reviewed": true
  },
  "mappings": [
    {
      "id": "getting-started",
      "enabled": true,
      "description": "Sync Getting Started guide to wiki",
      "source": "docs/GETTING_STARTED.md",
      "destination": "Getting-Started/Quick-Start-Guide.md",
      "type": "mirror",
      "metadata_injection": {
        "enabled": true,
        "position": "top"
      }
    }
  ],
  "exclusions": {
    "patterns": ["*.tmp", "*.bak", ".git*", "node_modules"],
    "files": [".env", "secrets.json"]
  }
}
```

### Mapping Fields

| Field | Required | Description |
|-------|----------|-------------|
| `id` | Yes | Unique identifier for the mapping |
| `enabled` | Yes | Boolean flag to enable/disable mapping |
| `description` | Yes | Human-readable description |
| `source` | Yes | Source file path (relative to repo root) |
| `destination` | Yes | Destination path in wiki |
| `type` | Yes | `mirror` or `migrate` |
| `metadata_injection.enabled` | Yes | Enable metadata injection for this mapping |
| `metadata_injection.position` | No | Where to inject metadata (default: `top`) |

---

## Script Parameters

### `-ConfigPath <string>`
**Default**: `.automation/configs/wiki-sync.json`  
**Description**: Path to configuration file

```powershell
.automation/scripts/Sync-Wiki.ps1 -ConfigPath custom-config.json
```

### `-WikiPath <string>`
**Default**: `wiki/`  
**Description**: Path to cloned wiki repository

```powershell
.automation/scripts/Sync-Wiki.ps1 -WikiPath ../ai-control-plane-workspace.wiki
```

### `-DryRun`
**Description**: Preview changes without writing files  
**Recommended**: Always run with `-DryRun` first

```powershell
# Safe preview
.automation/scripts/Sync-Wiki.ps1 -DryRun

# Apply changes
.automation/scripts/Sync-Wiki.ps1
```

### `-Mapping <string>`
**Description**: Sync only a specific mapping by ID

```powershell
.automation/scripts/Sync-Wiki.ps1 -Mapping architecture -DryRun
```

### `-Verbose`
**Description**: Show detailed output (PowerShell common parameter)

```powershell
.automation/scripts/Sync-Wiki.ps1 -Verbose
```

---

## Workflow

### GitHub Actions Workflow (Recommended)

**Phase 3** introduces automated workflow via GitHub Actions.

**Location**: `.github/workflows/wiki-sync.yml`

#### Usage

1. **Navigate to Actions tab** in GitHub repository
2. **Select "Wiki Sync Automation"** workflow
3. **Click "Run workflow"** dropdown
4. **Choose mode**:
   - ✅ `dry_run = true` (default): Preview changes only
   - ⚠️ `dry_run = false`: Apply and commit changes
5. **Review logs** in the workflow run

#### Features
- ✅ **Automatic checkout**: Both main repo and wiki repo
- ✅ **Conditional commits**: Only commits when changes exist
- ✅ **Clear logs**: Shows exactly what will be/was changed
- ✅ **Safe defaults**: Dry-run mode enabled by default
- ✅ **No manual git operations**: Workflow handles all git commands

#### Example Workflow Run

**Dry-Run Mode** (default):
```
🔍 DRY RUN MODE - Preview changes only
✓ Found 3 enabled mappings
✓ Would sync: Getting-Started/Quick-Start-Guide.md
✓ Would sync: Architecture/System-Overview.md
✓ Would sync: Operations/Runbooks/Failure-Detection.md
ℹ️  This was a preview run. No changes were made.
```

**Sync Mode** (dry_run=false):
```
📝 SYNC MODE - Applying changes to wiki
✓ Synced: Getting-Started/Quick-Start-Guide.md
✓ Synced: Architecture/System-Overview.md
✓ Synced: Operations/Runbooks/Failure-Detection.md
✓ Wiki changes committed and pushed
```

### Standard Sync Process (Manual)

For local development or testing, you can still run the script manually:

1. **Preview Changes** (Dry-Run)
   ```powershell
   .automation/scripts/Sync-Wiki.ps1 -DryRun
   ```
   Review the output to see what will be synced.

2. **Apply Changes**
   ```powershell
   .automation/scripts/Sync-Wiki.ps1
   ```
   Files are written to the wiki directory.

3. **Review and Commit**
   ```bash
   cd wiki
   git status
   git diff
   git add .
   git commit -m "docs: sync from main repository ($(date +%Y-%m-%d))"
   git push origin main
   ```

### Adding New Mappings

1. Edit `.automation/configs/wiki-sync.json`
2. Add new mapping to `mappings` array
3. Set `enabled: false` initially
4. Test with dry-run:
   ```powershell
   .automation/scripts/Sync-Wiki.ps1 -Mapping your-new-mapping -DryRun
   ```
5. Enable mapping when ready: `enabled: true`

### Disabling Mappings

Set `enabled: false` for any mapping you want to temporarily disable:

```json
{
  "id": "old-doc",
  "enabled": false,
  "description": "Temporarily disabled",
  ...
}
```

---

## Metadata Injection

### What is Metadata Injection?

The script automatically adds source tracking metadata to synced files. This helps users understand:
- Where the content came from
- When it was last synced

### Example Output

```markdown
# Getting Started with Automation

> **Source**: This content is mirrored from [docs/GETTING_STARTED.md](../blob/main/docs/GETTING_STARTED.md)
> **Last Synced**: 2026-01-05

[Original content continues here...]
```

### Customizing Metadata Template

Edit the `metadata_template` in `wiki-sync.json`:

```json
"sync_metadata": {
  "inject_metadata": true,
  "metadata_template": "> **Source**: [{source_file}](../blob/main/{source_path})\n> **Last Updated**: {sync_date}\n\n"
}
```

**Available Variables**:
- `{source_file}`: Source filename
- `{source_path}`: Full source path
- `{sync_date}`: Current date (YYYY-MM-DD)

---

## Safety Features

### Manual Dispatch Only

The script requires manual execution. There are **no automatic triggers**.

### Dry-Run Mode

Always preview changes before applying:
- Shows what files would be modified
- Displays content preview
- No files are written
- Safe to run anytime

### Error Handling

The script validates:
- ✅ Configuration file exists
- ✅ Wiki path exists (in write mode)
- ✅ Source files exist
- ✅ Mapping IDs are valid
- ✅ JSON configuration is valid

### Rollback Procedure

If you need to rollback changes:

```bash
cd wiki
git log --oneline  # Find commit before sync
git revert <commit-hash>
git push origin main
```

---

## Troubleshooting

### Issue: "Configuration file not found"

**Cause**: Invalid `-ConfigPath` or missing file  
**Solution**: 
```powershell
# Check file exists
Test-Path .automation/configs/wiki-sync.json

# Use full path
.automation/scripts/Sync-Wiki.ps1 -ConfigPath "C:\path\to\wiki-sync.json"
```

### Issue: "Wiki path not found"

**Cause**: Wiki repository not cloned  
**Solution**:
```bash
git clone https://github.com/aevenoperation/ai-control-plane-workspace.wiki.git wiki
```

### Issue: "Source file not found"

**Cause**: Source file in mapping doesn't exist  
**Solution**:
1. Check the file path in `wiki-sync.json`
2. Verify file exists in repository
3. Disable mapping if file no longer needed:
   ```json
   "enabled": false
   ```

### Issue: "Mapping not found or not enabled"

**Cause**: Mapping ID doesn't exist or is disabled  
**Solution**:
1. Check spelling of mapping ID
2. Verify mapping exists in `wiki-sync.json`
3. Set `enabled: true` if currently disabled

---

## Examples

### Example 1: Daily Documentation Sync

```powershell
# Run daily to keep wiki up-to-date
.automation/scripts/Sync-Wiki.ps1 -DryRun
# Review output
.automation/scripts/Sync-Wiki.ps1
cd wiki
git add .
git commit -m "docs: daily sync $(Get-Date -Format 'yyyy-MM-dd')"
git push
```

### Example 2: Sync Specific Section

```powershell
# Update only architecture docs
.automation/scripts/Sync-Wiki.ps1 -Mapping architecture -DryRun
.automation/scripts/Sync-Wiki.ps1 -Mapping architecture
```

### Example 3: Test New Mapping

```powershell
# Add new mapping to wiki-sync.json with enabled: false
# Test it first
.automation/scripts/Sync-Wiki.ps1 -Mapping new-doc -DryRun
# If looks good, enable it
# Edit wiki-sync.json: "enabled": true
.automation/scripts/Sync-Wiki.ps1 -Mapping new-doc
```

---

## Testing

### Test Suite

Run the comprehensive test suite:

```bash
# Create test script
cat > /tmp/test-wiki-sync.sh << 'EOF'
#!/bin/bash
cd ai-control-plane-workspace

echo "Test 1: Dry-run mode"
pwsh .automation/scripts/Sync-Wiki.ps1 -DryRun

echo "Test 2: Specific mapping"
pwsh .automation/scripts/Sync-Wiki.ps1 -Mapping architecture -DryRun

echo "Test 3: Error handling"
pwsh .automation/scripts/Sync-Wiki.ps1 -Mapping nonexistent -DryRun || echo "Expected error"

echo "All tests completed!"
EOF

chmod +x /tmp/test-wiki-sync.sh
/tmp/test-wiki-sync.sh
```

### Validation Checklist

Before deploying changes:
- [ ] Dry-run completes without errors
- [ ] All enabled mappings process successfully
- [ ] Metadata injection works correctly
- [ ] Wiki files render properly on GitHub
- [ ] No broken links in synced content
- [ ] Source files are accurate and up-to-date

---

## Best Practices

### 1. Always Use Dry-Run First
```powershell
# Good practice
.automation/scripts/Sync-Wiki.ps1 -DryRun
# Review output
.automation/scripts/Sync-Wiki.ps1

# Bad practice (skip preview)
.automation/scripts/Sync-Wiki.ps1  # ❌ No preview
```

### 2. Review Changes Before Pushing
```bash
cd wiki
git diff  # Review all changes
git add .
git commit -m "descriptive message"
git push
```

### 3. Keep Configuration Organized
- Comment disabled mappings
- Use descriptive IDs
- Group related mappings
- Document why mappings are disabled

### 4. Test New Mappings Individually
```powershell
# Test one at a time
.automation/scripts/Sync-Wiki.ps1 -Mapping new-mapping -DryRun
```

### 5. Regular Maintenance
- Review and update mappings quarterly
- Remove obsolete mappings
- Verify source files still exist
- Test sync process regularly

---

## Related Documentation

- **Parent Issue**: [#11 - Phase 4 Automation](https://github.com/aevenoperation/ai-control-plane-workspace/issues/11)
- **Requirements**: [WIKI-REQUIREMENTS.md](../../docs/requirements/WIKI-REQUIREMENTS.md)
- **Migration Plan**: [MIGRATION-PLAN.md](../../docs/wiki-planning/MIGRATION-PLAN.md)
- **Contributing Guide**: [WIKI_CONTRIBUTING.md](../../WIKI_CONTRIBUTING.md)
- **Automation Guide**: [AUTOMATION_GUIDE.md](../AUTOMATION_GUIDE.md)

---

## Support

### Questions?
- Review this README
- Check [AUTOMATION_GUIDE.md](../AUTOMATION_GUIDE.md)
- Ask in #documentation Slack channel

### Report Issues
Create an issue with:
- Script version (check file header)
- Command used
- Error message (full output)
- Expected vs. actual behavior

---

**Version**: 1.0  
**Last Updated**: 2026-01-05  
**Maintained By**: @platform-team
