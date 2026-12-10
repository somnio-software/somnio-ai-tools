[Home](../README.md) > [Contributing](../CONTRIBUTING.md) > CLI Development

> For a full overview of all contribution areas (agent rules, skills, agents, plugins), see the [root CONTRIBUTING.md](../CONTRIBUTING.md).

# CLI & Skills Development

## Getting Started

```bash
git clone https://github.com/somnio-software/somnio-ai-tools
cd somnio-ai-tools/cli

dart pub get                              # Install dependencies
dart analyze                              # Run static analysis
dart test                                 # Run all tests
dart test test/src/utils/banner_test.dart  # Run a single test file
dart run bin/somnio.dart                  # Run CLI locally
dart pub global activate --source path .  # Install local version globally
```

---

## Repository Layout

```
somnio-ai-tools/
├── cli/                         # Dart CLI application
│   ├── bin/somnio.dart          # Entry point
│   ├── lib/src/
│   │   ├── agents/              # Agent registry and config models
│   │   ├── commands/            # CLI command classes (one per command)
│   │   ├── content/             # Skill registry and content loader
│   │   ├── installers/          # Agent-specific file writers
│   │   ├── runner/              # Audit execution engine
│   │   ├── transformers/        # Plan + rules → agent format converters
│   │   └── utils/               # Shared helpers
│   ├── test/                    # Tests
│   └── pubspec.yaml             # Package metadata
├── skills/                      # Skill definitions (SKILL.md + references + assets)
│   ├── flutter-health-audit/
│   ├── flutter-best-practices/
│   ├── nestjs-health-audit/
│   ├── nestjs-best-practices/
│   ├── security-audit/
│   ├── workflow-builder/
│   ├── git-branch-format/
│   └── git-commit-format/
├── commands/                    # Slash command definitions
│   ├── audit.md                 # /somnio:audit
│   └── quick-check.md           # /somnio:quick-check
├── plugins/                     # Claude Desktop App (Cowork) plugin packages
│   ├── developer/               # Symlinks to shared skills + commands
│   ├── marketing/
│   ├── operations/              # Own skills + MCP connectors
│   └── engineering-management/
├── .claude-plugin/
│   └── marketplace.json         # Plugin marketplace manifest
├── docs/                        # Documentation
├── CLAUDE.md                    # AI agent instructions
├── LICENSE                      # MIT
└── README.md
```

---

## Adding a New Skill

### Using the scaffolding command

```bash
somnio add react
```

This runs in **wizard mode** when `skills/react-*` directories don't exist:
- Scaffolds `skills/react-health-audit/` and `skills/react-best-practices/`
- Generates SKILL.md templates with placeholder steps
- Creates the `references/` and `assets/` directories
- Registers new `SkillBundle` entries in the skill registry

If `skills/react-*` already exists, it runs in **auto-detect mode** — scans existing directories and registers valid bundles.

### Manual skill creation

1. Create the skill directory:

   ```bash
   mkdir -p skills/my-skill/{references,assets}
   ```

2. Create `skills/my-skill/SKILL.md` with frontmatter:

   ```markdown
   ---
   name: my-skill
   description: >-
     What this skill does and when to trigger it.
   allowed-tools: Read, Edit, Write, Grep, Glob, Bash, WebFetch, Agent
   ---

   # My Skill - Execution Plan

   Instructions for the AI agent...

   ## Rule Execution Order

   1. Step one — `references/step-one.md`
   2. Step two — `references/step-two.md`
   ```

   Keep the `description` to about 150 characters and under 200: what the skill does plus its main trigger words, within the first 80 characters. Claude Code and Codex list every installed skill's description in a shared budget, and long ones crowd other skills' descriptions out of the listing or get trimmed. Use the same text in the skill's `.agent/workflows/*.md` frontmatter (if it has one) and in its `skill_registry.dart` entry.

3. Create reference files in `references/`:

   ```markdown
   # Step Name

   > Description of what this analysis step does.

   **File pattern**: `*`

   ---

   Detailed AI prompt with analysis instructions...
   ```

4. Optionally add a report template in `assets/report-template.md`.

   For a **health-audit** skill this is not optional and not freeform: copy the skeleton from
   [`report-template-canonical.md`](report-template-canonical.md), which is the source of truth
   for the shared 15-section structure, and see `docs/examples/` for two filled-in samples.
   `cli/test/src/content/report_template_drift_test.dart` fails the build if a health-audit
   template diverges from it. For a **best-practices** skill, copy the skeleton from
   [`best-practices-template-canonical.md`](best-practices-template-canonical.md) instead, which
   is the source of truth for that family's Score Breakdown / per-section / Scoring Methodology
   shape.

5. Register in `cli/lib/src/content/skill_registry.dart`:

   ```dart
   static const mySkill = SkillBundle(
     id: 'my_skill',
     name: 'my-skill',
     aliases: ['ms', 'somnio-ms'],
     displayName: 'My Skill',
     description: 'What it does',
     planRelativePath: 'skills/my-skill/SKILL.md',
     rulesDirectory: 'skills/my-skill/references',
     templatePath: 'skills/my-skill/assets/report-template.md',
   );
   ```

   Then add it to the `skills` list in the same file.

---

## Version stamp in skills

Every report ends with `| Generated by | Somnio CLI v<version> |`, whichever channel produced it: `somnio run`, a skill used in-session, a `somnio skills install` copy, or the Cowork plugin.

**Design.** The stamp is the template row itself. Each report-writing `assets/report-template.md` contains the literal row `| Generated by | Somnio CLI v<packageVersion> |`, and every channel copies `assets/` verbatim. SKILL.md frontmatter is not used: every transformer rewrites it, so a stamp there would never reach an installed copy. The `Report Metadata (MANDATORY)` section of each SKILL.md and each report-writer agent tells the model to copy the table from the template and keep the `Generated by` row exactly as written. There is no `plugin.json` lookup and no `unknown` fallback. `skills/dora-metrics/scripts/dora_metrics.py` carries the same version as the `SOMNIO_VERSION` constant.

**Release helper.** After bumping `packageVersion` in `cli/lib/src/version.dart` (see "Version bumps" in `CLAUDE.md`), run from `cli/`:

```bash
dart run tool/stamp_version.dart
```

It rewrites the `Generated by` row in every template, SKILL.md and agent that has one, plus `SOMNIO_VERSION`, prints each file it changed, and is a no-op when everything is already stamped.

**Test.** `cli/test/src/content/version_stamp_test.dart` keeps an explicit list of the report-writing skills. It fails when one of those templates is missing its `Generated by` row, carries more than one, or carries a row other than `Somnio CLI v$packageVersion`; when a SKILL.md or agent carries a stale or placeholder row; when `SOMNIO_VERSION` differs from `packageVersion`; or when a skill whose SKILL.md has a `Report Metadata (MANDATORY)` section (or whose template has the row) is not in the list. A new report-writing skill must add the row to its template, by hand or with the helper, and be added to that list. Scaffolded skills (`somnio add`) emit the current version.

**Plugin version.** `plugins/development/.claude-plugin/plugin.json` keeps its own version (`somnio-development`). It is a separate product from the CLI and is never used in reports; do not sync it with `packageVersion`.

---

## Adding a New Plugin

See the [Plugin System](plugins.md#adding-a-new-plugin) guide for step-by-step instructions.

### Symlink structure

The developer plugin uses symlinks to share content with the root directories:

```
plugins/developer/
├── commands -> ../../commands    # Points to root commands/
└── skills -> ../../skills        # Points to root skills/
```

Use symlinks when your plugin should reflect the shared skills. Use local directories when the plugin has its own independent skills (like the operations plugin).

---

## Adding a New Agent

Adding support for a new AI agent requires a single `AgentConfig` entry in `cli/lib/src/agents/agent_registry.dart`:

```dart
static const _myAgent = AgentConfig(
  id: 'myagent',
  displayName: 'My Agent',
  binary: 'myagent',
  canExecute: true,
  promptStyle: PromptStyle.flag,
  installFormat: InstallFormat.skillDir,
  // ... model definitions, token parser, etc.
);
```

Add it to the `agents` list in the same class. No other files need to change.

---

## Running Tests

```bash
cd cli
dart test                                 # All tests
dart test test/src/utils/banner_test.dart  # Single test file
dart test --coverage                      # With coverage
```

---

## Linter Configuration

`cli/analysis_options.yaml` enforces:

- `prefer_relative_imports`
- `prefer_final_locals`
- `avoid_print: false`

Run `dart analyze` to check.

---

## Version Management

Version is stored in two files — keep them in sync:

- `cli/lib/src/version.dart`
- `cli/pubspec.yaml`

- An unreleased version gets one bump and one CHANGELOG entry. Fixes to a change that has not merged yet go into its own PR and entry, not into follow-up PRs with their own versions: with squash merges, every such layer conflicts on the version files, the CHANGELOG and each stamped `Generated by` row.
- PRs merge in version order. When a PR with a lower version is queued ahead of yours, rebase onto `main` after it merges, then re-run `dart run tool/stamp_version.dart` from `cli/` and commit what it changes.
- A CHANGELOG entry names user-visible output changes too: report rows and lines, JSON export keys.

---

## Commit & Branch Conventions

This project includes skills for consistent Git conventions:

- **Branches:** `{type}/{TICKET}_{description}` — see [Git Branch Format](skills.md#git-branch-format)
- **Commits:** every commit written on a branch follows the [`git-commit-format` skill](../skills/git-commit-format/SKILL.md): Conventional Commits title, past-tense bullets, no `Co-Authored-By`, `Signed-off-by` or AI attribution trailers. Agents invoke the skill (install it with `somnio skills install --agent <id> --skills git-commit-format`); people write the same format by hand. Merge commits git generates and squash commits, whose message comes from the PR title and body, are outside this rule. See [Git Commit Format](skills.md#git-commit-format)
- **Pull requests:** Conventional Commits title, no AI attribution — see [Git PR Format](skills.md#git-pr-format)

---

## Pull Request Workflow

1. Fork the repository
2. Create a feature branch: `git checkout -b feat/your-feature`
3. Make your changes
4. Run `dart analyze` and `dart test` from `cli/`
5. Commit with a message that follows the `git-commit-format` skill
6. Push and open a pull request

---

**See also:** [Architecture](architecture.md) | [Plugin System](plugins.md) | [CLI Reference](cli.md)
