# Legacy Single-Axis Routing (Backward Compatibility)

> **v2 wins.** SKILL.md § *Smart Routing v2 — Two Axes (Output x Platform)* is authoritative for all new work. This file is kept only so older prompts and examples that mention "Type 1/2/3/4" still resolve. If this file and SKILL.md disagree, follow SKILL.md.

## Decision Tree (legacy single-axis)

```
What is the user asking for?
│
├── "Build me a GUI tool / dashboard / WPF app / helpdesk tool"
│   └── TYPE 1: WPF GUI Tool (Tier 1/2/3)
│       → Follow the 12 Laws, use XAML styles, Add-LogLine, Guard-Action
│       → Read: references/file-architecture.md, references/patterns.md
│
├── "Create a script for Intune / detection / remediation / compliance / Graph API / Entra ID"
│   │   OR mentions: Intune, detection script, remediation script, compliance,
│   │   Azure Automation, runbook, Managed Identity, Graph API, proactive remediation
│   └── TYPE 2: Intune/Graph Script (CLI)
│       → Use Intune header fields (.REMEDIATIONTYPE, .PAIRSCRIPT, .PLATFORM, .PERMISSIONS)
│       → Read: references/intune-patterns.md, references/notification-patterns.md
│       → Follow: Intune Best Practices section below
│
├── "Write a script for AD / event logs / remote management / bulk operations / printer"
│   │   OR mentions: Active Directory, WinRM, event log, CSV bulk, CIM query,
│   │   printer management, remote server, multi-machine
│   └── TYPE 3: General Enterprise CLI Script
│       → Use standard PowerShell header (references/script-template.md)
│       → Read the domain-specific reference:
│         AD → references/ad-patterns.md
│         Remote → references/winrm-patterns.md
│         Event logs → references/event-log-patterns.md
│         macOS → references/macos-patterns.md
│
└── "Write a README" / "Create documentation"
    └── TYPE 4: Documentation
        → Use the README template in SKILL.md "Writing Professional README.md Files" section
        → Read: references/readme-template.md
```

## How to Tell Type 2 (Intune) from Type 3 (General CLI)

| Signal | Type 2 (Intune) | Type 3 (General CLI) |
|--------|-----------------|---------------------|
| Mentions Intune, Entra ID, Azure AD | ✅ | ❌ |
| Mentions "detection" or "remediation" | ✅ | ❌ |
| Mentions "compliance" in device context | ✅ | ❌ |
| Mentions "Graph API", "Microsoft.Graph" | ✅ | ❌ (unless Graph is just a data source) |
| Mentions "Azure Automation", "runbook" | ✅ | ❌ |
| Mentions "Managed Identity" | ✅ | ❌ |
| Mentions Active Directory, WinRM | ❌ | ✅ |
| Mentions event logs, CIM/WMI | ❌ | ✅ |
| Mentions CSV bulk operations | ❌ | ✅ |
| Mentions macOS, bash | ❌ | ✅ |
| Mentions WPF, GUI, XAML, dashboard | ❌ | ❌ (Type 1) |
| Just says "PowerShell script" with no context | ❌ | ✅ (default to general) |

When ambiguous, ask the user. A script that uses Graph API to query Entra ID for a WPF dashboard is Type 1 (WPF tool) that happens to call Graph, not Type 2.

## Mapping legacy types to v2 routes

| Legacy | v2 route |
|--------|----------|
| Type 1 | OUT-GUI × any platform |
| Type 2 (device pair) | OUT-ACTION × PLAT-INTUNE |
| Type 2 (Graph/runbook) | OUT-REPORT or OUT-ACTION × PLAT-M365 |
| Type 3 | OUT-REPORT or OUT-ACTION × PLAT-WIN / PLAT-MAC |
| Type 4 | Documentation (no route) |
