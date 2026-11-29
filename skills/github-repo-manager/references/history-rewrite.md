# Git history rewrite and force push

Only do this with explicit owner approval. Removing a value from the current files does not remove it from old commits. A history rewrite recreates every commit and replaces the old history on GitHub.

## When to use it

Use it when a public repo has committed secrets, client IDs, tenant IDs, private keys, personal emails, hostnames, or sample identities in previous commits. Do not use it for style or documentation problems.

## Before starting

1. Confirm the owner approved the rewrite and understands the consequences.
2. List the exact strings to replace. Keep them in the task notes, not in a committed file.
3. Create a backup bundle for each repo:

```powershell
$bak = 'C:\Users\<user>\AppData\Local\Temp\opencode\history-backups'
[System.IO.Directory]::CreateDirectory($bak) | Out-Null
git -C <repo> bundle create "$bak\<repo>.bundle" --all
```

4. Exclude private and explicitly excluded repos.

## Why filter-branch instead of fast-export

`git fast-export | sed | git fast-import` corrupts binary blobs on Windows because PowerShell and `sed` can change line endings inside the stream. `git filter-branch --tree-filter` edits files in a temporary checkout and leaves binaries alone when the find command limits the file extensions.

## Rewrite command

Use the `sed.exe` shipped with Git for Windows:

```powershell
$sed = 'C:\Program Files\Git\usr\bin\sed.exe'
$subs = @(
 's/local\.admin/user/g',
 's/a1f2e3d4-b5c6-7890-abcd-ef1234567890/00000000-0000-0000-0000-000000000000/g',
 's/x7Kp9Lm2\.NqR4StU6VwX8YzA3BcD5EfGhIj/REMOVED/g',
 's/old\.user@example\.com/user@example.com/g',
 's/WORKSTATION-01/PC-01/g',
 's/contoso-internal\.example/contoso.com/g'
)
$sedExpr = ($subs | ForEach-Object { "-e '$_'" }) -join ' '
$filter = "find . -type f \( -name '*.ps1' -o -name '*.psm1' -o -name '*.md' -o -name '*.json' -o -name '*.xml' -o -name '*.txt' -o -name '*.csv' \) -print0 | xargs -0 sed -i $sedExpr 2>/dev/null; true"

git -C <repo> filter-branch -f --tree-filter $filter -- --all
git -C <repo> for-each-ref --format='%(refname)' refs/original/ | ForEach-Object { git -C <repo> update-ref -d $_ }
git -C <repo> reflog expire --expire=now --all
git -C <repo> gc --prune=now --quiet
git -C <repo> push --force --all origin
git -C <repo> push --force --tags origin
```

Limit the find command to text extensions. Do not run `sed -i` across binary files. The example substitutions above are fictional; keep the real strings in task notes, never in this skill or a committed file.

## Verify

- `git status --porcelain` is clean.
- `git log --all -S'<old value>' --oneline` returns no commits for each removed string.
- The GitHub web view shows the new commit hashes.
- A fresh clone contains no old values.

## Risks and warnings

- Every commit hash changes.
- Anyone with an old local clone must re-clone, or run `git fetch` and `git reset --hard origin/main`.
- Forks keep the old history. Ask fork owners to rebase or delete their forks.
- GitHub may keep cached blobs for a while. A rewrite is not a guarantee of immediate removal from every cache. Contact GitHub Support if a published secret needs a hard purge.
- Force push can overwrite remote work. Confirm no one else pushed new commits during the rewrite.
- Rotate any credential that was ever public. A history rewrite does not make a leaked secret safe.

## Report to the owner

State which repos were rewritten, how many commits each had, and what the owner must do with old clones and forks. Never describe the rewrite as complete until the force push succeeded and the verification commands passed.
