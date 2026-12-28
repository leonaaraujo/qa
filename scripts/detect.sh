#!/usr/bin/env bash
root=$(git rev-parse --show-toplevel 2>/dev/null) || root=$PWD
cd "$root" || exit 1

files=$({ git ls-files --cached --others --exclude-standard 2>/dev/null || find . -type f | sed 's#^\./##'; } |
  grep -vE '(^|/)(node_modules|vendor|dist|build|bin|obj|target|\.next|\.venv|venv|coverage)/')

section() { echo; echo "## $1"; }
match() { printf '%s\n' "$files" | grep -iE "$1" | head -n "${2:-30}"; }

section "languages (files per extension)"
printf '%s\n' "$files" | awk -F. '
  BEGIN {
    n = split("ts=typescript tsx=typescript js=javascript jsx=javascript mjs=javascript cjs=javascript vue=vue svelte=svelte py=python cs=csharp razor=csharp go=go java=java kt=kotlin kts=kotlin php=php rb=ruby rs=rust swift=swift dart=dart c=c h=c cpp=cpp hpp=cpp cc=cpp sql=sql sh=shell ps1=powershell scala=scala ex=elixir exs=elixir css=css scss=css html=html tf=terraform", pairs, " ")
    for (i = 1; i <= n; i++) { split(pairs[i], p, "="); lang[p[1]] = p[2] }
  }
  NF > 1 { e = tolower($NF); if (e in lang) count[lang[e]]++ }
  END { for (l in count) print count[l], l }' | sort -rn

section "manifests and build"
match '(^|/)(package\.json|pyproject\.toml|requirements[^/]*\.txt|setup\.py|go\.mod|pom\.xml|build\.gradle(\.kts)?|composer\.json|Gemfile|Cargo\.toml|pubspec\.yaml|Makefile|Taskfile\.ya?ml|Dockerfile)$|\.(sln|slnx|csproj)$'

section "lint, format and types"
match '(^|/)(\.eslintrc[^/]*|eslint\.config\.[cm]?[jt]s|\.prettierrc[^/]*|prettier\.config\.[^/]+|biome\.jsonc?|\.oxlintrc\.json|\.stylelintrc[^/]*|ruff\.toml|\.ruff\.toml|\.flake8|\.?pylintrc|mypy\.ini|\.golangci\.[a-z]+|stylecop\.json|Directory\.Build\.props|\.editorconfig|\.rubocop\.yml|phpstan\.neon[^/]*|\.php-cs-fixer[^/]*|checkstyle\.xml|detekt\.yml|\.swiftlint\.yml|analysis_options\.yaml|clippy\.toml|rustfmt\.toml|\.sqlfluff|\.shellcheckrc|tsconfig[^/]*\.json|setup\.cfg|tox\.ini)$'

section "tests (configuration)"
match '(^|/)((jest|vitest|playwright|cypress|karma|wdio)[^/]*\.config\.[^/]+|pytest\.ini|conftest\.py|phpunit\.xml[^/]*|\.rspec|[^/]+\.runsettings)$'
section "tests (sample of files)"
match '(_test\.(go|py|dart)|\.(test|spec)\.[cm]?[jt]sx?|(^|/)test_[^/]+\.py|Tests?\.(cs|java|kt|php|swift)|_spec\.rb)$' 8

section "quality, security and spelling"
match '(^|/)(sonar-project\.properties|\.codeclimate\.yml|\.codacy\.ya?ml|\.gitleaks\.toml|\.semgrep[^/]*|cspell\.json|\.cspell\.json|\.codespellrc|_typos\.toml)$'

section "i18n"
match '(^|/)(locales?|i18n|lang|translations|messages)/|\.(resx|po|arb|xliff)$' 10

section "API and component documentation"
match '(openapi|swagger)[^/]*\.(ya?ml|json)$|(^|/)\.storybook/|\.stories\.[a-z]+$' 10

section "telling dependencies in the manifests"
match '(^|/)(package\.json|pyproject\.toml|requirements[^/]*\.txt|go\.mod|pom\.xml|build\.gradle(\.kts)?|composer\.json|Gemfile|Cargo\.toml|pubspec\.yaml)$|\.csproj$' 40 |
  while IFS= read -r f; do
    grep -HnoiE 'next-intl|i18next|vue-i18n|go-i18n|@angular/localize|flutter_localizations|swagger[a-z/_-]*|swashbuckle[a-z.]*|nswag|openapi[a-z/_-]*|springdoc|swaggo|fastapi|drf-spectacular|storybook|eslint|prettier|biome|ruff|black|pylint|flake8|stylecop[a-z.]*|roslynator[a-z.]*|vitest|jest|playwright|cypress|pytest|xunit|nunit|coverlet[a-z.]*|"express"|"@nestjs/core"|gin-gonic/gin|flask|django|aspnetcore' "$f" 2>/dev/null |
      awk -F: '!seen[$1 FS tolower($3)]++ { print $1 ": " $3 }'
  done

section "guidelines, review and CI"
match '(^|/)(AGENTS\.md|CLAUDE\.md|GEMINI\.md|CONTRIBUTING\.md|STYLEGUIDE[^/]*|\.cursorrules|pull_request_template\.md)$|^\.(agents|claude)/skills/.*(review|qa)[^/]*/.*\.md$|^\.github/copilot-instructions\.md$|^\.github/workflows/|(^|/)(\.gitlab-ci\.yml|azure-pipelines\.yml|Jenkinsfile|bitbucket-pipelines\.yml)$'
