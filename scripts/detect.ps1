# PowerShell version of detect.sh: same output, for machines without bash.
# Works on Windows PowerShell 5.1 and PowerShell 7+. Keep this file ASCII-only.
$ErrorActionPreference = 'Continue'
try { [Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false) } catch { }

$root = $null
if (Get-Command git -ErrorAction SilentlyContinue) { $root = (& git rev-parse --show-toplevel 2>$null); if ($LASTEXITCODE -ne 0) { $root = $null } }
if (-not $root) { $root = (Get-Location).ProviderPath }
Set-Location -LiteralPath $root

$raw = $null
if (Get-Command git -ErrorAction SilentlyContinue) {
    $raw = @(& git -c core.quotepath=off ls-files --cached --others --exclude-standard 2>$null)
    if ($LASTEXITCODE -ne 0) { $raw = $null }
}
if ($null -eq $raw) {
    $len = $root.TrimEnd('\', '/').Length + 1
    $raw = @(Get-ChildItem -LiteralPath $root -Recurse -File -Force -ErrorAction SilentlyContinue | ForEach-Object { $_.FullName.Substring($len) -replace '\\', '/' })
}
$files = @($raw | Where-Object { $_ -and $_ -cnotmatch '(^|/)(node_modules|vendor|dist|build|bin|obj|target|\.next|\.venv|venv|coverage)/' })

function Section([string]$Title) { ''; "## $Title" }
function Match-Files([string]$Pattern, [int]$Max = 30) {
    $files | Where-Object { [regex]::IsMatch($_, $Pattern, 'IgnoreCase') } | Select-Object -First $Max
}

Section 'languages (files per extension)'
$lang = @{}
foreach ($pair in ('ts=typescript tsx=typescript js=javascript jsx=javascript mjs=javascript cjs=javascript vue=vue svelte=svelte py=python cs=csharp razor=csharp go=go java=java kt=kotlin kts=kotlin php=php rb=ruby rs=rust swift=swift dart=dart c=c h=c cpp=cpp hpp=cpp cc=cpp sql=sql sh=shell ps1=powershell scala=scala ex=elixir exs=elixir css=css scss=css html=html tf=terraform' -split ' ')) {
    $kv = $pair -split '='; $lang[$kv[0]] = $kv[1]
}
$count = @{}
foreach ($f in $files) {
    $i = $f.LastIndexOf('.')
    if ($i -lt 0) { continue }
    $e = $f.Substring($i + 1).ToLower()
    if ($lang.ContainsKey($e)) { $count[$lang[$e]] = 1 + [int]$count[$lang[$e]] }
}
$count.GetEnumerator() | Sort-Object @{ Expression = { $_.Value }; Descending = $true }, @{ Expression = { $_.Key }; Descending = $true } |
    ForEach-Object { '{0} {1}' -f $_.Value, $_.Key }

Section 'manifests and build'
Match-Files '(^|/)(package\.json|pyproject\.toml|requirements[^/]*\.txt|setup\.py|go\.mod|pom\.xml|build\.gradle(\.kts)?|composer\.json|Gemfile|Cargo\.toml|pubspec\.yaml|Makefile|Taskfile\.ya?ml|Dockerfile)$|\.(sln|slnx|csproj)$'

Section 'lint, format and types'
Match-Files '(^|/)(\.eslintrc[^/]*|eslint\.config\.[cm]?[jt]s|\.prettierrc[^/]*|prettier\.config\.[^/]+|biome\.jsonc?|\.oxlintrc\.json|\.stylelintrc[^/]*|ruff\.toml|\.ruff\.toml|\.flake8|\.?pylintrc|mypy\.ini|\.golangci\.[a-z]+|stylecop\.json|Directory\.Build\.props|\.editorconfig|\.rubocop\.yml|phpstan\.neon[^/]*|\.php-cs-fixer[^/]*|checkstyle\.xml|detekt\.yml|\.swiftlint\.yml|analysis_options\.yaml|clippy\.toml|rustfmt\.toml|\.sqlfluff|\.shellcheckrc|tsconfig[^/]*\.json|setup\.cfg|tox\.ini)$'

Section 'tests (configuration)'
Match-Files '(^|/)((jest|vitest|playwright|cypress|karma|wdio)[^/]*\.config\.[^/]+|pytest\.ini|conftest\.py|phpunit\.xml[^/]*|\.rspec|[^/]+\.runsettings)$'
Section 'tests (sample of files)'
Match-Files '(_test\.(go|py|dart)|\.(test|spec)\.[cm]?[jt]sx?|(^|/)test_[^/]+\.py|Tests?\.(cs|java|kt|php|swift)|_spec\.rb)$' 8

Section 'quality, security and spelling'
Match-Files '(^|/)(sonar-project\.properties|\.codeclimate\.yml|\.codacy\.ya?ml|\.gitleaks\.toml|\.semgrep[^/]*|cspell\.json|\.cspell\.json|\.codespellrc|_typos\.toml)$'

Section 'i18n'
Match-Files '(^|/)(locales?|i18n|lang|translations|messages)/|\.(resx|po|arb|xliff)$' 10

Section 'API and component documentation'
Match-Files '(openapi|swagger)[^/]*\.(ya?ml|json)$|(^|/)\.storybook/|\.stories\.[a-z]+$' 10

Section 'telling dependencies in the manifests'
$tell = [regex]::new('next-intl|i18next|vue-i18n|go-i18n|@angular/localize|flutter_localizations|swagger[a-z/_-]*|swashbuckle[a-z.]*|nswag|openapi[a-z/_-]*|springdoc|swaggo|fastapi|drf-spectacular|storybook|eslint|prettier|biome|ruff|black|pylint|flake8|stylecop[a-z.]*|roslynator[a-z.]*|vitest|jest|playwright|cypress|pytest|xunit|nunit|coverlet[a-z.]*|"express"|"@nestjs/core"|gin-gonic/gin|flask|django|aspnetcore', 'IgnoreCase')
foreach ($f in @(Match-Files '(^|/)(package\.json|pyproject\.toml|requirements[^/]*\.txt|go\.mod|pom\.xml|build\.gradle(\.kts)?|composer\.json|Gemfile|Cargo\.toml|pubspec\.yaml)$|\.csproj$' 40)) {
    $seen = @{}
    try { $lines = [System.IO.File]::ReadAllLines((Join-Path $root $f)) } catch { continue }
    foreach ($line in $lines) {
        foreach ($m in $tell.Matches($line)) {
            $k = $m.Value.ToLower()
            if (-not $seen.ContainsKey($k)) { $seen[$k] = $true; '{0}: {1}' -f $f, $m.Value }
        }
    }
}

Section 'guidelines, review and CI'
Match-Files '(^|/)(AGENTS\.md|CLAUDE\.md|GEMINI\.md|CONTRIBUTING\.md|STYLEGUIDE[^/]*|\.cursorrules|pull_request_template\.md)$|^\.(agents|claude)/skills/.*(review|qa)[^/]*/.*\.md$|^\.github/copilot-instructions\.md$|^\.github/workflows/|(^|/)(\.gitlab-ci\.yml|azure-pipelines\.yml|Jenkinsfile|bitbucket-pipelines\.yml)$'
