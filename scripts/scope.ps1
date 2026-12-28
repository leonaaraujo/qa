# PowerShell version of scope.sh: same output, for machines without bash.
# Usage: scope.ps1 <base-branch>. Works on Windows PowerShell 5.1 and PowerShell 7+. Keep this file ASCII-only.
$ErrorActionPreference = 'Continue'
try { [Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false) } catch { }

if (-not $args -or -not $args[0]) { [Console]::Error.WriteLine('usage: scope.ps1 <base-branch>'); exit 2 }
$base = ([string]$args[0]) -replace '^origin/', ''
if (-not (Get-Command git -ErrorAction SilentlyContinue)) { [Console]::Error.WriteLine('ERROR: git not found'); exit 1 }
$root = (& git rev-parse --show-toplevel 2>$null)
if ($LASTEXITCODE -ne 0 -or -not $root) { [Console]::Error.WriteLine('ERROR: not a git repository'); exit 1 }
Set-Location -LiteralPath $root
function G { & git -c core.quotepath=off @args }

& git remote get-url origin *> $null
if ($LASTEXITCODE -eq 0) {
    $env:GIT_TERMINAL_PROMPT = '0'
    & git fetch origin $base --quiet 2>$null
    if ($LASTEXITCODE -ne 0) { "WARNING: fetch of '$base' failed; the ref may be outdated" }
}

& git rev-parse --verify --quiet "refs/remotes/origin/$base" *> $null
if ($LASTEXITCODE -eq 0) {
    $ref = "origin/$base"
} else {
    & git rev-parse --verify --quiet "$base^{commit}" *> $null
    if ($LASTEXITCODE -eq 0) {
        $ref = $base
        "WARNING: '$base' only exists locally"
    } else {
        [Console]::Error.WriteLine("ERROR: base branch '$base' not found"); exit 1
    }
}

$mb = (& git merge-base $ref HEAD 2>$null)
if ($LASTEXITCODE -ne 0 -or -not $mb) { [Console]::Error.WriteLine("ERROR: no common ancestor with $ref (shallow clone?)"); exit 1 }

"REF=$ref ($(G log -1 --format='%h %s' $ref))"
"MERGE_BASE=$(G rev-parse --short $mb)"
"COMMITS=$(G rev-list --count "$mb..HEAD")"
"BEHIND=$(G rev-list --count "HEAD..$ref")"

'--- committed (status, file)'
G diff --name-status $mb HEAD
'--- working tree (status, file)'
G diff --name-status HEAD
'--- untracked'
G ls-files --others --exclude-standard
'--- files to review'
@(G diff --name-only --diff-filter=ACMR $mb) + @(G ls-files --others --exclude-standard) |
    Where-Object { $_ } | Sort-Object -Unique
