<#
.TITLE
    Test-Delivery - One-shot delivery verifier

.SYNOPSIS
    Runs parser check, compliance gate, and optional PS 5.1 smoke test in a single call.

.DESCRIPTION
    Speed path for delivering tools: replaces three chained verification commands.
    Stage 1 parses the target with the PowerShell language parser (0 errors required).
    Stage 2 invokes scripts/Test-ToolCompliance.ps1 in a clean subprocess so
    execution policy can never block it (zero FAIL lines required).
    Stage 3 (-SmokeTest) executes the tool under Windows PowerShell 5.1 with
    -WhatIf to catch pwsh-only syntax such as standalone [HelpMessage()]
    attributes, ternaries, and ?? operators that crash 5.1 at runtime.

.TAGS
    Verification,QualityGate,Delivery

.PLATFORM
    Windows

.PERMISSIONS
    Standard user (no elevation required)

.AUTHOR
    Mohammad Abdelkader Omar

.VERSION
    1.3.0

.CHANGELOG
    1.3.0 (2026-11-29)
    - -ExpectedExitCodes lets OUT-DETECT Win32 detectors pass the smoke test with
      exit 0 (detected) or 1 (not detected). Auto-detected from .TAGS when omitted.
    1.2.0 (2026-11-22)
    - Smoke test now requires exit 0, uses a 60s timeout, and never dot-sources
      the target. GUI tools are skipped (they cannot run headless). -WhatIf is
      passed only when the script declares SupportsShouldProcess.
    - Subprocess gates now always use Windows PowerShell 5.1, matching the
      "PS 5.1" claim in the stage names.
    1.1.0 (2026-08-25)
    - New Stage 2b: README template-fidelity gate via scripts/Test-ReadmeFidelity.ps1
      when -ReadmePath is provided. Created after a delivered GUI README drifted
      from its variant template with no automated check to catch it.
    1.0.0 (2026-08-23)
    - Initial release: created after a delivered CLI tool passed pwsh checks but
      crashed PS 5.1 on a standalone [HelpMessage()] attribute; consolidates the
      delivery loop into one command.

.LASTUPDATE
    2026-11-29

.EXAMPLE
    .\Test-Delivery.ps1 -ScriptPath C:\Tools\Disable-IPv6.ps1 -ReadmePath C:\Tools\docs\README.md -SmokeTest
    Full delivery gate: parser, compliance + README contract, and a PS 5.1 WhatIf run.

.NOTES
    - Exit codes: 0 = all stages passed, 1 = any stage failed.
    - Smoke test requires exit 0 by default. OUT-DETECT Win32 detectors accept
      0 (detected) and 1 (not detected), auto-detected from .TAGS. GUI tools are
      skipped because they cannot run headless.
    - Strictly read-only apart from the target tool's own WhatIf-safe execution.
#>

#Requires -Version 5.1

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, HelpMessage = 'Path to the generated tool .ps1')]
    [string]$ScriptPath,

    [Parameter(Mandatory = $false, HelpMessage = 'Optional README path for the compliance contract')]
    [string]$ReadmePath,

    [Parameter(Mandatory = $false, HelpMessage = 'Exit codes accepted by the smoke test; default 0, auto-detected as 0,1 for Win32 detection')]
    [int[]]$ExpectedExitCodes = @(0),

    [Parameter(Mandatory = $false, HelpMessage = 'Run the tool under Windows PowerShell 5.1 with -WhatIf')]
    [switch]$SmokeTest
)

$ErrorActionPreference = 'Stop'
$script:Failures = 0

function Write-Stage {
    param([string]$Text)
    Write-Host ""
    Write-Host ("=== {0} ===" -f $Text) -ForegroundColor White
}

function Add-Failure {
    param([string]$Text)
    Write-Host ("  [FAIL] {0}" -f $Text) -ForegroundColor Red
    $script:Failures++
}

if (-not (Test-Path -LiteralPath $ScriptPath)) {
    Add-Failure "Script not found: $ScriptPath"
    exit 1
}

# --- Stage 1: parser ---------------------------------------------------------

Write-Stage "Parser: $(Split-Path $ScriptPath -Leaf)"
$parseErrors = $null
$null = [System.Management.Automation.Language.Parser]::ParseFile($ScriptPath, [ref]$null, [ref]$parseErrors)
if ($parseErrors -and $parseErrors.Count -gt 0) {
    foreach ($parseError in $parseErrors) {
        Add-Failure ("Line {0}: {1}" -f $parseError.Extent.StartLineNumber, $parseError.Message)
    }
}
else {
    Write-Host "  [PASS] 0 parse errors" -ForegroundColor Green
}

# --- Stage 2: compliance gate (subprocess defeats execution policy blocks) ---

Write-Stage "Compliance gate"
# Always use Windows PowerShell 5.1 for the gates so the stage names are true
# even when Test-Delivery itself is launched from pwsh 7.
$ps51 = Join-Path $env:WINDIR 'System32\WindowsPowerShell\v1.0\powershell.exe'
$hostExecutable = if (Test-Path -LiteralPath $ps51) { $ps51 } else { 'powershell.exe' }
$gateArguments = @(
    '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File',
    (Join-Path $PSScriptRoot 'Test-ToolCompliance.ps1'),
    '-ToolPath', $ScriptPath
)
if ($ReadmePath) { $gateArguments += @('-ReadmePath', $ReadmePath) }
& $hostExecutable @gateArguments
if ($LASTEXITCODE -ne 0) { $script:Failures++ }

# --- Stage 2b: README template-fidelity gate ---------------------------------

if ($ReadmePath -and (Test-Path -LiteralPath $ReadmePath)) {
    Write-Stage "README fidelity gate"
    $fidelityArguments = @(
        '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File',
        (Join-Path $PSScriptRoot 'Test-ReadmeFidelity.ps1'),
        '-ReadmePath', $ReadmePath
    )
    & $hostExecutable @fidelityArguments
    if ($LASTEXITCODE -ne 0) { $script:Failures++ }
}

# --- Stage 3: PS 5.1 smoke test ----------------------------------------------

if ($SmokeTest) {
    Write-Stage "PS 5.1 smoke test"
    $toolText = Get-Content -LiteralPath $ScriptPath -Raw -Encoding UTF8
    $tagsMatch = [regex]::Match($toolText, '(?s)<#.*?\.TAGS\s*\r?\n\s*([^\r\n]+)')
    $tagLine = if ($tagsMatch.Success) { $tagsMatch.Groups[1].Value } else { '' }
    if (-not $PSBoundParameters.ContainsKey('ExpectedExitCodes') -and
        $tagLine -match '\bWin32\b' -and $tagLine -match '\bDetection\b') {
        $ExpectedExitCodes = @(0, 1)
        Write-Host "  [INFO] Win32 detection: accepting exit 0 (detected) and 1 (not detected)" -ForegroundColor Cyan
    }
    $isGuiTool = ($toolText -match 'XamlReader|System\.Windows\.Markup') -and ($toolText -match 'ShowDialog\s*\(')
    if ($isGuiTool) {
        Write-Host "  [SKIP] GUI tool - a window cannot be shown in a headless smoke test" -ForegroundColor DarkGray
    }
    else {
        # -WhatIf is only valid when the tool opted into ShouldProcess. Passing it
        # unconditionally used to produce a parameter error with exit 1 that the
        # old gate counted as a PASS.
        $whatIfSwitch = if ($toolText -match 'SupportsShouldProcess') { ' -WhatIf' } else { '' }
        $resolvedTool = (Resolve-Path -LiteralPath $ScriptPath).Path
        $tmp = [System.IO.Path]::GetTempPath()
        $stdout = Join-Path $tmp ("delivery-smoke-{0}.out" -f [guid]::NewGuid())
        $stderr = Join-Path $tmp ("delivery-smoke-{0}.err" -f [guid]::NewGuid())
        $argString = '-NoProfile -ExecutionPolicy Bypass -File "{0}"{1}' -f $resolvedTool, $whatIfSwitch
        try {
            $proc = Start-Process -FilePath $hostExecutable -ArgumentList $argString -PassThru -RedirectStandardOutput $stdout -RedirectStandardError $stderr
            if (-not $proc.WaitForExit(60000)) {
                $null = $proc.Kill()
                Add-Failure "PS 5.1 smoke test timed out after 60s"
            }
            else {
                foreach ($line in @(Get-Content -LiteralPath $stdout -ErrorAction SilentlyContinue | Select-Object -Last 4)) { Write-Host ("  | {0}" -f $line) -ForegroundColor DarkGray }
                foreach ($line in @(Get-Content -LiteralPath $stderr -ErrorAction SilentlyContinue | Select-Object -Last 4)) { Write-Host ("  | {0}" -f $line) -ForegroundColor DarkGray }
                if ($proc.ExitCode -notin $ExpectedExitCodes) {
                    Add-Failure "PS 5.1 exited with $($proc.ExitCode) - expected one of $($ExpectedExitCodes -join ',')"
                }
                else {
                    Write-Host "  [PASS] PS 5.1 ran to completion (exit $($proc.ExitCode))" -ForegroundColor Green
                }
            }
        }
        finally {
            foreach ($p in @($stdout, $stderr)) {
                if (Test-Path -LiteralPath $p) { Remove-Item -LiteralPath $p -Force -ErrorAction SilentlyContinue }
            }
        }
    }
}

Write-Host ""
if ($script:Failures -eq 0) {
    Write-Host "RESULT: DELIVERY OK" -ForegroundColor Green
    exit 0
}
Write-Host ("RESULT: DELIVERY BLOCKED - {0} failure(s)" -f $script:Failures) -ForegroundColor Red
exit 1
