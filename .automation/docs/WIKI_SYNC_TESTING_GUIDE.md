# Wiki Sync Workflow - Testing Guide

**Phase**: 3 (Workflow)  
**Issue**: aevenoperation/ai-control-plane-workspace#11  
**Workflow File**: `.github/workflows/wiki-sync.yml`

---

## Overview

This guide explains how to test the Wiki Sync Automation GitHub Actions workflow after it's merged to the main branch.

## Prerequisites

- Workflow file must be merged to `main` branch (workflows only run from default branch)
- User must have write access to the repository
- Wiki repository must exist at: `https://github.com/aevenoperation/ai-control-plane-workspace.wiki`

---

## Testing Procedure

### Step 1: Navigate to Actions Tab

1. Open repository: https://github.com/aevenoperation/ai-control-plane-workspace
2. Click on **"Actions"** tab at the top
3. Look for **"Wiki Sync Automation"** in the workflows list (left sidebar)

### Step 2: Run Dry-Run Test (Recommended First)

1. Click on **"Wiki Sync Automation"** workflow
2. Click **"Run workflow"** dropdown button (right side)
3. Verify settings:
   - **Branch**: `main` (should be selected by default)
   - **dry_run**: `true` ✅ (checked - this is the safe default)
4. Click green **"Run workflow"** button
5. Wait for workflow to appear in the list (refresh if needed)
6. Click on the workflow run to view details

### Step 3: Review Dry-Run Output

The workflow run should show:

```
✓ Checkout main repository
✓ Checkout wiki repository
✓ Set up Git configuration
✓ Set up PowerShell
✓ Run wiki sync (dry-run mode)
✓ Summary
```

**Expected Log Output** (in "Run wiki sync (dry-run mode)" step):
```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
DRY RUN MODE - Preview changes only
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Configuration: .automation/configs/wiki-sync.json
Wiki Path: wiki/
⚠ DRY RUN MODE - No files will be modified

Loading configuration...
✓ Configuration loaded (version 1.0)

Processing Mappings:
[getting-started] Sync Getting Started guide to wiki
  ✓ Source file found
  [DRY RUN] Would write to: wiki/Getting-Started/Quick-Start-Guide.md
  [DRY RUN] Content size: 8581 characters

[architecture] Sync Architecture overview to wiki
  ✓ Source file found
  [DRY RUN] Would write to: wiki/Architecture/System-Overview.md
  [DRY RUN] Content size: 6940 characters

[failure-detection] Sync Failure Detection runbook to wiki
  ✓ Source file found
  [DRY RUN] Would write to: wiki/Operations/Runbooks/Failure-Detection.md
  [DRY RUN] Content size: 997 characters

Summary:
  Total mappings processed: 3
  Successfully synced: 3

This was a dry run. Re-run without -DryRun to apply changes.
```

### Step 4: Verify Acceptance Criteria

From the issue requirements, verify:

- [x] **Workflow file exists**: `.github/workflows/wiki-sync.yml` ✅
- [x] **workflow_dispatch trigger**: Present with `dry_run` boolean input ✅
- [x] **Checkout steps**: Both repo and wiki are checked out ✅
- [x] **Script execution**: Calls `Sync-Wiki.ps1` with correct parameters ✅
- [x] **Permissions**: Only `contents: write` ✅
- [x] **Dry-run completes**: Should show preview without errors ✅
- [x] **Clear logs**: Shows what would be changed ✅

### Step 5: Test Actual Sync (Optional)

⚠️ **Warning**: This will modify the wiki repository!

Only proceed if:
- Dry-run test passed successfully
- You've reviewed the preview output
- You're ready to commit changes to wiki

**Steps**:
1. Click **"Run workflow"** again
2. **Uncheck** the `dry_run` checkbox (set to `false`)
3. Click green **"Run workflow"** button
4. Monitor the workflow run

**Expected Additional Steps** (when dry_run=false):
```
✓ Run wiki sync (actual mode)
✓ Check for wiki changes
✓ Commit and push wiki changes  # Only if changes exist
✓ Summary
```

**Expected Summary Output**:
```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Wiki Sync Summary
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  Mode: SYNC
  Status: success
  Triggered by: @username

  ✓ Wiki changes committed and pushed
```

### Step 6: Verify Wiki Updates

After successful sync (dry_run=false):

1. Navigate to: https://github.com/aevenoperation/ai-control-plane-workspace/wiki
2. Check that pages were updated:
   - **Getting-Started/Quick-Start-Guide.md**
   - **Architecture/System-Overview.md**
   - **Operations/Runbooks/Failure-Detection.md**
3. Verify each page shows the sync metadata:
   ```markdown
   > **Source**: This content is mirrored from [docs/GETTING_STARTED.md](../blob/main/docs/GETTING_STARTED.md)
   > **Last Synced**: 2026-01-05
   ```
4. Verify content is accurate and properly formatted

---

## Troubleshooting

### Issue: "Workflow not found"

**Cause**: Workflow file not on main branch yet  
**Solution**: Merge PR first, then test

### Issue: "Run workflow button grayed out"

**Cause**: Insufficient permissions  
**Solution**: Need write access to repository

### Issue: "Workflow failed - wiki not found"

**Cause**: Wiki repository doesn't exist or isn't accessible  
**Solution**: 
1. Verify wiki exists: https://github.com/aevenoperation/ai-control-plane-workspace/wiki
2. Check repository settings - wiki must be enabled

### Issue: "Permission denied when pushing to wiki"

**Cause**: GitHub Actions token doesn't have wiki access  
**Solution**: 
- Verify workflow has `contents: write` permission ✅
- Check repository settings: Settings → Actions → General → Workflow permissions
- Should be set to "Read and write permissions"

### Issue: "Script not found"

**Cause**: Incorrect path to Sync-Wiki.ps1  
**Solution**: Verify path in workflow matches: `.automation/scripts/Sync-Wiki.ps1`

### Issue: "Run failed – investigating a specific run ID"

**Context**: Historical failures (for example, run `20720290160`) are easier to triage when you can quickly locate the exact workflow run and correlate it with logs and configuration at that point in time.  
**Solution**: 
- Use the **Summary** step output, which now prints a direct `Run URL` for each execution.  
- When creating a bug (like issue #31), always include this run URL in the description.  
- Cross-check the run’s configuration (`wiki-sync.yml`, `Sync-Wiki.ps1`, `wiki-sync.json`) with the versions in the corresponding commit to understand any drift.

---

## Success Criteria

✅ **Workflow passes syntax validation**: No YAML errors  
✅ **Dry-run completes successfully**: Shows preview of changes  
✅ **Logs are clear**: Easy to see what will be changed  
✅ **Conditional logic works**: Dry-run doesn't commit, sync mode does commit  
✅ **Wiki is updated**: Changes appear in wiki (when dry_run=false)  
✅ **Proper commit message**: Includes workflow run link and trigger info

---

## Next Steps After Testing

1. ✅ Verify all acceptance criteria met
2. Document any issues found
3. Update workflow if needed
4. Mark issue as complete
5. Consider adding scheduled trigger in Phase 4

---

## Related Files

- **Workflow**: `.github/workflows/wiki-sync.yml`
- **Script**: `.automation/scripts/Sync-Wiki.ps1`
- **Config**: `.automation/configs/wiki-sync.json`
- **Documentation**: `.automation/docs/WIKI_SYNC_README.md`

---

**Version**: 1.0  
**Date**: 2026-01-05  
**Phase**: 3 (Workflow)
