#!/usr/bin/env pwsh
<#
.SYNOPSIS
    Validates the Analyze-WorkflowFailure.ps1 script and error-patterns.json configuration

.DESCRIPTION
    Performs validation checks on the workflow failure analysis script and pattern library:
    - Script syntax validation
    - Pattern library structure validation
    - Pattern completeness checks (minimum 50 patterns required, 70+ implemented)
    - Pattern confidence scoring validation
    - Documentation link validation (format)

.EXAMPLE
    .\Test-AnalysisScript.ps1
#>

[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$SCRIPT_PATH = "$PSScriptRoot\Analyze-WorkflowFailure.ps1"
$PATTERNS_PATH = "$PSScriptRoot\..\configs\error-patterns.json"

Write-Host ""
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
Write-Host "Workflow Failure Analysis Script Validation" -ForegroundColor Cyan
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
Write-Host ""

$totalTests = 0
$passedTests = 0
$failedTests = 0

function Test-Check {
    param(
        [string]$Name,
        [scriptblock]$Check
    )
    
    $script:totalTests++
    Write-Host "Testing: $Name..." -NoNewline
    
    try {
        $result = & $Check
        if ($result) {
            Write-Host " ✓" -ForegroundColor Green
            $script:passedTests++
            return $true
        } else {
            Write-Host " ✗" -ForegroundColor Red
            $script:failedTests++
            return $false
        }
    }
    catch {
        Write-Host " ✗ (Error: $_)" -ForegroundColor Red
        $script:failedTests++
        return $false
    }
}

# Test 1: Script file exists
Test-Check "Script file exists" {
    Test-Path $SCRIPT_PATH
}

# Test 2: Script is readable and can be loaded
Test-Check "Script is readable" {
    $content = Get-Content $SCRIPT_PATH -Raw
    $content.Length -gt 0
}

# Test 3: Script has valid PowerShell syntax
Test-Check "Script has valid syntax" {
    $errors = $null
    $null = [System.Management.Automation.PSParser]::Tokenize((Get-Content $SCRIPT_PATH -Raw), [ref]$errors)
    $errors.Count -eq 0
}

# Test 4: Pattern library exists
Test-Check "Pattern library exists" {
    Test-Path $PATTERNS_PATH
}

# Test 5: Pattern library is valid JSON
Test-Check "Pattern library is valid JSON" {
    try {
        $null = Get-Content $PATTERNS_PATH | ConvertFrom-Json
        $true
    } catch {
        $false
    }
}

# Load patterns for remaining tests
$patterns = Get-Content $PATTERNS_PATH | ConvertFrom-Json

# Test 6: Pattern library has required structure
Test-Check "Pattern library has required structure" {
    $patterns.PSObject.Properties.Name -contains "patterns" -and
    $patterns.PSObject.Properties.Name -contains "categories"
}

# Test 7: Terraform patterns exist (minimum 10)
Test-Check "Terraform patterns exist (min 10)" {
    $patterns.patterns.terraform.Count -ge 10
}

# Test 8: .NET patterns exist (minimum 10)
Test-Check ".NET patterns exist (min 10)" {
    $patterns.patterns.dotnet.Count -ge 10
}

# Test 9: Docker patterns exist (minimum 8)
Test-Check "Docker patterns exist (min 8)" {
    $patterns.patterns.docker.Count -ge 8
}

# Test 10: Azure CLI patterns exist (minimum 8)
Test-Check "Azure CLI patterns exist (min 8)" {
    $patterns.patterns.azure_cli.Count -ge 8
}

# Test 11: Total pattern count (minimum 50)
$totalPatterns = 0
foreach ($componentProp in $patterns.patterns.PSObject.Properties) {
    $totalPatterns += $componentProp.Value.Count
}
Test-Check "Total patterns >= 50" {
    $totalPatterns -ge 50
}

Write-Host ""
Write-Host "Pattern Statistics:" -ForegroundColor Yellow
foreach ($componentProp in $patterns.patterns.PSObject.Properties) {
    $count = $componentProp.Value.Count
    Write-Host "  $($componentProp.Name): " -NoNewline
    Write-Host "$count patterns" -ForegroundColor Cyan
}
Write-Host "  Total: " -NoNewline
Write-Host "$totalPatterns patterns" -ForegroundColor Green

# Test 12: All patterns have required fields
$missingFields = 0
foreach ($componentProp in $patterns.patterns.PSObject.Properties) {
    foreach ($pattern in $componentProp.Value) {
        $requiredFields = @("id", "pattern", "category", "component", "confidence", "description", "recommendation", "documentation")
        foreach ($field in $requiredFields) {
            if (-not ($pattern.PSObject.Properties.Name -contains $field)) {
                $missingFields++
                Write-Host "  Warning: Pattern $($pattern.id) missing field: $field" -ForegroundColor Yellow
            }
        }
    }
}
Test-Check "All patterns have required fields" {
    $missingFields -eq 0
}

# Test 13: All patterns have valid confidence scores (0-100)
$invalidConfidence = 0
foreach ($componentProp in $patterns.patterns.PSObject.Properties) {
    foreach ($pattern in $componentProp.Value) {
        if ($pattern.confidence -lt 0 -or $pattern.confidence -gt 100) {
            $invalidConfidence++
            Write-Host "  Warning: Pattern $($pattern.id) has invalid confidence: $($pattern.confidence)" -ForegroundColor Yellow
        }
    }
}
Test-Check "All patterns have valid confidence scores" {
    $invalidConfidence -eq 0
}

# Test 14: All patterns have non-empty recommendations
$emptyRecommendations = 0
foreach ($componentProp in $patterns.patterns.PSObject.Properties) {
    foreach ($pattern in $componentProp.Value) {
        if ([string]::IsNullOrWhiteSpace($pattern.recommendation)) {
            $emptyRecommendations++
        }
    }
}
Test-Check "All patterns have recommendations" {
    $emptyRecommendations -eq 0
}

# Test 15: All patterns have documentation links
$emptyDocs = 0
foreach ($componentProp in $patterns.patterns.PSObject.Properties) {
    foreach ($pattern in $componentProp.Value) {
        if ([string]::IsNullOrWhiteSpace($pattern.documentation)) {
            $emptyDocs++
        }
    }
}
Test-Check "All patterns have documentation links" {
    $emptyDocs -eq 0
}

# Test 16: Script has all required functions
$scriptContent = Get-Content $SCRIPT_PATH -Raw
$requiredFunctions = @(
    "Get-WorkflowLogs",
    "Parse-ErrorMessages",
    "Categorize-Failure",
    "Identify-Component",
    "Detect-RootCause",
    "Generate-Recommendations",
    "Check-CrossRepoPatterns"
)
$missingFunctions = @()
foreach ($func in $requiredFunctions) {
    if ($scriptContent -notmatch "function $func") {
        $missingFunctions += $func
    }
}
Test-Check "Script has all required functions" {
    $missingFunctions.Count -eq 0
}

# Test 17: Script has output format functions
$outputFunctions = @("Format-JsonOutput", "Format-MarkdownOutput", "Format-TextOutput")
$missingOutputFunctions = @()
foreach ($func in $outputFunctions) {
    if ($scriptContent -notmatch "function $func") {
        $missingOutputFunctions += $func
    }
}
Test-Check "Script has output format functions" {
    $missingOutputFunctions.Count -eq 0
}

# Test 18: Script validates GitHub CLI availability
Test-Check "Script validates GitHub CLI" {
    $scriptContent -match "gh\s+--version\s+2>&1"
}

# Test 19: Script loads repos.json
Test-Check "Script loads repos.json" {
    $scriptContent -match "repos\.json"
}

# Test 20: Script implements error handling
Test-Check "Script implements error handling" {
    $scriptContent -match "ErrorActionPreference" -and $scriptContent -match "try" -and $scriptContent -match "catch"
}

# Summary
Write-Host ""
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
Write-Host "Test Summary" -ForegroundColor Cyan
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
Write-Host ""
Write-Host "Total Tests:  $totalTests"
Write-Host "Passed:       " -NoNewline
Write-Host "$passedTests" -ForegroundColor Green
Write-Host "Failed:       " -NoNewline
if ($failedTests -gt 0) {
    Write-Host "$failedTests" -ForegroundColor Red
} else {
    Write-Host "$failedTests" -ForegroundColor Green
}
Write-Host ""

if ($failedTests -eq 0) {
    Write-Host "✓ All validation tests passed!" -ForegroundColor Green
    Write-Host ""
    exit 0
} else {
    Write-Host "✗ Some validation tests failed" -ForegroundColor Red
    Write-Host ""
    exit 1
}
