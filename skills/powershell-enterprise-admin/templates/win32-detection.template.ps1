<#
.TITLE
    Detection - [App Name] [Version]

.SYNOPSIS
    Detects the installed [App Name] [Version] Win32 application.

.DESCRIPTION
    Win32 app custom detection script uploaded through Intune > Apps > Windows apps
    (Win32) > Properties > Detection rules. Reads only file and registry metadata;
    NEVER modifies the system and NEVER launches the application.

    Win32 detection contract:
    Exit 0 = detected (the app is installed at the required version or newer)
    Exit 1 = not detected (missing, older, or unreadable - Intune installs the app)

    There is NO exit 2 and there is no remediation pair: those belong to Intune
    Proactive Remediations, not to Win32 app detection.

.TAGS
    Detection,Win32,[App]

.PLATFORM
    Windows

.MINROLE
    Intune Service Administrator

.PERMISSIONS
    None (local SYSTEM context) - reads [app] version metadata only

.AUTHOR
    Mohammad Abdelkader Omar

.VERSION
    1.0.0

.CHANGELOG
    1.0.0 ([YYYY-MM-DD])
    - Initial Win32 app detection release.

.LASTUPDATE
    [YYYY-MM-DD]

.EXAMPLE
    .\Win32Detection-[App].ps1
    Returns exit 0 when [App Name] is detected at the required version.

.EXAMPLE
    .\Win32Detection-[App].ps1
    Returns exit 1 with a reason when the app is missing, older, or unreadable.

.NOTES
    - Runs in SYSTEM context as a Win32 app custom detection script.
    - Keep "Run script as 32-bit process on 64-bit clients" set to No; registry
      views are opened explicitly when architecture matters.
    - Logs: <SystemDrive>\IntuneLogs\[SolutionName]\[SolutionName]-Detection.txt
#>

#Requires -Version 5.1

[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'

# ============================================================================
# CONFIGURATION - customize these values, keep the rest of the scaffold intact
# ============================================================================

$SolutionName   = '[SolutionName]'
$ScriptMode     = 'Detection'
# Version can be [version]'26.06.00.0' or a token such as '8u513' or '8.9.9'.
$RequiredVersion = [version]'[0.0.0.0]'
$RegistryView   = [Microsoft.Win32.RegistryView]::Registry64
$UninstallKeys  = @(
    'SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\[App]'
)
$AppPaths       = @(
    'C:\Program Files\[App]\[app].exe'
)
# NOTE: $script:SystemDrive / $script:LogRoot / $script:LogFile / $script:LogReady are
# initialized by the inlined canonical logging block below. Do not redeclare them here.

# ============================================================================
# LOGGING BLOCK (canonical: scripts/Write-Log.ps1, copied verbatim so this
# individually deployed detection script stays self-contained)
# ============================================================================

# --- Logging (CLI Configuration) --------------------------------------------
$script:SystemDrive = if ($env:SystemDrive) { $env:SystemDrive.TrimEnd('\') } else {
    [System.IO.Path]::GetPathRoot($env:SystemRoot).TrimEnd('\')
}
$script:LogRoot  = $null
$script:LogFile  = $null
$script:LogReady = $false

function Initialize-Log {
    [CmdletBinding()]
    param(
        [string]$SolutionName = 'EnterpriseAdminTool',
        [string]$ScriptMode = 'run',
        [ValidateSet('Intune', 'General')]
        [string]$Type = 'General'
    )

    try {
        if ($Type -eq 'Intune') {
            $script:LogRoot = Join-Path $script:SystemDrive "IntuneLogs\$SolutionName"
            $script:LogFile = Join-Path $script:LogRoot "$SolutionName-$ScriptMode.txt"
        } else {
            $script:LogRoot = Join-Path $env:ProgramData "$SolutionName\Logs"
            $script:LogFile = Join-Path $script:LogRoot "$SolutionName`_$(Get-Date -Format 'yyyyMMdd_HHmmss').log"
        }

        if (-not (Test-Path -LiteralPath $script:LogRoot)) {
            $null = [System.IO.Directory]::CreateDirectory($script:LogRoot)
        }
        if (-not (Test-Path -LiteralPath $script:LogFile)) {
            $null = [System.IO.File]::Create($script:LogFile).Dispose()
        }

        $script:LogReady = $true
        return $true
    }
    catch {
        Write-Host "Log initialization failed: $($_.Exception.Message)" -ForegroundColor Red
        $script:LogReady = $false
        return $false
    }
}

function Write-Banner {
    [CmdletBinding()]
    [Alias('Show-Banner')]
    param()

    $title      = '{0} | {1} | {2}' -f $SolutionName, $ScriptMode, (Get-Date -Format 'yyyy-MM-dd HH:mm:ss')
    $bannerLine = '=' * 78
    $lines      = @('', $bannerLine, $title, $bannerLine)

    foreach ($line in $lines) {
        if ($line -eq $title) {
            Write-Host $line -ForegroundColor White
        } else {
            Write-Host $line -ForegroundColor DarkGray
        }

        if ($script:LogReady -and $script:LogFile) {
            Add-Content -LiteralPath $script:LogFile -Value $line -Encoding UTF8 -ErrorAction SilentlyContinue -WhatIf:$false
        }
    }
}

function Write-Log {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $false)]
        [AllowEmptyString()]
        [string]$Message = "",
        [ValidateSet("INFO", "SUCCESS", "WARNING", "ERROR", "DEBUG")]
        [string]$Level = "INFO"
    )

    if ([string]::IsNullOrEmpty($Message)) { return }

    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $fileLine  = "[$timestamp] [$Level] $Message"

    $color = switch ($Level) {
        "DEBUG"   { "DarkGray" }
        "INFO"    { "Cyan" }
        "SUCCESS" { "Green" }
        "WARNING" { "Yellow" }
        "ERROR"   { "Red" }
    }
    Write-Host $Message -ForegroundColor $color

    if ($script:LogReady -and $script:LogFile) {
        Add-Content -LiteralPath $script:LogFile -Value $fileLine -Encoding UTF8 -ErrorAction SilentlyContinue -WhatIf:$false
    }
}

function Write-Summary {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [AllowEmptyCollection()]
        [object[]]$Results
    )

    $results = @($Results | Where-Object { $null -ne $_ })
    $ok      = @($results | Where-Object { $_.Success -and -not $_.Skipped }).Count
    $skipped = @($results | Where-Object { $_.Skipped }).Count
    $failed  = @($results | Where-Object { -not $_.Success }).Count

    $summary      = if ($failed -gt 0) { "FAILED" } elseif ($skipped -gt 0 -and $ok -eq 0) { "SKIPPED" } else { "OK" }
    $colorSummary = if ($failed -gt 0) { 'Red' } elseif ($skipped -gt 0 -and $ok -eq 0) { 'Yellow' } else { 'Green' }

    Write-Host ("  Summary : {0} ok, {1} skipped, {2} failed  ->  {3}" -f $ok, $skipped, $failed, $summary) -ForegroundColor $colorSummary

    $maxLen = 4
    if ($results.Count -gt 0) {
        $maxLen = [Math]::Max(($results | ForEach-Object { $_.Target.Length } | Measure-Object -Maximum).Maximum, 4)
    }
    Write-Host ("  {0,-$($maxLen + 2)} {1,-9} {2,-9} {3}" -f 'Target', 'Result', 'Skipped', 'Error') -ForegroundColor DarkGray
    Write-Host ("  {0}" -f ('-' * ($maxLen + 35))) -ForegroundColor DarkGray

    foreach ($r in $results) {
        if     ($r.Success) { $color = 'Green';  $resultText = 'OK' }
        elseif ($r.Skipped) { $color = 'Yellow'; $resultText = 'SKIPPED' }
        else                { $color = 'Red';    $resultText = 'FAILED' }
        $skippedText = if ($r.Skipped) { 'yes' } else { 'no' }
        $errorText   = if ($r.Error) { $r.Error } else { '' }
        Write-Host ("  {0,-$($maxLen + 2)} {1,-9} {2,-9} {3}" -f $r.Target, $resultText, $skippedText, $errorText) -ForegroundColor $color
    }
}

function Finish-Script {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [int]$ExitCode,
        [Parameter(Mandatory = $true)]
        [string]$Message,
        [ValidateSet("INFO", "SUCCESS", "WARNING", "ERROR", "DEBUG")]
        [string]$Level = "INFO",
        [switch]$NoExit
    )

    Write-Log -Message $Message -Level $Level
    if (-not $NoExit) {
        exit $ExitCode
    }
}

# ============================================================================
# VERSION HELPERS - extend only when the app reports an unusual version format
# ============================================================================

function Get-NormalizedVersion {
    param([string]$Text)

    if ([string]::IsNullOrWhiteSpace($Text)) { return $null }
    $parts = $Text.Trim().Split('.')
    if ($parts.Count -gt 4) { $parts = $parts[0..3] }
    while ($parts.Count -lt 4) { $parts += '0' }

    foreach ($part in $parts) {
        if ($part -notmatch '^\d+$') { return $null }
    }

    try {
        return [version]::new([int]$parts[0], [int]$parts[1], [int]$parts[2], [int]$parts[3])
    }
    catch {
        return $null
    }
}

# ============================================================================
# DETECTION LOGIC
# Returns an empty list when detected; reason strings otherwise. Never modifies the system.
# TODO: replace the example registry/file probes with the target app's real sources.
# ============================================================================

function Test-DetectionState {
    $reasons  = [System.Collections.Generic.List[string]]::new()
    $detected = $false

    # --- Check 1: uninstall registry ----------------------------------------
    try {
        $registryBase = [Microsoft.Win32.RegistryKey]::OpenBaseKey(
            [Microsoft.Win32.RegistryHive]::LocalMachine, $RegistryView)
        try {
            $foundEntry = $false
            foreach ($keyPath in $UninstallKeys) {
                $entryKey = $registryBase.OpenSubKey($keyPath)
                if ($null -eq $entryKey) { continue }

                $foundEntry = $true
                $rawVersion = [string]$entryKey.GetValue('Version')
                if ([string]::IsNullOrWhiteSpace($rawVersion)) {
                    $rawVersion = [string]$entryKey.GetValue('DisplayVersion')
                }
                $entryKey.Dispose()

                $parsed = Get-NormalizedVersion -Text $rawVersion
                if ($null -eq $parsed) {
                    $reasons.Add("Unparseable registry version '${rawVersion}'")
                }
                elseif ($parsed -ge $RequiredVersion) {
                    Write-Log -Message "Registry (${RegistryView}) reports version ${parsed}" -Level 'DEBUG'
                    $detected = $true
                }
                else {
                    $reasons.Add("Registry version ${parsed} is older than required ${RequiredVersion}")
                }
            }
            if (-not $foundEntry) {
                $reasons.Add("No uninstall entry found in ${RegistryView} registry view")
            }
        }
        finally {
            $registryBase.Dispose()
        }
    }
    catch {
        $reasons.Add("Cannot read ${RegistryView} uninstall registry: $($_.Exception.Message)")
    }

    # --- Check 2: executable metadata --------------------------------------
    foreach ($appPath in $AppPaths) {
        if (-not (Test-Path -LiteralPath $appPath -PathType Leaf)) {
            $reasons.Add("Not present: ${appPath}")
            continue
        }

        try {
            $productVersion = (Get-Item -LiteralPath $appPath -ErrorAction Stop).VersionInfo.ProductVersion
        }
        catch {
            $reasons.Add("Cannot read version metadata from ${appPath}: $($_.Exception.Message)")
            continue
        }

        $parsed = Get-NormalizedVersion -Text ([string]$productVersion)
        if ($null -eq $parsed) {
            $reasons.Add("Unparseable version '${productVersion}' at ${appPath}")
            continue
        }

        Write-Log -Message "Found version ${parsed} at ${appPath}" -Level 'DEBUG'
        if ($parsed -ge $RequiredVersion) {
            $detected = $true
        }
        else {
            $reasons.Add("Version ${parsed} at ${appPath} is older than required ${RequiredVersion}")
        }
    }

    if ($detected) { return @() }
    return @($reasons)
}

# ============================================================================
# MAIN
# Win32 detection: exit 0 detected / exit 1 not detected. No exit 2.
# ============================================================================

try {
    $null = Initialize-Log -SolutionName $SolutionName -ScriptMode $ScriptMode -Type 'Intune'
    Write-Banner
    Write-Log -Message "Detection started - required version ${RequiredVersion}" -Level 'INFO'

    $reasons = Test-DetectionState

    if ($reasons.Count -eq 0) {
        Finish-Script -ExitCode 0 -Message "Detected - ${RequiredVersion} or newer is installed" -Level 'SUCCESS'
    }

    foreach ($reason in $reasons) {
        Write-Output $reason
        Write-Log -Message "Not detected: ${reason}" -Level 'WARNING'
    }
    Finish-Script -ExitCode 1 -Message "Not detected - $($reasons.Count) condition(s) found" -Level 'WARNING'
}
catch {
    $reason = "Not detected - detection script error: $($_.Exception.Message)"
    Write-Output $reason
    Finish-Script -ExitCode 1 -Message $reason -Level 'ERROR'
}
