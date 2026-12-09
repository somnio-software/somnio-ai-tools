<div align="center">

# Somnio

**AI-powered audit skills for Claude Code, Cursor, and 40+ other agents.**

Run comprehensive health audits, security scans, and best-practices checks on Flutter, NestJS, React, Next.js, Python (FastAPI, Django, Flask), and more — directly from your AI coding assistant.

[![License: MIT](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)](LICENSE)

[![Flutter](https://img.shields.io/badge/Flutter-02569B?style=flat-square&logo=flutter&logoColor=white)](#)
[![Dart](https://img.shields.io/badge/Dart-0175C2?style=flat-square&logo=dart&logoColor=white)](#)
[![React](https://img.shields.io/badge/React-61DAFB?style=flat-square&logo=react&logoColor=black)](#)
[![NestJS](https://img.shields.io/badge/NestJS-E0234E?style=flat-square&logo=nestjs&logoColor=white)](#)
[![Security](https://img.shields.io/badge/Security-Agnostic-orange?style=flat-square)](#)

</div>

---

## Quick Install

Install the Somnio CLI (requires the Dart SDK 3.0+), then let it install the skills:

```bash
dart pub global activate -sgit https://github.com/somnio-software/somnio-ai-tools.git --git-path cli
somnio setup
```

The CLI installs skills with its own installer (not skills.sh), records them in a manifest, and offers to remove Somnio skills previously installed by skills.sh, so `somnio skills update` can keep everything current. It also runs the multi-step audits (`somnio run <alias>`). Reports you share must come from `somnio run` or a current install; see [Sharing reports](docs/cli.md#sharing-reports). Add `--upload` to upload the report to the project's Drive folder ([Uploading reports to Drive](docs/cli.md#uploading-reports-to-drive)).

### Keeping up to date

The CLI and the installed skills update separately. Run both after every release:

```bash
somnio update          # update the CLI binary; prints "CLI updated to vX.Y.Z"
somnio skills update   # refresh installed skills; lists the skills it updated
somnio status          # check the CLI version against each installed skill's stamp
```

`somnio run` refuses to start when the installed skills were stamped by a different CLI version, and tells you to run `somnio skills update` first.

<details>
<summary><strong>Claude Desktop App (Cowork plugin)</strong></summary>

1. Open **Claude Desktop App** → **Cowork** tab → **Customize** → **Explore Plugins**
2. Go to **Personal**, click **+**, paste `somnio-software/somnio-ai-tools`
3. Select which plugins to install from the marketplace

</details>

> [Full installation guide →](docs/installation.md)

---

## Skills

### Audits

| Skill | Alias | Description |
|:------|:-----:|:------------|
| [Flutter Health Audit](docs/skills.md#flutter-health-audit) | `fh` | 13-step project health audit with weighted scoring |
| [Harness Audit](docs/skills.md#harness-audit) | `ha` | AI-harness completeness score (CLAUDE.md, rules, hooks, agents) |
| [Architecture Audit](docs/skills.md#architecture-audit) | `aa` | Modular architecture score against a written standard, scaled to project size (boundaries, cycles, composition, enforcement) |
| [Flutter Best Practices](docs/skills.md#flutter-best-practices) | `fp` | Code quality validation against live GitHub standards |
| [Angular Health Audit](docs/skills.md#angular-health-audit) | `ah` | 13-step modern Angular (2+) health audit with weighted scoring |
| [NestJS Health Audit](docs/skills.md#nestjs-health-audit) | `nh` | 14-step backend health audit with weighted scoring |
| [NestJS Best Practices](docs/skills.md#nestjs-best-practices) | `np` | DTO, architecture, and error handling validation |
| [SOC 2 Readiness Audit](docs/skills.md#soc-2-readiness-audit) | `s2` | Whole-project SOC 2 Trust Services Criteria readiness & gap analysis |
| [React Health Audit](docs/skills.md#react-health-audit) | `rh` | 13-step frontend health audit with weighted scoring |
| [React Best Practices](docs/skills.md#react-best-practices) | `rp` | Component, hooks, state management, and TypeScript validation |
| [AngularJS Best Practices](docs/skills.md#angularjs-best-practices) | `ajp` | AngularJS 1.x code-quality validation (DI-safety, digest, testing) |
| [AngularJS Health Audit](docs/skills.md#angularjs-health-audit) | `ajh` | 13-step legacy AngularJS 1.x health audit with weighted scoring |
| [Python Health Audit](docs/skills.md#python-health-audit) | `ph` | 14-step project health audit with weighted scoring |
| [Python Best Practices](docs/skills.md#python-best-practices) | `pp` | Code style, typing, function design, and testing validation |
| [Angular Best Practices](docs/skills.md#angular-best-practices) | `ap` | Angular 2+ code-quality validation (RxJS, change detection, TS) |
| [.NET Health Audit](docs/skills.md#net-health-audit) | `dh` | .NET / ASP.NET Core Web API health audit with weighted scoring |
| [.NET Best Practices](docs/skills.md#net-best-practices) | `dp` | Testing, architecture, SOLID, DTO validation, and error handling validation |
| [Next.js Health Audit](docs/skills.md#nextjs-health-audit) | `nxh` | Next.js health audit with a live advisory lookup for the installed versions |
| [Next.js Best Practices](docs/skills.md#nextjs-best-practices) | `nxp` | App Router, Server/Client Components, caching, Server Actions, performance |
| [Next.js Security Audit](docs/skills.md#nextjs-security-audit) | `nxs` | Live CVE lookup for next/react/deps, pnpm hardening, Server Actions, headers |
| [Terraform Health Audit](docs/skills.md#terraform-health-audit) | `th` | Static Terraform/OpenTofu repo health audit with weighted scoring (security left to `sa`) |
| [Terraform Best Practices](docs/skills.md#terraform-best-practices) | `tp` | Module design, variables/outputs, naming, version constraints, state separation (HashiCorp style) |
| [Security Audit](docs/skills.md#security-audit) | `sa` | Framework-agnostic security scan (secrets, deps, SAST) |
| [ISO 27001 Readiness Audit](docs/skills.md#iso-27001-readiness-audit) | `iso` | Whole-project ISO/IEC 27001:2022 ISMS & Annex A readiness & gap analysis |

### Workflows & Utilities

| Skill | Description |
|:------|:------------|
| [Clockify Tracker](docs/skills.md#clockify-tracker) | Log time manually or auto-fill from daily work logs — two modes, full preview before posting |
| [Workflow Builder](docs/skills.md#workflow-builder) | Custom multi-step AI workflows with parallel execution |
| [Git Branch Format](docs/skills.md#git-branch-format) | Branch naming convention generator |
| [Git Commit Format](docs/skills.md#git-commit-format) | Conventional Commits message generator |
| [Git PR Format](docs/skills.md#git-pr-format) | Pull request title and description generator, with no AI attribution |
| [Dart Model from JSON](docs/skills.md#dart-model-from-json) | Generate Dart model classes from a JSON structure with json_annotation + equatable |
| [Optimize Claude Config](docs/skills.md#optimize-claude-config) | Audit & optimize a repo's Claude Code config for lazy-loading rules and a lean CLAUDE.md |
| [DORA Metrics](docs/skills.md#dora-metrics) | Deployment Frequency and Lead Time for Changes, per project and per repo, from GitHub, GitLab, or Bitbucket |
| [Weekly Audit Triage](docs/skills.md#weekly-audit-triage) | Turns the Monday audit reports into Jira tasks, without duplicating earlier runs |
| [Weekly Audit Fixer](docs/skills.md#weekly-audit-fixer) | One pull request per approved audit ticket, verified with the repository's own commands |
| [Weekly Audit Ledger](docs/skills.md#weekly-audit-ledger) | A daily, read-only list of the audit tickets and fixer pull requests that wait on a person |
| [Dependabot Review](docs/skills.md#dependabot-review) | One verdict comment per Dependabot pull request: ready to merge, needs work or block, with the reason. Never merges |

> [Full skills catalog with examples →](docs/skills.md)

---

## Hooks

Claude Code hooks that run automatically during sessions — opt-in, separate from `somnio setup`.

| Hook | Trigger | What it does |
|:-----|:-------:|:-------------|
| Work-Log Stop | After every turn | Appends a 2-3 sentence Haiku summary to `~/.work-log/YYYY-MM-DD.md` — powers [Clockify log-based mode](docs/skills.md#log-based-mode) |

Install via the Somnio CLI:

```bash
somnio hooks            # interactive: shows what will change, prompts for confirmation
somnio hooks --force    # skip confirmation
```

> [Hook details →](docs/work-log-stop-hook.md) · [CLI reference →](docs/cli.md)

---

## Claude Code Attribution

Claude Code adds a `Co-Authored-By` trailer to commits and a "🤖 Generated with Claude Code" footer to pull requests by default. Turn both off in `~/.claude/settings.json` with one command:

```bash
somnio attribution off      # remove the trailer and the footer
somnio attribution on       # restore Claude Code's default
somnio attribution status   # show the current state
```

`somnio setup` offers to do this when it installs skills for Claude Code.

> [CLI reference →](docs/cli.md#somnio-attribution)

---

## Agent Rules

Global coding standards — automatically applied by your AI agent in every project.

| Rules Pack | Coverage |
|:-----------|:---------|
| Flutter Rules | Layered architecture, BLoC patterns, testing, JSON models |
| Firebase Functions Rules | Architecture, module boundaries, Express + auth, secrets, error handling, testing |
| NestJS Rules | DTOs, services, controllers, repositories, testing, error handling, TypeScript |
| React Rules | Components, hooks, state management, performance, testing, TypeScript |
| Next.js Rules | App Router, Server Components, Server Actions, data fetching and caching, security (live advisory checks, pnpm), performance, testing |
| TypeScript Rules | tsconfig standards, naming, imports, types, nullables, async/await, error handling |
| Python Rules | Code style (PEP 8/Ruff), strict type hints, function design, module structure, Pydantic validation, EAFP error handling, pytest unit + integration testing |
| FastAPI Rules | Domain-package structure, APIRouter modularization, Pydantic request/response schemas, Depends injection, async vs sync handler choice, HTTPException boundary translation — layers on Python Rules |
| Django Rules | Models and ORM optimization (N+1 defense), migrations, service/selector layer, DRF views/serializers, settings by environment, security hardening, pytest-django testing — layers on Python Rules |
| Flask Rules | Application factory, blueprints, configuration hierarchy, init_app extension pattern, Flask-SQLAlchemy sessions, error handler registration, conftest fixture testing — layers on Python Rules |

Install via the Somnio CLI:

```bash
somnio rules install                          # interactive: detect agents + choose scope
somnio rules install --agent claude --global  # Claude Code, global
somnio rules install --agent cursor --project # Cursor, current project
somnio rules install --all --global           # all detected agents, global
```

> [Agent rules details →](docs/agent-rules.md)

---

## Commands

Root-level commands installed at folder scope — project-specific extensions for Claude Code and Cursor.

```bash
somnio commands install                          # interactive: detect agents + choose which commands
somnio commands install --agent claude --all     # Claude Code, all commands
somnio commands install --agent cursor --all     # Cursor, all commands
```

Commands are written to `.claude/commands/` (Claude) and `.cursor/commands/` (Cursor) — project scope only, not global. Example: `ship` (merge, test, bump, changelog, commit, push, open PR).

> [CLI reference →](docs/cli.md) · [Workflow guide →](docs/workflows.md)

---

## Slash Commands

| Command | Description |
|:--------|:------------|
| `/somnio:audit` | Auto-detect project type and run the appropriate audit |
| `/somnio:quick-check` | Fast 2-3 minute lightweight assessment |
| `somnio run <alias>` | CLI: execute a multi-step audit from terminal |

---

## Plugins & Utility CLIs

Two ways to extend the setup: Cowork marketplace plugins that install through the Claude Desktop App, and standalone CLIs you install yourself and run alongside Somnio.

### Cowork plugins

Somnio ships as a Claude Desktop App plugin (Cowork):

| Package | Focus |
|:--------|:------|
| **Development** | Health audits, security scans, best practices |

> [Plugin system details →](docs/plugins.md)

### Utility CLIs

Separate binaries that add commands to Claude Code. These are not marketplace plugins. You install each one directly.

| Tool | What it does |
|:-----|:-------------|
| [Vector](https://github.com/mcampbellr/vector) | Spec-driven kanban board for Claude Code specs. A JSON record on disk is the source of truth; a local web board renders it live. |

Install the Vector binary once, then run `vector init` in each repo you want to track:

```bash
curl -fsSL https://raw.githubusercontent.com/mcampbellr/vector/main/scripts/install.sh | sh
cd <your-project>
vector init
```

`vector init` seeds the `/vector:*` commands into `.claude/commands/vector/`, detects your stack, and creates the `.vector/` state directory.

> Full install options and usage: [Vector repository](https://github.com/mcampbellr/vector)

---

## Documentation

| | | |
|:--|:--|:--|
| [Installation Guide](docs/installation.md) | [Skills Catalog](docs/skills.md) | [CLI Reference](docs/cli.md) |
| [Plugin System](docs/plugins.md) | [Workflow Builder](docs/workflows.md) | [Architecture](docs/architecture.md) |
| [Supported Agents](docs/agents.md) | [Agent Rules](docs/agent-rules.md) | [Hooks](docs/work-log-stop-hook.md) |
| [Contributing](CONTRIBUTING.md) | | |

---

## Contributing

We welcome contributions. See the [Contributing Guide](CONTRIBUTING.md) for setup instructions, how to add new skills, agent rules, agents, or plugins, and the pull request workflow.

## License

MIT — see [LICENSE](LICENSE) for details.
