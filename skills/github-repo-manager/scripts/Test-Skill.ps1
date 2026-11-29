<#
.TITLE
    Test-Skill - github-repo-manager self test

.SYNOPSIS
    Validates the internal structure and current policies of this skill.

.DESCRIPTION
    Checks SKILL.md frontmatter, reference files, evals JSON, the parser-only CI
    template, canonical script headers, stale Pester/tests instructions, and
    leftover real personal values. Read-only; no network calls.

.TAGS
    Testing,Verification,SelfTest

.PLATFORM
    Windows

.PERMISSIONS
    None (local execution)

.AUTHOR
    Mohammad Abdelkader Omar

.VERSION
    1.0.0

.CHANGELOG
    1.0.0 (2026-11-29)
    - Initial release.

.LASTUPDATE
    2026-11-29

.EXAMPLE
    .\scripts\Test-Skill.ps1
    Prints PASS/FAIL per check and exits 1 when any check fails.

.NOTES
    - Portable: resolves the skill root from $PSScriptRoot.
#>

#Requires -Version 5.1

[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$script:Passed = 0
$script:Failed = 0

function Write-Result {
    param([string]$Check, [bool]$Ok, [string]$Detail = '')
    if ($Ok) {
        Write-Host "PASS: $Check $Detail" -ForegroundColor Green
        $script:Passed++
    } else {
        Write-Host "FAIL: $Check $Detail" -ForegroundColor Red
        $script:Failed++
    }
}

$scriptDir = if ($PSScriptRoot) { $PSScriptRoot } elseif ($PSCommandPath) { Split-Path -Parent $PSCommandPath } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
$skillRoot = Split-Path -Parent $scriptDir
Write-Host "Testing skill at: $skillRoot" -ForegroundColor Cyan

# 1. SKILL.md frontmatter
$skillMd = Join-Path $skillRoot 'SKILL.md'
if (Test-Path -LiteralPath $skillMd) {
    $raw = Get-Content -LiteralPath $skillMd -Raw -Encoding UTF8
    Write-Result 'SKILL.md exists' $true
    Write-Result 'Frontmatter name' ($raw -match '(?m)^name:\s*github-repo-manager\s*$')
    Write-Result 'Frontmatter description' ($raw -match '(?m)^description:\s*\S')
} else {
    Write-Result 'SKILL.md exists' $false
    $raw = ''
}

# 2. Reference files
$expectedRefs = @('api-recipes.md', 'checklist.md', 'history-rewrite.md', 'readme-template.md', 'profile-readme-template.md')
foreach ($ref in $expectedRefs) {
    Write-Result "Reference exists: $ref" (Test-Path -LiteralPath (Join-Path $skillRoot "references\$ref"))
}

# 3. Evals
$evalsPath = Join-Path $skillRoot 'evals\evals.json'
if (Test-Path -LiteralPath $evalsPath) {
    try {
        $evals = Get-Content -LiteralPath $evalsPath -Raw -Encoding UTF8 | ConvertFrom-Json
        Write-Result 'evals.json parses' $true
        Write-Result 'evals.json >= 5 scenarios' (@($evals.evals).Count -ge 5) "$(@($evals.evals).Count) evals"
    } catch {
        Write-Result 'evals.json parses' $false $_.Exception.Message
    }
} else {
    Write-Result 'evals.json exists' $false
}

# 4. Parser-only CI template
$ciPath = Join-Path $skillRoot 'templates\ci-parser-only.yml'
if (Test-Path -LiteralPath $ciPath) {
    $ci = Get-Content -LiteralPath $ciPath -Raw -Encoding UTF8
    Write-Result 'CI template exists' $true
    Write-Result 'CI template uses ParseFile' ($ci -match 'ParseFile')
    Write-Result 'CI template has no Pester/tests' (-not ($ci -match 'Pester|Smoke\.Tests|tests/'))
} else {
    Write-Result 'CI template exists' $false
}

# 5. Stale instructions
$allText = @()
if ($raw) { $allText += $raw }
$refFiles = @(Get-ChildItem -LiteralPath (Join-Path $skillRoot 'references') -File -Filter '*.md' -ErrorAction SilentlyContinue)
foreach ($refFile in $refFiles) { $allText += (Get-Content -LiteralPath $refFile.FullName -Raw -Encoding UTF8) }
$joined = $allText -join "`n"
Write-Result 'No stale Pester invocation' (-not ($joined -match 'Invoke-Pester'))
Write-Result 'No stale Smoke.Tests.ps1 instruction' (-not ($joined -match 'Smoke\.Tests\.ps1'))

# 6. Leftover real personal values
$privatePatterns = @('m\.abdelkader', 'abdulkadr@hotmail', 'MOMAR-PC1', 'qu\.edu\.sa')
$privateHits = @()
foreach ($pattern in $privatePatterns) { if ($joined -match $pattern) { $privateHits += $pattern } }
Write-Result 'No real personal examples' ($privateHits.Count -eq 0) ($privateHits -join ', ')

# 7. Canonical .AUTHOR in skill scripts
$scripts = @(Get-ChildItem -LiteralPath $scriptDir -File -Filter '*.ps1' -ErrorAction SilentlyContinue)
Write-Result 'At least one skill script' ($scripts.Count -gt 0)
foreach ($script in $scripts) {
    $text = Get-Content -LiteralPath $script.FullName -Raw -Encoding UTF8
    $m = [regex]::Match($text, '(?m)^\s*\.AUTHOR\s*\r?\n\s*([^\r\n]+)')
    $value = if ($m.Success) { $m.Groups[1].Value.Trim() } else { '' }
    Write-Result "Canonical .AUTHOR: $($script.Name)" ($value -eq 'Mohammad Abdelkader Omar')
}

Write-Host ''
if ($script:Failed -eq 0) {
    Write-Host ("RESULT: {0} passed, 0 failed" -f $script:Passed) -ForegroundColor Green
    exit 0
} else {
    Write-Host ("RESULT: {0} passed, {1} failed" -f $script:Passed, $script:Failed) -ForegroundColor Red
    exit 1
}
