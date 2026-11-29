# Changelog

All notable changes to this skill are documented here.

---

## [1.1.0] - 2026-11-29

### Added

- `templates/ci-parser-only.yml`: copy-ready GitHub Actions workflow that parses every `.ps1`/`.psm1` and nothing else.
- `scripts/Test-Skill.ps1`: self-test for frontmatter, reference files, evals JSON, CI template, canonical script headers, stale Pester/tests instructions, and leftover personal values.
- `references/profile-readme-template.md`: canonical profile README skeleton with dynamic badges and a featured-projects table.
- `evals/evals.json`: five scenarios (audit, publish, rename, delete confirmation, history-rewrite guard).

### Changed

- CI guidance is parser-only. `tests/Smoke.Tests.ps1` and the Pester step were removed from our repositories in 2026-11-29 because the parser step already covers the smoke check.
- `api-recipes.md` documents the actual token scopes (`gist`, `repo`, `workflow`) and the absence of `delete_repo`; owner URLs now use a `$owner` variable.
- Token extraction now splits on `=` instead of using `ConvertFrom-StringData`.
- Deletion workflow now verifies a manual deletion with `GET /repos/{owner}/{repo}` (HTTP 404) and checks the local folder with `Test-Path`.
- Destructive actions require the owner to name the exact repo; folder passes are processed one repo at a time.
- The README template author block is no longer bracketed as a placeholder.

### Removed / Fixed

- All real personal examples in `history-rewrite.md` replaced with fictional values.
- The local username in `checklist.md` generalized to "local Windows username".
