<div align="center">

# 🧰 GitHub Repo Manager

**Clean, document, standardize, publish, and maintain GitHub repositories**

A skill for repository lifecycle work: pre-flight audits, README standardization, GitHub metadata, parser-only CI, atomic renames, cleanup, history rewrites, and confirmed deletions.

[![Skill](https://img.shields.io/badge/Skill-github--repo--manager-10B981?style=for-the-badge)](#-overview)
[![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-5391FE?style=for-the-badge&logo=powershell&logoColor=white)](#-requirements)
[![GitHub REST](https://img.shields.io/badge/API-GitHub%20REST-0F6CBD?style=for-the-badge)](#-usage)
[![Platform](https://img.shields.io/badge/Platform-Windows%2010%2F11-0F172A?style=for-the-badge)](#-requirements)
[![Evals](https://img.shields.io/badge/Evals-5%20Scenarios-10B981?style=for-the-badge)](#-verification)
[![License](https://img.shields.io/badge/License-MIT-F59E0B?style=for-the-badge)](#-license)

[Overview](#-overview) • [Features](#-core-features) • [Structure](#-project-structure) • [Usage](#-usage) • [Policies](#-current-policies) • [Verification](#-verification) • [License](#-license)

</div>

---

# 📖 Overview

`github-repo-manager` handles the full life of a GitHub repository: naming, cleanup, documentation, publishing, and maintenance. It is designed for portfolios where every public repo must be easy to read, safe to publish, and consistent with the rest.

The skill classifies each request on four axes before acting: **Visibility**, **Action**, **Scope**, and **Language**. Destructive actions require explicit owner confirmation and post-action verification.

---

# ✨ Core Features

### 🔹 Pre-flight audits
Read-only inventory with `git status`, remote URL checks, README/LICENSE checks, sensitive-string scans, and High/Medium/Low findings. Private and excluded repos stay out of scope.

### 🔹 Standard documentation
Canonical README skeleton with centered hero, five or more `for-the-badge` shields, ordered sections, public author block, and signature footer. A separate profile README skeleton uses dynamic follower and star shields.

### 🔹 GitHub metadata through REST
Token from `git credential fill` (`gist`, `repo`, `workflow` scopes): create repos, set descriptions and topics, rename repos, read README content, and verify deletions with `GET /repos/{owner}/{repo}`.

### 🔹 Parser-only CI
A copy-ready GitHub Actions workflow parses every `.ps1`/`.psm1` with `[System.Management.Automation.Language.Parser]::ParseFile()`. No `tests/` folder and no Pester step — the parser is the smoke check across our repositories.

### 🔹 Guarded destructive work
History rewrite needs explicit owner approval and a backup bundle first. Repo deletion needs `delete_repo` scope or a browser deletion by the owner, followed by 404 verification and a local `Test-Path` check.

---

# 📂 Project Structure

```text
github-repo-manager/
│
├── SKILL.md                          # Canonical skill definition and routing
├── README.md                         # This file
├── CHANGELOG.md                      # Skill change history
│
├── references/
│   ├── api-recipes.md                # GitHub REST recipes and token handling
│   ├── checklist.md                  # Copyable pre-publish checklist
│   ├── history-rewrite.md            # filter-branch, force push, risks
│   ├── readme-template.md            # Canonical README skeleton
│   └── profile-readme-template.md    # Profile README skeleton
│
├── templates/
│   └── ci-parser-only.yml            # Parser-only GitHub Actions workflow
│
├── scripts/
│   └── Test-Skill.ps1                # Self-test for this skill
│
└── evals/
    └── evals.json                    # 5 evaluation scenarios
```

---

# 🚀 Usage

Invoke the skill by describing the repository task; no command-line wrapper is required.

```text
Review the public repos in C:\opencode-workplace\Github and report missing LICENSE files. Change nothing.
Write a README for this Intune remediation pair using the portfolio layout.
Rename this repo and its local folder, then update every Markdown reference.
Delete this public repo — the owner confirmed the exact name.
```

Typical workflow:

1. Classify the request: Visibility, Action, Scope, Language.
2. Run the pre-flight audit and record findings as High / Medium / Low.
3. Do the work with native `read`, `edit`, `write`, and shell tools — no helper scripts.
4. For destructive actions, require the exact repo name from the owner.
5. Verify the result remotely and locally before reporting success.

---

# ⚙️ Current Policies

| Area | Standard |
| --- | --- |
| Script headers | Canonical rich header, `.AUTHOR Mohammad Abdelkader Omar` |
| CI | Parser-only (`templates/ci-parser-only.yml`); no `tests/` folder, no Pester step |
| Docs language | English by default |
| Author block | `**Mohammad Abdelkader Omar**`, GitHub `@mabdulkadr`, Website `momar.tech` — public identity, not private data |
| Privacy | No private keys, runtime logs, generated archives, credentials, local usernames, or real sample identities in public repos |
| Token | `git credential fill` → `gist`, `repo`, `workflow`; no `delete_repo`, no REST pinning |
| Deletion | 403 → give Settings > Danger Zone URL; owner deletes → verify HTTP 404 and local absence |
| Helper scripts | None for task automation; only `scripts/Test-Skill.ps1` is shipped as a skill self-test |

---

# 🛡 Verification

```powershell
.\scripts\Test-Skill.ps1
```

The self-test checks SKILL.md frontmatter, all reference files, `evals.json`, the CI template, stale Pester/tests instructions, leftover real personal values, and canonical `.AUTHOR` fields in skill scripts. Current result: **18 passed, 0 failed**.

For each repository task, also confirm:

- `git status --porcelain` is clean or remaining changes are explained.
- The remote URL matches the local folder name.
- Parser smoke test passes locally in at least one representative repo.
- Private and excluded repos show no changes.
- Destructive actions were confirmed and verified, or clearly reported as not done.

---

# ⚙️ Requirements

### Operating system
* Windows 10 / Windows 11 (Git for Windows and Windows PowerShell 5.1 for the self-test).

### PowerShell
* Windows PowerShell **5.1 or later** for repository scripts; PowerShell 7 is fine for CI parsing.

### Permissions
* GitHub token with `gist`, `repo`, and `workflow` scopes. `delete_repo` and profile pinning require browser/manual action.

---

## Author

**Mohammad Abdelkader Omar**  
GitHub: [@mabdulkadr](https://github.com/mabdulkadr)  
Website: [momar.tech](https://momar.tech)

---

## License

This project is licensed under the [MIT License](../../LICENSE).

---

## Disclaimer

This skill and every script it generates are provided as-is with no warranty of any kind. Test generated tools in a staging environment before deploying to production. The authors assume no liability for any damage or data loss resulting from their use.

---

<div align="center">

⭐ **If this skill saves you time, star the repo — it helps others find it.**

[Report an Issue](../../issues) · [momar.tech](https://momar.tech)

</div>
