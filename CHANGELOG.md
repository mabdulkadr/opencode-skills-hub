# Changelog

All notable changes to this hub are documented here.

---

## [Unreleased]

### Removed

- The bundled duplicate of the `powershell-enterprise-admin` skill (65 files) was removed. The folder now holds a pointer stub (`SKILL.md` + `README.md`) to the canonical repository, github.com/mabdulkadr/powershell-enterprise-admin, which is the single source of truth. The skill count stays 42 folders, and the installers keep working (they copy the stub like any other skill folder).

### Changed

- Root README standardised to the unified template (real CI badge, Contents section, binding README tail with the momar.tech tool-page link).
- Documentation example host `postgres.internal` changed to `postgres.example.com` in the code-documentation playbook.

### Added

- CONTRIBUTING.md (unified short version; the full guide stays in docs/CONTRIBUTING.md), SECURITY.md, and GitHub issue and pull request templates.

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
