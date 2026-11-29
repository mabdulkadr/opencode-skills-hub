# Win32 App Custom Detection Patterns

Use this reference when the target is a **Microsoft Intune Win32 app** (Windows app (Win32)) and the user asks for a "detection script", "detect if app is installed", or an app-specific version check.

It is NOT the same deliverable as an Intune Proactive Remediation detect/remediate pair. Mixing the two is the most common defect: a pair uses exit 0/1/2 and `.REMEDIATIONTYPE`/`.PAIRSCRIPT`, while a Win32 app custom detection uses only exit 0/1 and must never declare a pair.

## Routing

| Signal | Route | Template |
|--------|-------|----------|
| "Win32 app detection", "custom detection script", "detect installed app for Intune Win32", app name + version in an Intune Win32 app context | OUT-DETECT x PLAT-WIN | `templates/win32-detection.template.ps1` |

A request for "remediation", "fix when non-compliant", or a `detect-`/`remediate-` pair stays OUT-ACTION x PLAT-INTUNE with `templates/intune-detect.template.ps1` + `templates/intune-remediate.template.ps1`.

## Exit contract (Win32 custom detection)

| Code | Meaning | Intune behavior |
|------|---------|-----------------|
| `0` | App detected | App reports **Installed** |
| `1` | App not detected | Intune installs/repairs the app |

There is **no exit 2**. A probe failure is reported as `exit 1` with a reason on stdout (see the template's outer `catch`). Reporting exit 2 here is a defect: Win32 detection only distinguishes detected from not detected.

## Header rules

* Use the canonical rich header with `.TITLE .SYNOPSIS .DESCRIPTION .TAGS .PLATFORM .MINROLE .PERMISSIONS .AUTHOR .VERSION .CHANGELOG .LASTUPDATE .EXAMPLE(s) .NOTES`.
* `.TAGS` **must contain `Win32`** and `Detection` — this is how `Test-ToolCompliance.ps1` selects Win32 detection mode and skips the Proactive Remediation pair checks.
* **Never** add `.REMEDIATIONTYPE` or `.PAIRSCRIPT` to a Win32 detection script.
* `.DESCRIPTION` must state that the script is read-only and must list the 0/1 exit contract.

## Filename rule

Use `<App>-Win32-Detection.ps1` (for example `GoogleChrome-Win32-Detection.ps1`, `Java8-x86-Win32-Detection.ps1`).

Do **not** start the filename with `detect-` or `remediate-`. Those prefixes are reserved for Proactive Remediation pairs and make the compliance gate expect pair header fields and exit code 2. Keep version tokens out of filenames; versions belong in the header and the Intune app metadata. Use `x86`/`x64` for architecture, not `x32`.

## Self-contained requirement

Intune uploads a single `.ps1`, so the canonical logging helpers are **inlined verbatim** (Hardcoded Rule 4). Do not dot-source `scripts/Write-Log.ps1` from the skill directory. The logging block in the template is the copy source. Logs go to `<SystemDrive>\IntuneLogs\<SolutionName>\<SolutionName>-Detection.txt` via `Initialize-Log -Type 'Intune'`.

## Registry views

Open views explicitly with `[Microsoft.Win32.RegistryKey]::OpenBaseKey()` and `Registry64` / `Registry32` instead of relying on the process bitness:

| Target | View | Typical uninstall root |
|--------|------|------------------------|
| x64 app | `Registry64` | `SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall` |
| x86 app on x64 OS | `Registry32` | same logical path; resolves to `WOW6432Node` |

This keeps detection correct regardless of the Intune setting **Run script as 32-bit process on 64-bit clients**. Prefer enumerating uninstall subkeys and matching `DisplayName` / `DisplayVersion` over hard-coding a product GUID, which changes between releases.

## Version formats

Different vendors report versions differently. Normalize before comparing:

| App | Reported forms | Required | Handling |
|-----|----------------|----------|----------|
| Google Chrome | `158.0.8127.89` (ProductVersion) | `158.0.8127.89` | `[version]` comparison of 4 parts |
| 7-Zip x64 | `26.06`, `26.06.00.0` | `26.06.00.0` | pad missing components with `0` |
| Notepad++ | `8.9.9` (registry), `8.9.9.1` (file) | `8.9.9.1` | a reported version with no revision is accepted when major/minor/build match |
| Java 8 | `8u513`, `Java 8 Update 513` | `8u513` | parse the update number with `(?:8u|Update\s+)(\d+)`; also parse `jre1.8.0_513` folder names |

`Get-NormalizedVersion` in the template handles the four-part padding case. Add a vendor-specific helper next to it when a different format is needed; never edit the inlined logging block.

## Intune portal settings

1. Apps > Windows > Windows apps (Win32) > select app > Properties > Detection rules.
2. Rules format: **Use a custom detection script**.
3. Script file: the `<App>-Win32-Detection.ps1` file.
4. Run script as 32-bit process on 64-bit clients: **No** (views are explicit anyway).
5. Enforce script signature check: **No** unless the script is code-signed.
6. Review + save; verify the app reports **Installed** on a client with the target version.

## Verification

```powershell
# AST + compliance for a delivered Win32 detector
$tokens = $null; $errors = $null
[System.Management.Automation.Language.Parser]::ParseFile($path, [ref]$tokens, [ref]$errors) | Out-Null
.\scripts\Test-ToolCompliance.ps1 -ToolPath $path

# Behavior: run under Windows PowerShell 5.1 and check the exit code
powershell.exe -NoProfile -ExecutionPolicy Bypass -File $path
```

Expected gate output includes `Win32 detection mode (exit 0/1 only)` as PASS and route `OUT-DETECT`. A tool that only has exit 0/1 but declares `.PAIRSCRIPT` still FAILs — remove the pair fields.

## Worked examples

External example implementations (built in a separate workspace, not shipped with the skill) followed this scaffold: Google Chrome 158.0.8127.89, 7-Zip 26.06 x64, Notepad++ 8.9.9.1 x64, and Java 8 Update 513 x86/x64 detectors. They share the same scaffold and differ only in configuration and the version helper.
