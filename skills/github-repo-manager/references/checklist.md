# Pre-publish checklist

Copy this into a repo as `CHECKLIST.md` or use it directly during an audit.

## Identity and visibility

- [ ] Owner confirmed the repo is public or private.
- [ ] Private and excluded repos are outside the task scope.
- [ ] Repo name matches the content.
- [ ] GitHub description is one clear sentence.
- [ ] Topics are relevant.
- [ ] Local folder name matches the remote repo name.
- [ ] `git remote get-url origin` points to the correct repo.

## Repository files

- [ ] `README.md` at the root.
- [ ] `LICENSE` exists and matches the README license section.
- [ ] `.gitignore` covers logs, build output, `*.pfx`, and `*.snk`.
- [ ] `.github/workflows/ci.yml` exists.
- [ ] CI parses every `.ps1`/`.psm1`; no `tests/` folder or Pester step.
- [ ] No compiled EXE of the project's own tools. Provide `Run-GUI.bat` instead.
- [ ] Third-party binaries have source URL, version, and SHA-256 recorded.

## README structure

- [ ] Centered hero div.
- [ ] At least five linked `for-the-badge` shields.
- [ ] Navigation row with bullet separators.
- [ ] 🌐 or appropriate project icon in the H1.
- [ ] `📖 Overview` before `✨ Core Features`.
- [ ] `📂 Project Structure` after Core Features.
- [ ] Usage or Scripts Included section.
- [ ] Requirements section.
- [ ] Author, License, Disclaimer, and signature footer in that order.
- [ ] No links to files that do not exist.
- [ ] Featured projects table uses current repo names after a rename.

## Safety and privacy

- [ ] No real secrets, client IDs, tenant IDs, or passwords in source.
- [ ] No local Windows username, personal email, hostname, or home path in public files.
- [ ] No sample data with real UPNs or account numbers.
- [ ] No runtime logs or generated event archives.
- [ ] No private key file.
- [ ] Credentials come from parameters or environment variables.
- [ ] Owner approved history rewrite if old commits still contain removed values.

## Code and tests

- [ ] Script names use approved Verb-Noun pairs.
- [ ] No duplicate script name with divergent behavior in a sibling repo, unless documented as a wrapper.
- [ ] Every renamed script has updated README, caller, build, and task XML references.
- [ ] Parser smoke test passes.
- [ ] No `tests/` folder or Pester step (removed 2026-11-29; parser step is the gate).
- [ ] Scripts use the canonical rich header with `.AUTHOR Mohammad Abdelkader Omar`.
- [ ] Compliance gate passes where applicable.

## Final state

- [ ] `git status --porcelain` is clean, or remaining changes are listed for the owner.
- [ ] Changes are committed and pushed.
- [ ] GitHub page shows the expected description and README.
- [ ] Profile README is visible at `github.com/<login>` when requested.
- [ ] Owner knows which pinned repos to select manually.
