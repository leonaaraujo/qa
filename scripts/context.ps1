# PowerShell version of context.sh: same output, for machines without bash.
# Works on Windows PowerShell 5.1 and PowerShell 7+. Keep this file ASCII-only (5.1 reads BOM-less files as ANSI).
$ErrorActionPreference = 'Continue'
try { [Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false) } catch { }

function Get-PosixCksum([byte[]]$Data) {
    # POSIX cksum (CRC with polynomial 0x04C11DB7 plus the length), the same number `cksum` prints in bash.
    $mask = [uint64]4294967295; $top = [uint64]2147483648; $poly = [uint64]79764919
    $tbl = New-Object 'uint64[]' 256
    for ($i = 0; $i -lt 256; $i++) {
        $c = [uint64]$i -shl 24
        for ($j = 0; $j -lt 8; $j++) {
            if ($c -band $top) { $c = (($c -shl 1) -bxor $poly) -band $mask } else { $c = ($c -shl 1) -band $mask }
        }
        $tbl[$i] = $c
    }
    $crc = [uint64]0
    foreach ($b in $Data) { $crc = (($crc -shl 8) -band $mask) -bxor $tbl[[int](($crc -shr 24) -bxor [uint64]$b) -band 255] }
    $n = [uint64]$Data.Length
    while ($n -gt 0) { $crc = (($crc -shl 8) -band $mask) -bxor $tbl[[int](($crc -shr 24) -bxor ($n -band 255)) -band 255]; $n = $n -shr 8 }
    return (($crc -bxor $mask) -band $mask)
}

if (-not (Get-Command git -ErrorAction SilentlyContinue)) { 'GIT=no'; exit 0 }
$root = (& git rev-parse --show-toplevel 2>$null)
if ($LASTEXITCODE -ne 0 -or -not $root) { 'GIT=no'; exit 0 }
Set-Location -LiteralPath $root

# The key comes from the remote (same across clones and worktrees); without one, from the common git dir.
$url = (& git config --get remote.origin.url 2>$null)
$id = ''
if ($url) {
    $id = ([string]$url).Trim()
    $id = $id -creplace '^[a-z+]+://', ''
    $id = $id -creplace '^[^/@]*@', ''
    $id = $id -creplace '\.git/?$', ''
}
if (-not $id) {
    # bash prints this path in the Git Bash style (/c/Users/...), so the key matches across both shells
    $p = (Resolve-Path -LiteralPath (& git rev-parse --git-common-dir)).ProviderPath -replace '\\', '/'
    if ($p -match '^([A-Za-z]):(.*)$') { $p = '/' + $Matches[1].ToLower() + $Matches[2] }
    $id = $p
}
$base = ($id.TrimEnd('/') -split '/')[-1]
$sb = New-Object System.Text.StringBuilder
foreach ($b in [System.Text.Encoding]::UTF8.GetBytes($base)) {   # tr works byte by byte
    $ch = [char]$b
    if ($b -lt 128 -and ($ch -match '[A-Za-z0-9._-]' -or $b -eq 10)) { [void]$sb.Append($ch) } else { [void]$sb.Append('-') }
}
$key = '{0}-{1}' -f $sb.ToString(), (Get-PosixCksum ([System.Text.Encoding]::UTF8.GetBytes($id)))

# Canonical location: `.agents/` (any agent that reads skills from `.agents/skills/`).
# The older `.claude/` location is still read when the new one has nothing, so existing setups keep working.
$h = if ($env:HOME) { $env:HOME } else { $HOME }
$h = $h -replace '\\', '/'
$homeDir = "$h/.agents/qa/projects/$key"
$legacyHomeDir = "$h/.claude/qa/projects/$key"
$rootFwd = $root -replace '\\', '/'
$projectConfig = "$rootFwd/.agents/qa/qa.json"
$localConfig = "$homeDir/qa.json"
$legacyProjectConfig = "$rootFwd/.claude/qa/qa.json"
$legacyLocalConfig = "$legacyHomeDir/qa.json"

# Precedence, last wins: personal (legacy, new), then project (legacy, new).
$config = 'none'; $legacy = 'no'
if (Test-Path -LiteralPath $legacyLocalConfig -PathType Leaf) { $config = $legacyLocalConfig; $legacy = 'yes' }
if (Test-Path -LiteralPath $localConfig -PathType Leaf) { $config = $localConfig; $legacy = 'no' }
if (Test-Path -LiteralPath $legacyProjectConfig -PathType Leaf) { $config = $legacyProjectConfig; $legacy = 'yes' }
if (Test-Path -LiteralPath $projectConfig -PathType Leaf) { $config = $projectConfig; $legacy = 'no' }

$state = "$homeDir/state.json"
$stateRead = $state
if (-not (Test-Path -LiteralPath $state -PathType Leaf) -and (Test-Path -LiteralPath "$legacyHomeDir/state.json" -PathType Leaf)) { $stateRead = "$legacyHomeDir/state.json" }

[void](New-Item -ItemType Directory -Force -Path $homeDir)

'GIT=yes'
"ROOT=$rootFwd"
"BRANCH=$(& git branch --show-current)"
"CONFIG=$config"
"CONFIG_IS_LEGACY=$legacy"
"PROJECT_CONFIG=$projectConfig"
"LOCAL_CONFIG=$localConfig"
"STATE=$state"
if (Test-Path -LiteralPath $stateRead -PathType Leaf) {
    $txt = [System.IO.File]::ReadAllText($stateRead, [System.Text.Encoding]::UTF8) -replace "`n", ''
    "STATE_CONTENT=$txt"
}
$def = (& git symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>$null)
"DEFAULT_BRANCH=$($def -replace '^origin/', '')"
'CANDIDATES:'
& git for-each-ref --format='%(refname)' refs/heads refs/remotes/origin |
    ForEach-Object { $_ -replace '^refs/heads/', '' -replace '^refs/remotes/origin/', '' } |
    Where-Object { $_ -imatch '^(develop|dev|development|homolog|approval|qa|stage|staging|prod|production|main|master)$' } |
    Sort-Object -Unique
