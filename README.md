# /qa — a quality gate skill for AI agents

`/qa` reviews the changes you have not merged yet, in any project and stack, before you open a pull
request. You configure it once per project; after that it runs your checks, reads the new code,
reports what it found, fixes only what you choose and tells you what is left.

## Installation

The skill follows the open `SKILL.md` format and does not depend on any one tool. Copy this folder
to the skills directory that your AI agent reads, keeping the name `qa`:

| Where | Path |
|---|---|
| Every project (personal) | `~/.agents/skills/qa/SKILL.md` |
| One project, shared with the team through git | `<repository>/.agents/skills/qa/SKILL.md` |

Any agent that loads skills from `.agents/skills/` can use it. For an agent that reads another
folder, copy or link it there.

### Claude Code

Claude Code reads skills from `.claude/skills/` instead, so put the folder at `~/.claude/skills/qa/`
(personal) or `<repository>/.claude/skills/qa/` (project), or link it to the `.agents` one. Nothing
else changes: the configuration still lives in `.agents/qa/`. In Claude Code the commands below are
slash commands, and the skill asks its questions with the question tool the agent provides.

### Requirements

- An AI agent that supports skills (a folder with a `SKILL.md`)
- Git
- Bash (on Windows, Git Bash) or PowerShell 5.1 or later. The skill uses Bash when it works and
  falls back to PowerShell, with the same results

The linters, test runners and other tools are the ones your project uses. The setup suggests them
and only installs something after you confirm.

## Usage

| Command | What it does |
|---|---|
| `/qa setup` | Configures the project. Run it before the first review, and again whenever you want to change something |
| `/qa` | Asks for the base branch and reviews your changes |
| `/qa develop` | Same, with the base branch already given |

In an agent without slash commands, say "run qa", "qa setup" or "run qa against develop".
The skill talks to you in your own language.

## Setup

The skill detects what it can and asks you to confirm:

1. which languages to evaluate;
2. linters and formatters for each one;
3. linter configuration files, proposing a default when missing;
4. style choices and project guidelines;
5. code quality: a dedicated tool (such as SonarQube), the language's own tooling or the agent;
6. test suites and the coverage minimum;
7. test configuration files;
8. internationalization (i18n);
9. API documentation (Swagger / OpenAPI);
10. component documentation (such as Storybook);
11. build commands, security checks, spelling, report language and severity.

The configuration can live in the project (`.agents/qa/qa.json`, shared with your team through git)
or only on your machine (`~/.agents/qa/projects/<key>/qa.json`). If both exist, the project one is
used. The history of base branches is always kept on your machine.

Configurations saved by earlier versions in `.claude/qa/` are still read. The setup offers to move
them to `.agents/qa/`; nothing is moved without your confirmation.

## What a review covers

**Scope.** Commits that are not in the base branch, uncommitted changes and untracked files that are
not ignored. The base is read from `origin/<branch>` when it exists, so local commits that were not
pushed are reviewed too. Only the branch currently checked out is analyzed.

**Mechanical checks.** Build and type checking, linters and formatters, tests with coverage,
dependency and secret scanning, and whatever else you configured. A check that could not run is
reported as "not verified", never as passed.

**Reading review.** Business logic, architecture, naming, dead code, comments and documentation,
typos, security, error handling, silent failures, i18n, API and component documentation, test
coverage, performance, data and migrations, dependencies and code smells.

**Reports.** The review produces two separate reports: first, the numbered findings grouped as
CRITICAL, WARNING and FORMATTING, each with its count, `file:line` and a suggested fix, shown
before asking what to fix; then, after your choice is applied, a final report with the result of
the checks and a summary of what changed, what needs manual work and what went differently than
expected.

## Safety

- It never commits, pushes, opens a pull request or merges.
- It does not install dependencies or create project files without confirmation.
- Test suites marked to ask (end-to-end, integration, anything touching a real environment) only run
  after you confirm.
- Code is only sent to an external quality server if your configuration authorizes it.
- Secrets are not stored in the configuration: only the names of environment variables.

The configuration contains commands that the review runs. Read a `.agents/qa/qa.json` (or an older
`.claude/qa/qa.json`) that came with a repository you do not trust before running `/qa` in it.

## Files

```
qa/
├── SKILL.md              review flow
├── references/
│   ├── setup.md          setup steps and configuration format
│   ├── dimensions.md     what the reading review looks for
│   └── tools.md          suggested tools by language
├── scripts/
│   ├── context.sh / .ps1 finds the project, its configuration (.agents/qa, or the older .claude/qa) and candidate base branches
│   ├── detect.sh / .ps1  detects languages and tooling
│   └── scope.sh / .ps1   lists the changed files against the base
├── README.md
└── LICENSE.md
```

## Status

The Bash scripts have been tried on Windows with Git Bash. The PowerShell scripts have been tried on
Windows PowerShell 5.1, and their output was compared with the Bash ones (identical, including the
project key). Neither has been tried on macOS or Linux, and the PowerShell ones have not been tried on
PowerShell 7 (`pwsh`).
Reports of problems and contributions are welcome.

## License

[MIT](LICENSE.md) © 2026 Leona Araujo
