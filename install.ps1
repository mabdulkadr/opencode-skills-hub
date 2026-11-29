<#
.TITLE
    install

.SYNOPSIS
    OpenCode Skills Hub - Installer (Windows PowerShell)

.DESCRIPTION
    Copies the bundled skills, agents, commands and rules into the current user's
    OpenCode configuration directory (%USERPROFILE%\.config\opencode).

    Usage: .\install.ps1 [-All] [-Skills] [-Agents] [-Commands] [-Rules]

.TAGS
    OpenCode,Installer,Skills,Hub

.PLATFORM
    Windows

.PERMISSIONS
    Writes to $env:USERPROFILE\.config\opencode for the current user; no elevation required.

.AUTHOR
    Mohammad Abdelkader Omar

.VERSION
    1.0

.CHANGELOG
    1.0 - Initial release.

.LASTUPDATE
    2026-11-29

.EXAMPLE
    .\install.ps1 -All
    Installs skills, agents, commands and rules.

.NOTES
    Restart OpenCode to load the installed items.
#>

#Requires -Version 5.1

# OpenCode Skills Hub - Installer (Windows PowerShell)
# Usage: .\install.ps1 [-All] [-Skills] [-Agents] [-Commands] [-Rules]
param(
    [switch]$All,
    [switch]$Skills,
    [switch]$Agents,
    [switch]$Commands,
    [switch]$Rules
)

$cfg = "$env:USERPROFILE\.config\opencode"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path

if ($All -or (-not ($Skills -or $Agents -or $Commands -or $Rules))) {
    $Skills = $true; $Agents = $true; $Commands = $true; $Rules = $true
}

function Merge-Copy {
    param([string]$Src, [string]$Dst)
    if (-not (Test-Path $Dst)) { New-Item -ItemType Directory -Force -Path $Dst | Out-Null }
    Get-ChildItem -Path $Src -Force | ForEach-Object {
        $target = Join-Path $Dst $_.Name
        if ($_.PSIsContainer) {
            Merge-Copy -Src $_.FullName -Dst $target
        } else {
            Copy-Item -Path $_.FullName -Destination $target -Force
        }
    }
}

New-Item -ItemType Directory -Force -Path "$cfg\skills","$cfg\agents","$cfg\commands","$cfg\rules" | Out-Null

try {
    if ($Skills)   { Merge-Copy "$root\skills"   "$cfg\skills";   Write-Host "Installed skills"   -ForegroundColor Green }
    if ($Agents)   { Merge-Copy "$root\agents"   "$cfg\agents";   Write-Host "Installed agents"   -ForegroundColor Green }
    if ($Commands) { Merge-Copy "$root\commands" "$cfg\commands"; Write-Host "Installed commands" -ForegroundColor Green }
    if ($Rules)    { Merge-Copy "$root\rules"    "$cfg\rules";    Write-Host "Installed rules"    -ForegroundColor Green }
    Write-Host "Done. Restart OpenCode to load." -ForegroundColor Cyan
} catch {
    Write-Host "Error: $_" -ForegroundColor Red
    exit 1
}
