---
name: qa
description: Quality review of the changes that are not merged yet, for any project and stack — build, lint, style, tests and coverage, security, dead code, outdated comments and docs, typos, i18n, API and component documentation, error handling patterns. `/qa setup` configures the project (languages, linters, guidelines, code quality, tests, i18n, Swagger/OpenAPI, Storybook) and `/qa` reviews the branch against a base, presents the numbered findings before any fix, fixes what you choose and closes with a final result. Use when the user runs /qa, asks to review the branch or the new code before a pull request, to "run QA", or to set up or change the project's quality rules.
argument-hint: "[setup | <base-branch>]"
---

# /qa — quality of the changes before merging

A gate before the pull request, for any project. Nothing here assumes a language or a tool: what
applies to the project is in the configuration created by `/qa setup`. Every finding points to
`file:line` and says what breaks if it stays as it is.

Talk to the user in their own language. The questions and templates below are written in English;
translate them as needed. The report follows `report_language`.

This skill is written for any AI agent that reads skills from `.agents/skills/`. Two conventions
apply throughout:

- **Asking the user.** "Ask" means a tool that shows a question with options and returns the
  choice, with multiple choice where it says so. Use whichever the agent has (for example
  `AskUserQuestion`, where it exists). An agent without one asks in plain text with numbered
  options and waits for the answer.
- **Invoking.** `/qa` and `/qa setup` are the slash commands of agents that have them. Elsewhere, the
  person says "run qa" or "qa setup", and the argument is whatever follows.

## Principles

- **Run it, never infer it.** A check that did not run shows up as "not verified", with the reason.
  Never as passed.
- **Only what the branch changed.** Legacy projects often carry hundreds of old warnings; mixing
  them into the report hides what the person just introduced.
- **The project's rules win.** The agent instruction files (`AGENTS.md`, or the tool's own such as
  `CLAUDE.md` or `GEMINI.md`), `CONTRIBUTING`, permissions and hooks take precedence over this skill. A blocked command is not worked around: it becomes "not
  verified".
- **Nothing changes without the person's choice**, and the skill never commits, pushes, opens a
  pull request or merges.
- **No secrets** in configuration, report or copied output: record the name of the environment
  variable, not its value.

## Phase 0 — Context and mode

The scripts are in `scripts/`, next to this file, each in two versions with the same output:
`name.sh` (Bash) and `name.ps1` (PowerShell). Use the skill's base directory (`<skill>`) and run them
from inside the project.

**Which version to run.** Prefer Bash. Pick once, at the start, and use the same one for every
script in the run:

1. Bash, if it works: `bash --version` runs **and** is not the WSL launcher (on Windows,
   `C:\Windows\System32\bash.exe` and `...\WindowsApps\bash.exe` start WSL, a different
   environment from the project's Windows git; Git Bash is the one to use). macOS and Linux
   always qualify.
2. Otherwise PowerShell: `pwsh` if it exists, else `powershell` (Windows PowerShell 5.1 is enough).

```bash
bash <skill>/scripts/context.sh
```
```powershell
pwsh -NoProfile -File <skill>/scripts/context.ps1
# without pwsh:  powershell -NoProfile -ExecutionPolicy Bypass -File <skill>/scripts/context.ps1
```

Everything below that says "run `scripts/x.sh`" means the version chosen here. The projects
configuration and history are shared: both versions compute the same project key, so switching
between them keeps the setup. If the execution policy or the permissions block a script, do not
change the policy for the machine: report the check as "not verified" and say why.

It reports the project root, where the configuration is (`CONFIG`), where the personal history is
kept (`STATE`) and the branches that are candidates for the base. Configurations live in `.agents/qa/`;
`CONFIG_IS_LEGACY=yes` means the one found is in the older `.claude/qa/` location: use it as is, and
say that the setup can move it to `.agents/qa/`.

| Situation | What to do |
|---|---|
| argument is `setup` | read `references/setup.md` and follow it; the review does not run along with it |
| `CONFIG=none` | explain that the project is not configured yet and ask whether to run the setup now |
| not a git repository | say there is no way to know what is new, and stop |
| configuration found | read the JSON and go to Phase 1 |

## Phase 1 — Base and scope

**Ask for the base every time**: *"Which branch is the base for your changes?"*. Options, in this order, up to 4: the ones used before (`base_history` in `STATE`, most
recent first and labeled as such), then the candidates found by `context.sh`. Any other branch goes
through "Other" (or, in plain text, whatever the person types). If the person already passed the branch as an argument (`/qa develop`), that is
the answer. If there is only one candidate and no history, offer it along with the remote's default
branch, or confirm it in plain text.

Store the choice at the start of `base_history` in `STATE` (no duplicates, at most 5):

```json
{ "base_history": ["develop", "main"] }
```

```bash
bash <skill>/scripts/scope.sh <branch>
```
(or `scope.ps1 <branch>`, as chosen in Phase 0)

It prints the ref used, the merge base and the files: committed, in the working tree and new
untracked ones. Read the warnings (fetch failed, local-only ref, branch behind the base) and repeat
them in the report. Review the changed files; if the branch removes or renames a symbol, include
whoever used it. Skip generated files, vendored code and lockfiles when reading (the lockfile only
matters for dependencies). Empty scope: say so and stop.

If the scope contains a language that is neither in `languages` nor in `ignored_languages`, ask
whether it should be evaluated from now on and update the configuration.

## Phase 2 — Mechanical checks

Run the configured commands in **check mode** (no `--fix` or `--write`), in this order. Keep going
if a step fails, unless the next ones depend on it.

1. build / compile / transpile and type checking;
2. linters and formatters of each language;
3. tests with coverage;
4. security: vulnerable dependencies and secrets;
5. spelling, API and component documentation (generate or validate), if configured;
6. code quality tool (SonarQube etc.), if configured.

- When the tool accepts files, pass only the ones in scope. When it only runs on the whole project,
  run it on everything and filter the output to the scope.
- A failure that seems to predate the branch: confirm it (the file is not in scope, or the code was
  not touched) and record it under "Out of scope". When in doubt, report it.
- A suite marked `"run": "ask"` (e2e, integration, anything that touches an external service or a
  database) only runs after confirmation, stating against which environment.
- A command that generates a versioned file (e.g. regenerating the OpenAPI spec): compare on a
  temporary copy, or check `git status` afterwards and revert what the command itself changed,
  saying so.
- A tool that sends code to an external server only runs if the configuration authorizes it.
- Missing or broken command: "not verified", with the error. Do not install anything here; suggest
  `/qa setup`.

A build, test or lint failure in the branch's code is CRITICAL and goes to the top.

## Phase 3 — Reading review

Read `references/dimensions.md` and go through the dimensions on the files in scope, together with
the documents in `guidelines` and the `project_rules` from the configuration. Skip a dimension that
does not apply (i18n in a project without i18n).

If the scope is larger than about 30 files and the agent supports subagents, the reading can be split
among them by area, each
one with the base, the file list and the rules; confirm their findings before reporting them.

## Phase 4 — Classify

| Category | What goes here | Rule of thumb |
|---|---|---|
| 🔴 **CRITICAL** | build, test or lint failing; wrong data or calculation; business rule changed without authorization; security flaw; broken contract; documentation or comment that lies; code without the required test | does not ship like this |
| 🟠 **WARNING** | performance, code smell, duplication, incomplete documentation, non-standard error, hardcoded text that should use i18n, security doubt with no demonstrated exploit | ships, but someone pays later |
| 🔵 **FORMATTING** | typo, naming, redundant comment, style | mechanical, low risk |

The configuration may change the severity (`severity_overrides`). Confirm every item by reading the
code. A doubt goes as WARNING, stating that it is a doubt. No findings is a legitimate result.

## Phase 5 — Findings report

In the `report_language`. This report is presented **before asking which fixes to apply**, so the
person sees every finding grouped by severity and knows what each number refers to. Numbering is
continuous across sections, because it is the number the person types later. An empty section is
shown as clean.

```
## QA — <branch> · <N> files · base: <ref> (<hash>)

| Check | Result |
|---|---|
| Build | ✅ |
| Lint (eslint, prettier) | ❌ 3 errors |
| Tests + coverage | ✅ 214 passed · new lines 82% (minimum 100%) |
| Security | ⚠️ not verified: gitleaks not installed |

### 🔴 CRITICAL (1)
1. **No test for a canceled order** — `src/orders/total.ts:88`
   The discount is applied to a canceled order and no test covers the case.
   → Fix: a case in `total.spec.ts` and a guard before the discount.

### 🟠 WARNING (0) — clean

### 🔵 FORMATTING (1)
2. **Typo** — `src/orders/total.ts:12` · "recieve". → Fix: "receive".

_Not verified:_ security (gitleaks missing).
_Out of scope:_ 2 old lint warnings in `src/legacy/`.
```

## Phase 6 — Confirm the fixes

Only after showing the Phase 5 findings report, ask with multiple choice: *"Which items should I
fix?"*, one option per category that has items, with the count in the label. The question says
that, to pick individual items, just use "Other" and type the numbers (`1, 3`). If only one
category has items, offer "Fix all" and "Fix nothing". With no findings, go to Phase 7.

When applying:
- follow the report order;
- a missing test must **fail before** the fix, when it is a bug fix;
- formatter and `--fix` only on the files in scope, so the whole project is not reformatted;
- an item that depends on a decision (business rule, contract, new dependency) is not decided
  alone: say what needs to be decided;
- do not make a check pass by disabling a rule, skipping a test or lowering the coverage minimum;
- at the end, run the affected checks again. A fix that breaks something else is corrected or
  undone, and that is stated.

## Phase 7 — Final result report

After applying (or skipping) the chosen fixes, always close with this second report — separate
from the Phase 5 findings report — even if nothing was fixed, in the `report_language`:

```
## QA final — <branch> · <N> files · base: <ref> (<hash>)

| Check | Result |
|---|---|
| Build | ✅ |
| Lint (eslint, prettier) | ✅ |
| Tests + coverage | ✅ 214 passed · new lines 100% |
| Security | ✅ |

## Summary
**Fixed:** 1, 2 — what changed in each
**Files changed now:** list (git diff --stat of what this run touched)
**Left as is:** 3 (not chosen)
**Needs manual action:** what, where and how
**Went wrong or differently than expected:** an attempt that failed, a check that did not run, an
item that turned out to be a false positive, a side effect
**Final state:** build ✅ · lint ✅ · tests ✅ · coverage 100%
**Pending commit:** yes — nothing was committed
```

In the final report, the checks table shows the result after the fixes. A line with no content says
"nothing".
