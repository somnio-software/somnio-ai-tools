# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repo is

`somnio-ai-tools` ships AI-agent **skills**, **agent rules**, **hooks**, and **plugins** for Claude Code, Cursor, and 40+ other agents — plus the **Somnio CLI** (a Dart tool) that installs them and runs multi-step audits from the terminal. Skills/rules are plain markdown; the CLI is the only compiled code.

## Repository layout

| Path | What lives here |
|------|-----------------|
| `cli/` | The Somnio CLI — a Dart 3 package (`pubspec.yaml`, `bin/somnio.dart`). The only real codebase. |
| `skills/` | Markdown skill bundles (one dir each: `SKILL.md` + `references/` + `assets/`). Distributed via the Somnio CLI. |
| `agent-rules/` | Canonical coding-standard rules (`rules/<stack>/*.md`) + generated per-agent adapters (`adapters/`). |
| `commands/`, `hooks/` | Claude Code slash-command markdown and shell hooks (e.g. `hooks/work-log-stop.sh`). |
| `plugins/`, `.claude-plugin/` | Claude Desktop App (Cowork) plugin packages + `marketplace.json`. |
| `docs/` | Source-of-truth docs. **`docs/architecture.md` is the best deep-dive — read it before non-trivial CLI work.** |

## CLI development (all commands run from `cli/`)

```bash
dart pub get                                # install deps
dart analyze                                # static analysis (must pass)
dart test                                   # all tests
dart test test/src/runner/plan_parser_test.dart   # single test file
dart test --coverage                        # with coverage
dart run bin/somnio.dart <args>             # run CLI locally
dart pub global activate --source path .    # install local build globally
```

There is no build step — Dart runs from source. CI gate is `dart analyze` + `dart test`.

### Version bumps

The version lives in **two** places that must stay in sync: `cli/pubspec.yaml` and `cli/lib/src/version.dart` (`packageVersion`). Update both, and add an entry to `cli/CHANGELOG.md`. An unreleased version gets one bump and one entry, fixes to an unmerged change go into its own PR, and PRs merge in version order — see [Version Management](docs/contributing.md#version-management).

## CLI architecture (the big picture)

The CLI is **data-driven**: agents and skills are declared as config/registry entries, not as branching code paths. Adding support is almost always a single registry edit, no new code paths.

- **Two registries are the spine:**
  - `cli/lib/src/content/skill_registry.dart` — every installable `SkillBundle` (paths to its `SKILL.md`, references, assets).
  - `cli/lib/src/agents/agent_registry.dart` — every supported agent as an `AgentConfig` (binary, prompt style, install format, models, token parser).
- **Flow:** `content_loader` reads a skill's markdown → a **transformer** (`transformers/`, one per install format: `skillDir`/Claude, `singleFile`/Cursor, `workflow`, `markdown`) reshapes it for the target agent → an **installer** (`installers/`) writes it to the agent's path (`~/.claude/skills/`, etc.).
- **Runner** (`runner/`) powers `somnio run <alias>`: validates project type → runs pre-flight shell steps (no AI) → resolves an AI CLI → `plan_parser` extracts ordered steps from the `SKILL.md` "Rule Execution Order" section → `step_executor` spawns a **fresh AI CLI process per step** (deliberate: 13-step audits would overflow one context window) → artifacts land in `./reports/.artifacts/<skill-name>/`, final report in `./reports/<YYYY-MM-DD>-<project>-<skill-name>.md`.
- **Workflow** subsystem (`workflow/`) — separate engine for custom multi-step pipelines with wave-based parallel execution (`workflow_wave_planner.dart`).
- Commands are registered in `cli/lib/src/cli_runner.dart` (`SomnioCliRunner`); one class per command in `commands/`.

### Extension points (where to add things)

- **New skill:** scaffold with `somnio add <framework>`, or manually create `skills/<name>/{SKILL.md,references,assets}` and register a `SkillBundle` in `skill_registry.dart`.
- **New agent:** add one `AgentConfig` to `agent_registry.dart` (and its `agents` list). No other files change.
- **New CLI command:** add a `Command` class in `commands/` and `addCommand(...)` it in `cli_runner.dart`.

## Agent rules (`agent-rules/`)

`rules/<stack>/*.md` (dart, django, fastapi, flask, flutter, functions, nestjs, python, react, typescript) are the **single source of truth**. Adapters under `adapters/` (claude, cursor, antigravity, copilot, codex, windsurf) are **generated — never edit them directly**. After editing a rule, regenerate:

```bash
cd agent-rules
python3 scripts/generate.py                 # all adapters
python3 scripts/generate.py --only claude   # one target
```

> Note: `CONTRIBUTING.md` still references `npm run generate` / `generate.js`; the actual generator is `python3 scripts/generate.py`. To make an adapter installable via `somnio rules install`, also register it in `cli/lib/src/content/agent_rule_registry.dart`.

## Skill file format

Each `SKILL.md` starts with YAML frontmatter (`name`, `description`, `allowed-tools`). The `description` doubles as the agent's trigger detection — it lists the phrases that activate the skill, so keep it specific. For runner-executed audits, the step order comes from the "Rule Execution Order" section, with each step mapping to a file in `references/`.

## Conventions

- **Commits:** every commit written on a branch takes its message from the `git-commit-format` skill (`skills/git-commit-format/SKILL.md`): Conventional Commits title, past-tense bullets, no `Co-Authored-By`, `Signed-off-by` or AI attribution trailers. Merge commits git generates and squash commits, whose message comes from the PR title and body, are outside this rule. **Branches:** `{type}/{TICKET}_{description}`. **PRs:** Conventional Commits title, no AI attribution. (Dedicated `git-branch-format` / `git-pr-format` skills exist for these.)
- Markdown skills should not invent data — audits are explicitly evidence-based; the same applies when authoring skill instructions.
- **No real project names — this repository is public.** Never write the name of a real client, product, project or repository (nor its GitHub org/repo path, npm scope, Drive folder, Slack channel, or figures from its runs such as finding counts) in anything committed or posted here: skills, references, docs, `CHANGELOG.md`, tests, fixtures, commit messages, PR titles and bodies, review comments. Use placeholders instead — `example-org/sample-app` (key `sample-app`, npm scope `@sample/`), `example-org/billing-api`, `example-org/mobile-app` — and describe incidents generically ("a project's security audit lost a section"). Jira ticket keys such as `CLOS-472` are fine. Before committing or posting, check the diff for real names; when reviewing a PR, flag any you find.
- **PR reviews:** everything posted on a pull request — inline comments, review bodies, general comments, approve / request-changes messages — is written in English, whatever language the reviewer or the conversation uses.

<!-- BEGIN SOMNIO RULES — do not edit this block manually -->
## Dart Rules

Loaded on demand from `.claude/rules/dart/` when you open a matching file — see each rule's `paths:` frontmatter.

- `.claude/rules/dart/design.md` — Dart API design
- `.claude/rules/dart/documentation.md` — Dart documentation
- `.claude/rules/dart/style.md` — Dart style
- `.claude/rules/dart/testing.md` — Dart testing with package:test
- `.claude/rules/dart/usage.md` — Dart usage
<!-- END SOMNIO RULES -->
