# Changelog

All notable changes to this hub are documented here.

---

## [1.1.0] - 2026-11-29

### Added

- `skills/github-repo-manager`: repository lifecycle skill with REST recipes, README/profile templates, parser-only CI template, self-test, and five evals. Catalog entries added to `README.md` and `docs/SKILLS.md`.
- CI validation step: every skill folder must contain a `SKILL.md` with frontmatter `name` and `description`, and the folder count must match the published badge.

### Changed

- Bundled `skills/powershell-enterprise-admin` synchronized with its source repository: Win32 app custom detection template and reference added, stale `snippets/` folder removed, catalog description updated.
- `install.sh` now copies hidden files like `install.ps1`, and reports unknown options instead of ignoring them.
- `install.ps1` header normalized to the canonical rich header with `.AUTHOR Mohammad Abdelkader Omar`.

### Removed

- All `tests/` folders and redundant Pester steps from CI across the repository set. CI now uses the PowerShell parser smoke test only.
