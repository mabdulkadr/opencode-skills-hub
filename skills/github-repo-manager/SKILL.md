---
name: github-repo-manager
description: Clean, document, standardize, publish, and maintain GitHub repositories. Use when creating a repo, writing or fixing a README, adding badges and repo descriptions, setting up parser-only GitHub Actions CI, renaming or deleting repos, cleaning secrets and personal data, rewriting git history with force push, pinning projects, or doing a final audit of a GitHub profile and its public repositories.
---

# GitHub Repo Manager

This skill covers the full life of a GitHub repository: naming, cleanup, documentation, publishing, and maintenance. It is for repositories that must be easy to read, safe to publish, and consistent with the rest of the owner's portfolio.

## When to use it

Use this skill for any of these tasks:

- Create a new repository locally and on GitHub, then push it.
- Write or rewrite a README so it follows the same layout as the rest of the portfolio.
- Add a short GitHub repo description, topics, and a profile README.
- Audit a folder of repositories for broken links, missing LICENSE files, stale names, secrets, and personal data.
- Remove compiled executables, runtime logs, private keys, generated archives, and sample data with real identities.
- Rename scripts, folders, or repositories without breaking references.
- Add CI with a PowerShell parser smoke test (parser-only; no Pester step).
- Rewrite git history to remove published secrets, then force push.
- Delete a public repository when the owner confirms.

## Routing

Classify the request before doing any work.

| Axis | Values | Why it matters |
|---|---|---|
| Visibility | `public`, `private` | Only public repos get the full cleanup and documentation gates. Never edit a private repo that the owner marked as excluded. |
| Action | `create`, `document`, `audit`, `rename`, `publish`, `rewrite-history`, `delete` | Each action has a different risk level and confirmation rule. |
| Scope | `single-repo`, `folder-of-repos`, `profile` | A folder pass needs parallel agents split by non-overlapping repo sets. |
| Language | `english` by default | Keep docs in English unless the owner asks otherwise. |

If the owner names an excluded path or a private repo, leave it untouched unless the new instruction explicitly overrides the exclusion.

## Core rules

1. **Read before editing.** Open the whole current file before rewriting it. Never trust a summary from earlier in the conversation.
2. **Preserve facts.** Do not invent features, commands, numbers, links, or claims. If a value looks wrong, flag it separately.
3. **Docs only stays docs only.** When the task is documentation, do not change script behavior. When the owner approves a code cleanup, keep logic changes isolated and reviewable.
4. **No helper scripts unless asked.** Use native read, edit, write, and shell tools. Do not create a Python or PowerShell helper file just to automate the task.
5. **Atomic renames.** A file rename, its README links, its callers, and its build config change in the same commit.
6. **One release shim.** Keep an old filename alias for one release when users invoke the script by name.
7. **Gate compliance wins.** If a documentation improvement fails the project's compliance gate, revert it and record the lesson instead.
8. **Public means clean.** No private keys, runtime logs, generated archives, credentials, or real identities in a public repo.
9. **Match the portfolio standard.** Scripts use the canonical rich header with `.AUTHOR Mohammad Abdelkader Omar`; CI is parser-only; the author block and website are public identity, not private data.
10. **Explicit confirmation for destructive actions.** Before deleting a repo or force-pushing a rewrite, require the owner to name the exact repository in the request. For a folder pass, process one repo at a time and verify each result before continuing.

## Workflow

### 1. Pre-flight audit

Run these checks on every repo in scope before changing anything:

- `git status --porcelain` to see uncommitted work. Commit or deliberately discard it before starting.
- `git remote get-url origin` and compare with the intended GitHub name.
- README exists at the root, has a centered hero, at least five `for-the-badge` shields, navigation, and the required sections.
- LICENSE file exists when the README links to one.
- `.github/workflows/ci.yml` exists and parses every `.ps1`/`.psm1`; no `tests/` folder or Pester step is expected.
- No old repo names in Markdown files after a rename.
- No duplicate script names across sibling repos, except intentional test files and canonical helper copies.
- No sensitive strings in current files.

Record findings as High, Medium, or Low. Do not start with Low items.

### 2. Naming

Repository names are short, lowercase where practical, and describe the content. If a repo contains one project, name it after that project.

Script names use `<ApprovedVerb>-<Noun>.ps1`. Check with `Get-Verb`. No spaces, no `(1)` download suffixes, no version tokens in filenames. Put versions in the header and README badge. Keep conventional filenames such as `autounattend.xml` unchanged.

Case-only renames need two steps on Windows: `old` to `tmp`, then `tmp` to `new`. Search sibling repos before adding a script name. A name with different behavior in two repos is a defect, not a variant.

### 3. README standard

Every project README uses the enterprise layout:

1. Centered hero div with title, tagline, one sentence of description, five or more linked `for-the-badge` shields, and a bullet navigation row.
2. `# 📖 Overview`
3. `# ✨ Core Features`
4. `# 📂 Project Structure`
5. `# 🚀 Usage` or `# 🚀 Scripts Included`
6. `# ⚙️ Parameters` when the script has parameters
7. `# ⚙️ Requirements`
8. `## 🧰 Core Commands` when the script uses notable cmdlets or APIs
9. `# 🛡 Operational Notes`
10. `## 👤 Author`, `## 📜 License`, `## ⚠ Disclaimer`
11. Signature footer with star line, issue link, website, coffee badge, and built-with link

Use `references/readme-template.md` as the starting skeleton. Keep emoji headings and badges. Do not add a README hero to `SKILL.md` files or other skill definition documents.

The canonical rich header with custom dotted metadata intentionally disables inline `Get-Help`. Do not reorder fields or turn metadata into plain text to fix it, because that fails compliance gates. Use an `about_*.txt` topic or README for inline help.

### 4. GitHub metadata and profile

Use `references/api-recipes.md` for the REST calls. The token from `git credential fill` has `gist`, `repo`, and `workflow` scopes: it can edit metadata and workflow files but cannot delete repos or pin projects.

For each public repo:

- Write a one-sentence description that says what the repo does and who it is for.
- Add relevant topics such as `powershell`, `intune`, `active-directory`, `windows`, `microsoft-365`.
- Confirm the homepage link when the repo has a project website.

For the profile:

- Create a public repository named exactly like the user login.
- Add a `README.md` with a short hero, dynamic follower and star shields, skill badges, a featured-projects table, and contact links.
- Pin up to six repositories manually through the GitHub UI. Pinning is not available with the standard REST token, so tell the owner which projects to pin.
- Keep the account bio, avatar, and website accurate in Settings.

### 5. Publishing a new repo

1. Create the local folder and initialize git with `git init -b main`.
2. Add README, LICENSE, `.gitignore`, and a CI workflow copied from `templates/ci-parser-only.yml`.
3. Commit with a clear message such as `Initial commit: <project>`.
4. Create the remote repo through the API with the exact name and visibility the owner chose.
5. Add `origin`, push `main`, and verify with `git status` and `git remote get-url origin`.
6. Set the GitHub description and topics.

### 6. Cleanup before publishing

Remove or replace these items in public repos:

- Private key files such as `*.pfx` and `*.snk`. Rotate any key that was ever published.
- Runtime logs, generated event archives, and build output.
- Compiled EXEs of the project's own tools. Provide a `.bat` launcher and tell the owner to rebuild with PSWrap if an EXE is required. Keep third-party vendor binaries that the tool needs, and record their source, version, and hash.
- Sample CSV or JSON files containing real UPNs, emails, hostnames, or account numbers. Replace them with fictional samples.
- Vendored ZIP dumps and double-nested `*-main/*-main` folders. Link upstream with a pinned version and SHA-256 instead.
- Credential-shaped defaults in code. Default to `$null` and read from parameters or environment variables.

### 7. CI and tests

Add a GitHub Actions workflow that:

1. Checks out the repo.
2. Parses every `.ps1` and `.psm1` with `[System.Management.Automation.Language.Parser]::ParseFile()` and fails CI on any parse error.
3. Does not install Pester and does not create a `tests/` folder: the parser step already covers the smoke check across our repositories, and the old Pester steps were removed in 2026-11-29.

If the owner explicitly asks for Pester, add it as a separate opt-in job. Keep assertions version-neutral with explicit `throw` statements.

### 8. Renaming and deleting repos

Rename through the GitHub API with `PATCH /repos/{owner}/{repo}` and a new `name`. GitHub keeps a redirect, but hardcoded URLs in docs and installers still need updating. Rename the local folder, update `origin`, and fix every Markdown reference in the same pass.

Deleting a repo requires `delete_repo` scope or admin rights. The standard token usually does not have it. If the API returns 403, tell the owner to delete it through Settings > Danger Zone and give the exact URL. Never claim the repo was deleted until the API or the owner confirms.

When the owner deletes it manually, verify with `GET /repos/{owner}/{repo}`: HTTP 404 means it is gone from GitHub. Check the local folder separately with `Test-Path`. Report both results.

### 9. Git history rewrite

Use `references/history-rewrite.md`. Only do this with explicit owner approval. Cleaning current files does not remove values from old commits. A rewrite recreates every commit, changes commit hashes, and needs a force push. Private repos and excluded paths stay out of scope.

## Verification checklist

Before reporting success:

- `scripts/Test-Skill.ps1` passes for this skill itself.
- `git status --porcelain` is clean for every repo in scope, or remaining changes are explained.
- Every public repo has README, LICENSE, parser-only CI, and a GitHub description.
- README structure passes the section order check.
- No old repo names, sensitive strings, or broken local links remain.
- Remote URL matches the local folder name.
- Parser smoke test passes locally in at least one representative repo.
- Private and excluded repos show no changes from this task.
- Every destructive action is either confirmed by the owner or clearly reported as not done.

## Reference files

- `references/readme-template.md`: canonical README skeleton.
- `references/checklist.md`: copyable pre-publish checklist.
- `references/api-recipes.md`: GitHub REST recipes with a token from git credential.
- `references/history-rewrite.md`: filter-branch recipe, force push steps, and risks.
- `references/profile-readme-template.md`: profile README skeleton with dynamic badges.
- `templates/ci-parser-only.yml`: canonical parser-only GitHub Actions workflow.
- `scripts/Test-Skill.ps1`: self-test for this skill's structure and current policies.
- `evals/evals.json`: five evaluation scenarios for audit/publish/rename/delete/rewrite.
