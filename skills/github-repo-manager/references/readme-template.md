# Canonical README Skeleton

Copy this skeleton and replace only the bracketed placeholders. Keep the section order.

```markdown
<div align="center">

# <emoji> <Project Name>

**[One-line tagline]**

[One sentence: what the tool does and who uses it.]

[![Mode](https://img.shields.io/badge/Mode-CLI-334155?style=for-the-badge)](#-usage)
[![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-5391FE?style=for-the-badge&logo=powershell&logoColor=white)](https://learn.microsoft.com/en-us/powershell/)
[![Platform](https://img.shields.io/badge/Platform-Windows%2010%2F11-0F172A?style=for-the-badge)](#%EF%B8%8F-requirements)
[![License](https://img.shields.io/badge/License-MIT-F59E0B?style=for-the-badge)](#-license)
[![Version](https://img.shields.io/badge/Version-1.0.0-334155?style=for-the-badge)](#-overview)

[Overview](#-overview) • [Features](#-core-features) • [Structure](#-project-structure) • [Usage](#-usage) • [Requirements](#%EF%B8%8F-requirements) • [License](#-license)

</div>

---

# 📖 Overview

[What the project does. Explain the problem it solves in plain language. State the scope and any important limitation.]

---

# ✨ Core Features

### 🔹 [Feature group]

* [Feature with a concrete detail]
* [Feature with a concrete detail]

---

# 📂 Project Structure

```text
ProjectName/
│
├── ScriptName.ps1       # purpose
├── README.md
└── LICENSE
```

---

# 🚀 Usage

```powershell
.\ScriptName.ps1 -ParameterName "Value"
```

### Typical workflow

1. [Step]
2. [Step]
3. [Step]

---

# ⚙️ Parameters

| Parameter | Type | Required | Default | Description |
|---|---|---|---|---|
| `ParameterName` | String | No | `""` | [Description] |

### Exit codes

| Code | Status |
|---|---|
| 0 | Success |
| 1 | Failure |

---

# ⚙️ Requirements

### Operating system
* [OS]

### PowerShell
* [Version]

### Permissions
* [Rights]

---

## 🧰 Core Commands

| Command | Purpose | Docs |
|---|---|---|
| `Get-Example` | [Purpose] | [Microsoft Docs](https://learn.microsoft.com/) |

---

# 🛡 Operational Notes

* [Safety note]
* [Limitation]
* [Where logs or reports are written]

---

## 👤 Author

**Mohammad Abdelkader Omar**  
GitHub: [@mabdulkadr](https://github.com/mabdulkadr)  
Website: [momar.tech](https://momar.tech)

---

## 📜 License

This project is licensed under the [MIT License](LICENSE).

---

## ⚠ Disclaimer

This skill and every script it generates are provided as-is with no warranty of any kind. Test generated tools in a staging environment before deploying to production. The authors assume no liability for any damage or data loss resulting from their use.

---
<div align="center">

⭐ **If this skill saves you time, star the repo — it helps others find it.**

[Report an Issue](../../issues) · [momar.tech](https://momar.tech)

[![Buy Me A Coffee](https://img.shields.io/badge/Buy%20Me%20A%20Coffee-FFDD00?style=for-the-badge&logo=buy-me-a-coffee&logoColor=black)](https://www.buymeacoffee.com/mabdulkadrx)

</div>
```

## Notes

- A suite README can replace Parameters with `Scripts Included` and add a tool catalog table.
- An Intune remediation pair keeps Detection and Remediation subsections under `Scripts Included`, each with its own exit code table.
- The author name, GitHub handle, and website are intentional public identity. Do not remove them during privacy cleanup.
- `../../issues` is valid on GitHub from a README at the repo root. Do not report it as a broken local link.
