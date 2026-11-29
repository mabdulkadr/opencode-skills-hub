# GitHub API recipes

The token stored in git credential has `repo`, `workflow`, and `gist` scope (verified 2026-11-29). It can edit repo metadata, create and rename repos, and push workflow files. It cannot delete repos, and it cannot pin repos through REST. Set `$owner` to the actual GitHub login before running the examples.

## Get the token

```powershell
$raw = "protocol=https`nhost=github.com`n`n" | git credential fill
$lines = @($raw -split "`r?`n")
$token = ($lines | Where-Object { $_ -like 'password=*' } | Select-Object -First 1) -replace '^password=',''
$owner = '<login>'   # replace with the GitHub login of the account in scope
$headers = @{
    'User-Agent' = 'opencode'
    'Authorization' = "Bearer $token"
    'Accept' = 'application/vnd.github+json'
}
```

Never print the token. Never write it into a file or a README.

## List owned repos

```powershell
$repos = @()
for ($page = 1; $page -le 3; $page++) {
    $r = Invoke-RestMethod -Uri "https://api.github.com/user/repos?per_page=100&page=$page&affiliation=owner&sort=full_name" -Headers $headers -TimeoutSec 40
    $repos += $r
    if ($r.Count -lt 100) { break }
}
```

## Create a public repo

```powershell
$body = @{
    name = 'repo-name'
    private = $false
    description = 'One sentence describing what the repo does.'
    has_issues = $false
    has_projects = $false
    has_wiki = $false
} | ConvertTo-Json

$repo = Invoke-RestMethod -Uri 'https://api.github.com/user/repos' -Method POST -Headers $headers -Body $body -TimeoutSec 60
$repo.html_url
```

## Set or update the description

```powershell
$body = @{ description = 'One sentence describing what the repo does.' } | ConvertTo-Json
Invoke-RestMethod -Uri 'https://api.github.com/repos/$owner/repo-name' -Method PATCH -Headers $headers -Body $body -TimeoutSec 40
```

## Rename a repo

```powershell
$body = @{ name = 'new-repo-name' } | ConvertTo-Json
$r = Invoke-RestMethod -Uri 'https://api.github.com/repos/$owner/old-repo-name' -Method PATCH -Headers $headers -Body $body -TimeoutSec 60
$r.html_url
```

After the API rename:

1. Rename the local folder.
2. `git -C <folder> remote set-url origin https://github.com/$owner/new-repo-name.git`
3. Replace old names in every Markdown file.
4. Commit and push.

GitHub keeps a redirect from the old URL. Hardcoded links in docs and installers still need manual updates.

## Read a README from GitHub

```powershell
$r = Invoke-RestMethod -Uri 'https://api.github.com/repos/$owner/repo-name/readme' -Headers $headers -TimeoutSec 30
$text = [System.Text.Encoding]::UTF8.GetString([Convert]::FromBase64String(($r.content -replace '\s', '')))
```

## Delete a repo

```powershell
Invoke-RestMethod -Uri 'https://api.github.com/repos/$owner/repo-name' -Method DELETE -Headers $headers -TimeoutSec 40
```

If GitHub returns `403 Must have admin rights to Repository.`, the token lacks `delete_repo`. Tell the owner to delete it manually:

```text
https://github.com/$owner/repo-name/settings
```

Settings > Danger Zone > Delete this repository > type the repo name to confirm.

Deletion is irreversible. Stars, issues, and forks are removed.

When the owner deletes the repo manually in the browser, verify instead of assuming:

```powershell
try {
    $r = Invoke-RestMethod -Uri 'https://api.github.com/repos/$owner/repo-name' -Headers $headers -TimeoutSec 30
    "Still exists: $($r.full_name)"
} catch {
    "Gone: HTTP $([int]$_.Exception.Response.StatusCode)"   # expect 404
}
```

Check the local copy separately with `Test-Path 'C:\opencode-workplace\Github\repo-name'`. Report both results.

## Pin repositories

The standard REST token cannot pin repositories. The owner must do it in the browser:

1. Open `https://github.com/$owner`
2. Click **Customize your profile** or the gear next to Pinned.
3. Select up to six repositories.
4. Save.

## Profile README

Create a public repo named exactly like the login, for example `<login>/<login>`, and commit `README.md` to its default branch. GitHub renders it at `https://github.com/$owner`. The repo page itself does not show the profile layout.

Use these dynamic shields when the owner wants live counts:

```markdown
[![Followers](https://img.shields.io/github/followers/$owner?style=for-the-badge)](https://github.com/$owner?tab=followers)
[![Stars](https://img.shields.io/github/stars/$owner?style=for-the-badge)](https://github.com/$owner?tab=repositories)
```

Avoid `img.shields.io/github/repos/<user>` because that endpoint returns 404. Use a static badge or another supported endpoint.
