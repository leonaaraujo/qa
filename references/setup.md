# /qa setup — configure the project

Runs the first time and whenever something needs to change. Ask the way `SKILL.md` describes: with the agent's question tool, or in plain text with numbered options.

## How to ask

- Detect before asking: the person confirms, they do not fill in a form.
- The tool accepts up to 4 questions per call and 2 to 4 options each. Group what belongs to the
  same subject. With more than 4 candidates, show the full list in text and offer the most likely
  ones, leaving "Other" for the rest, or split it into more than one question. Never drop an item
  silently.
- The recommended option comes first, with "(Recommended)", and what the project already uses is
  always the recommendation.
- Every step accepts "don't use".
- Installing a dependency, creating or changing a project file: show the commands and the content,
  and only run after confirmation. If declined, record it as pending.

## Running it again

If a configuration already exists, show the current summary and ask what to change (languages and
linters / guidelines and quality / tests and coverage / i18n and documentation). Repeat only the
chosen steps and keep the rest. Point out what changed in the project since the last setup (new
language, removed config file).

## Step 0 — Detect and read

```bash
bash <skill>/scripts/detect.sh
```
(or `detect.ps1`, in the version chosen in Phase 0 of `SKILL.md`)

Also read the manifests it lists, the CI files, the `Makefile`/`Taskfile`/`scripts` and the rule
documents. CI is the best source for the real commands. If the project already has its own review
skill or checklist (e.g. `.agents/skills/*review*` or `.claude/skills/*review*`), offer to include it in `project_rules`, so the
specific rules are not lost. For a monorepo, configure each part with its own `dir`.

Tool suggestions by language are in `references/tools.md`.

## Step 1 — Languages

List the detected ones (with the file count) and ask which to evaluate (`multiSelect`). The declined
ones go to `ignored_languages`, so they are not asked about on every run.

## Step 2 — Linters and formatters

For each language, suggest the popular ones, allowing more than one. Avoid overlapping tools that
fight each other (e.g. Ruff already replaces Flake8 and Black in most cases) and say so.

## Step 3 — Linter configuration

For each chosen one, check whether there is a configuration file. If not, propose a default. Before
creating it, warn that a new rule set may flag a lot in the existing code; `/qa` only reports the
branch's scope.

## Step 4 — Style and guidelines

Ask only the style questions that the chosen configuration leaves open (base guide, quotes,
semicolons, line width, indentation, `var`, nullability). `.editorconfig` and the existing code
already answer part of it: confirm instead of asking from scratch.

Then the project's code standard: point to existing documents, adopt a well-known guide (Effective
Go, PEP 8, Airbnb, .NET conventions) or follow what the code already does. Also ask the language for
identifiers, comments and messages, and the comment policy.

## Step 5 — Code quality

A dedicated tool (SonarQube/SonarCloud, CodeClimate, Codacy), the language's own tooling (.NET
analyzers, `go vet`, mypy) or evaluation by the agent. They can be combined. For Sonar and similar:
URL, project key, **name** of the environment variable holding the token, and whether sending the
code to the server is authorized on each run.

## Step 6 — Tests

Check what exists. With no tests, ask which suites to use (unit, component, integration, e2e,
contract) and suggest a tool per language. For each suite, record the command and whether it runs on
its own (`"run": "auto"`) or asks for confirmation (`"run": "ask"`, for what touches a real
environment or a database, or takes very long).

Coverage: the default is that all new or changed code has tests (`new_code: 100`). Ask whether that
applies or another minimum, and what is excluded (generated code, bootstrap, DTOs).

## Step 7 — Test configuration

As in step 3: with no configuration file, propose a default, including coverage output. After
creating the first one, run it once to prove it works.

## Step 8 — Internationalization

Does the project have i18n, will it have it, or does it not need it? If it has it: library, where
the files are, required languages, what is exempt (logs, internal errors). If it needs it and has
none: choose a dependency, a format (JSON, `.resx`, `.po`, ICU) or an internal module. Rolling it
out across the project is a separate task; the setup only records the decision and, if asked,
creates the base.

## Step 9 — API documentation

Only if there is or will be an API. With no documentation, suggest the Swagger/OpenAPI generator for
the language. Record whether it is generated from code or written by hand, the file and the command
that generates or validates it.

## Step 10 — Component documentation

Only for projects with UI components. Storybook or an equivalent; record the build command and
whether every new component needs a story.

## Step 11 — Everything else

- **Build commands** and type checking, one per part of the project.
- **Security:** dependency audit (`npm audit`, `govulncheck`, `pip-audit`,
  `dotnet list package --vulnerable`), secrets (gitleaks), static analysis (semgrep).
- **Spelling:** cspell, codespell, typos or just the agent; domain terms to accept.
- **Report language** (default: the language of the conversation).
- **Severity:** anything that should be more or less severe in this project.
- **Where to save:** in the project (`.agents/qa/qa.json`, goes into git and the team shares it) or
  only on this machine (`~/.agents/qa/projects/<key>/qa.json`). If saved in the project and
  `.gitignore` excludes `.agents/`, warn and propose `!.agents/qa/`. If `context.sh` reported
  `CONFIG_IS_LEGACY=yes`, offer to move the file from `.claude/qa/` to the same place under `.agents/qa/`
  (copy, then remove the old one after confirming); never do it silently.

Ask whatever else the project calls for (database and migrations, accessibility, API
compatibility, environments that must not be touched).

## Save

Use the paths from `context.sh`: `LOCAL_CONFIG` for the machine, `PROJECT_CONFIG` for the project.
Show the summary before writing. Example (include only what applies):

```json
{
  "version": 1,
  "updated_at": "YYYY-MM-DD",
  "report_language": "en-US",
  "languages": [
    {
      "name": "typescript",
      "dir": "frontend",
      "build": ["npm run build"],
      "typecheck": ["npx tsc --noEmit"],
      "lint": [
        { "tool": "eslint", "config": "eslint.config.mjs", "check": "npx eslint {files}", "fix": "npx eslint --fix {files}" },
        { "tool": "prettier", "config": ".prettierrc", "check": "npx prettier --check {files}", "fix": "npx prettier --write {files}" }
      ],
      "tests": [
        { "suite": "unit", "tool": "vitest", "config": "vitest.config.ts", "command": "npx vitest run --coverage", "run": "auto" },
        { "suite": "e2e", "tool": "playwright", "command": "npx playwright test", "run": "ask" }
      ]
    }
  ],
  "ignored_languages": ["shell"],
  "coverage": { "new_code": 100, "exclude": ["**/*.gen.*"] },
  "guidelines": ["AGENTS.md", "docs/code-style.md"],
  "project_rules": [".agents/skills/code-review/SKILL.md"],
  "style": { "comments": "only the non-obvious", "identifiers": "en", "messages": "en-US" },
  "quality": { "mode": "agent" },
  "security": ["npm audit --audit-level=high", "gitleaks detect --no-banner"],
  "spelling": { "tool": "agent", "allow": [] },
  "i18n": { "status": "none" },
  "api_docs": { "status": "openapi", "file": "docs/openapi.yaml", "check": "npx @redocly/cli lint docs/openapi.yaml" },
  "component_docs": { "status": "none" },
  "severity_overrides": {},
  "pending": ["install gitleaks"]
}
```

`{files}` is replaced by the files in scope for that language, quoted, relative to `dir`.

## Wrap up

Run each configured command once to confirm it works (without the `ask` suites and without
auto-fix). A command failing because of configuration is adjusted now; a failure in the code is
recorded. Finish with: what was saved and where, files created or dependencies installed (not
committed), pending items and the next step, `/qa`.
