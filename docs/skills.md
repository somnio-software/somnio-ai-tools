[Home](../README.md) > Skills

# Skills Catalog

Somnio provides audit, workflow, and utility skills. Audit skills run multi-step analysis and produce reports. Utility skills assist with day-to-day Git workflows. The `ship` workflow is no longer a skill — it is installed as a project command with `somnio commands install` (see the [README](../README.md#commands)). Before uploading a report anywhere, read [Sharing reports](cli.md#sharing-reports).

---

## Flutter Health Audit

**Aliases:** `fh`, `somnio-fh`

Comprehensive Flutter project health audit with 13 analysis steps covering tech stack, architecture, state management, testing, code quality, CI/CD, and documentation. Produces a weighted score and a shareable Markdown report.

**Use when:**
- Onboarding to an existing Flutter codebase
- Preparing a technical debt remediation plan
- Running a periodic project health check

**Example prompt:**
```
Run a full Flutter health audit on this project and generate a report.
```

**Output:** Weighted score report, saved to `./reports/<YYYY-MM-DD>-<project>-flutter-health-audit.md`

---

## Flutter Best Practices

**Aliases:** `fp`, `somnio-fp`

Micro-level Flutter code quality validation against live GitHub standards. Checks naming conventions, widget structure, state management patterns, and Dart idioms.

**Use when:**
- Reviewing a pull request for Flutter code quality
- Enforcing team-wide coding standards
- Validating a module before release

**Example prompt:**
```
Check this Flutter project against current best practices and flag any violations.
```

**Output:** Violations report with prioritized action plan, saved to `./reports/<YYYY-MM-DD>-<project>-flutter-best-practices.md`

---

## Angular Health Audit

**Aliases:** `ah`, `somnio-ah`

Comprehensive **modern Angular (2+)** project health audit with 13 analysis steps covering tech stack, module/component architecture, state & data flow (services, RxJS, signals, NgRx), change detection, testing, code quality, performance (OnPush, trackBy, bundle budgets), CI/CD, AI harness, and documentation. Targets the Angular CLI / TypeScript stack (`@angular/core`, `angular.json`). Produces a weighted score and a report. Not for AngularJS 1.x — use the AngularJS Health Audit for that.

**Use when:**
- Onboarding to an existing Angular (2+) codebase
- Preparing a frontend technical debt remediation plan
- Running a periodic project health check

**Example prompt:**
```
Run a full Angular health audit on this project and generate a report.
```

**Output:** Weighted score report, saved to `./reports/<YYYY-MM-DD>-<project>-angular-health-audit.md`

---

## NestJS Health Audit

**Aliases:** `nh`, `somnio-nh`

Comprehensive NestJS project health audit with 14 analysis steps. Evaluates architecture, API design, data layer, testing, documentation, and CI/CD with weighted scoring.

**Use when:**
- Assessing a NestJS backend before a major refactor
- Auditing API design and module organization
- Evaluating test coverage and deployment readiness

**Example prompt:**
```
Run a full NestJS health audit and summarize the findings.
```

**Output:** Weighted score report, saved to `./reports/<YYYY-MM-DD>-<project>-nestjs-health-audit.md`

---

## SOC 2 Readiness Audit

**Aliases:** `s2`, `somnio-s2`

Framework-agnostic, **whole-project SOC 2 readiness audit**. Inspects a repository/application (any stack) for evidence of the AICPA Trust Services Criteria — the Common Criteria (Security) plus Availability, Confidentiality, Processing Integrity, and Privacy — organized around an 11-category control taxonomy (governance, HR, IAM, data protection, secure development & change, infrastructure & network, vulnerability management, incident/BCP-DR, vendor, AI governance, evidence artifacts). Each control records a status (met/partial/gap/organizational) and an ownership lane (platform-auditable / organizational-policy / client CUEC), mapped to a TSC criterion. Produces a per-criterion scorecard, a gap register with remediation and priority, and an overall readiness score + band. Read-only; secrets redacted.

**Use when:**
- Assessing how close a codebase/infrastructure is to a SOC 2 Type 2 report
- Producing a gap analysis and remediation backlog before an audit window
- Answering client security questionnaires with evidence

**Example prompt:**
```
Run a SOC 2 readiness audit on this project and generate a gap report.
```

**Output:** Readiness score + gap register, saved to `./reports/<YYYY-MM-DD>-<project>-soc2-audit.md` (+ a `.json` export). Trend state for the next run is kept in `./reports/.history/last_soc2_scores.json`

---

## NestJS Best Practices

**Aliases:** `np`, `somnio-np`

Micro-level NestJS code quality validation covering DTOs, error handling, module architecture, dependency injection patterns, and API conventions.

**Use when:**
- Reviewing NestJS service or controller code
- Checking DTO validation and error handling patterns
- Ensuring consistent module structure across a monorepo

**Example prompt:**
```
Validate this NestJS project against best practices for DTOs, error handling, and architecture.
```

**Output:** Violations report with prioritized action plan, saved to `./reports/<YYYY-MM-DD>-<project>-nestjs-best-practices.md`

---

## AngularJS Best Practices

**Aliases:** `ajp`, `somnio-ajp`

Micro-level **AngularJS (Angular 1.x)** code-quality audit. Validates code against concrete standards for module/controller/directive architecture, `$scope` and binding patterns, services and `$http` data flow, digest-cycle performance, minification-safe dependency injection (`$inject`/ng-annotate), and Karma/Jasmine testing. Produces a prioritized violations report.

**Use when:**
- Reviewing an AngularJS 1.x pull request or module for code quality
- Hardening minification-safe DI and digest-cycle performance
- Establishing a team code-quality baseline on a legacy codebase

**Example prompt:**
```
Run an AngularJS best-practices check on this project and list violations.
```

**Output:** Prioritized violations report, saved to `./reports/<YYYY-MM-DD>-<project>-angularjs-best-practices.md`

---

## React Health Audit

**Aliases:** `rh`, `somnio-rh`

Comprehensive React project health audit with 13 analysis steps covering tech stack, architecture, state management, testing, code quality, performance, CI/CD, and documentation. Supports CRA, Vite, Next.js, and Remix. Produces a weighted score and a shareable Markdown report.

**Use when:**
- Onboarding to an existing React or Next.js codebase
- Preparing a frontend technical debt remediation plan
- Running a periodic project health check

**Example prompt:**
```
Run a full React health audit on this project and generate a report.
```

**Output:** Weighted score report, saved to `./reports/<YYYY-MM-DD>-<project>-react-health-audit.md`

---

## React Best Practices

**Aliases:** `rp`, `somnio-rp`

Micro-level React code quality validation against local GitHub standards. Checks component architecture, hooks patterns, state management, performance optimizations, and TypeScript usage.

**Use when:**
- Reviewing a pull request for React code quality
- Enforcing team-wide React coding standards
- Validating a feature module before release

**Example prompt:**
```
Check this React project against current best practices and flag any violations.
```

**Output:** Violations report with prioritized action plan, saved to `./reports/<YYYY-MM-DD>-<project>-react-best-practices.md`

---

## AngularJS Health Audit

**Aliases:** `ajh`, `somnio-ajh`

Comprehensive **legacy AngularJS (Angular 1.x)** project health audit with 13 analysis steps covering tech stack & runtime, module/component architecture (controllers, directives, `.component()`/controllerAs vs `$scope`), state & data flow (services/factories, `$http` interceptors, `$rootScope`), templating & DOM patterns, digest-cycle hygiene, testing (Karma/Jasmine/angular-mocks), code quality (minification-safe DI, JSHint/ESLint), CI/CD (Grunt/gulp), AI harness, and documentation. Calibrated for the EOL 1.x paradigm (Bower/Grunt) and flags framework/Bower migration risk. Produces a weighted score and a report.

**Use when:**
- Assessing a legacy AngularJS 1.x app before a migration
- Preparing a technical debt or modernization plan
- Running a periodic project health check on a Bower/Grunt codebase

**Example prompt:**
```
Run a full AngularJS health audit on this project and generate a report.
```

**Output:** Weighted score report, saved to `./reports/<YYYY-MM-DD>-<project>-angularjs-health-audit.md`

---

## Angular Best Practices

**Aliases:** `ap`, `somnio-ap`

Micro-level **modern Angular (2+)** code-quality audit. Validates code against concrete standards for component/module architecture, RxJS and state management, change-detection performance (OnPush/trackBy), TypeScript strictness and template type-checking, and testing. Produces a prioritized violations report. Not for AngularJS 1.x.

**Use when:**
- Reviewing an Angular pull request or feature for code quality
- Enforcing OnPush/RxJS subscription hygiene and strict templates
- Establishing a team code-quality baseline

**Example prompt:**
```
Run an Angular best-practices check on this project and list violations.
```

**Output:** Prioritized violations report, saved to `./reports/<YYYY-MM-DD>-<project>-angular-best-practices.md`

---

## Python Health Audit

**Aliases:** `ph`, `somnio-ph`

Comprehensive 14-step health audit for Python projects. Analyses code quality, dependency hygiene, type-annotation coverage, test coverage, security posture, and architectural consistency. Works with any Python project that has a `pyproject.toml` (Poetry, Hatch, PDM, plain PEP 517 builds).

**Use when:**
- Onboarding to an existing Python codebase
- Preparing a technical debt remediation plan for a Python service or library
- Running a periodic project health check on a FastAPI, Django, Flask, or plain Python package

**Example prompt:**
```
Run a full Python health audit on this project and generate a report.
```

**Output:** Weighted score report, saved to `./reports/<YYYY-MM-DD>-<project>-python-health-audit.md`

---

## ISO 27001 Readiness Audit

**Aliases:** `iso`, `somnio-iso`

Framework-agnostic, **whole-project ISO/IEC 27001:2022 readiness audit**. Inspects a repository/application (any stack) for evidence of an ISMS and Annex A controls (organizational, people, physical, technological), organized around an 11-category control taxonomy, and checks ISMS clauses 4–10. Each control records a status (met/partial/gap/organizational) and an ownership lane (platform-auditable / organizational-policy / client), mapped to Annex A refs. Produces a per-theme scorecard, a gap register with remediation and priority, a Statement-of-Applicability starter, and an overall readiness score + band. Read-only; secrets redacted.

**Use when:**
- Assessing how close a codebase/infrastructure is to ISO 27001 certification
- Seeding a Statement of Applicability and risk-treatment backlog
- Producing an Annex A gap analysis before a certification audit

**Example prompt:**
```
Run an ISO 27001 readiness audit on this project and generate a gap report.
```

**Output:** Readiness score + gap register + SoA starter, saved to `./reports/<YYYY-MM-DD>-<project>-iso27001-audit.md` (+ a `.json` export). Trend state for the next run is kept in `./reports/.history/last_iso27001_scores.json`

---

## Python Best Practices

**Aliases:** `pp`, `somnio-pp`

Micro-level Python code quality validation against team standards. Checks PEP 8 / Ruff compliance, type-annotation usage, test structure, import hygiene, and framework-specific patterns (FastAPI route definitions, Django ORM usage, Flask blueprint layout).

**Use when:**
- Reviewing a pull request for Python code quality
- Enforcing team-wide Python coding standards
- Validating a feature module or service before release

**Example prompt:**
```
Check this Python project against current best practices and flag any violations.
```

**Output:** Violations report with prioritized action plan, saved to `./reports/<YYYY-MM-DD>-<project>-python-best-practices.md`

---

## .NET Health Audit

**Aliases:** `dh`, `somnio-dh`

Comprehensive health audit for .NET / ASP.NET Core Web API projects. Evaluates the tech stack (including the .NET support lifecycle and dependency vulnerabilities), architecture (including SOLID compliance and cyclomatic complexity), API design, data layer, testing, code quality, CI/CD, documentation, and AI harness & adoption, with section scores and a weighted overall score.

**Use when:**
- Onboarding to an existing .NET backend
- Assessing technical debt or an out-of-support .NET version before an upgrade
- Running a periodic project health check on an ASP.NET Core service

**Example prompt:**
```
Run a full .NET health audit on this project and generate a report.
```

**Output:** Weighted score report, saved to `./reports/<YYYY-MM-DD>-<project>-dotnet-health-audit.md`

---

## .NET Best Practices

**Aliases:** `dp`, `somnio-dp`

Micro-level .NET / ASP.NET Core code quality validation against team standards. Checks testing quality, architecture compliance, SOLID principles and cyclomatic complexity, code standards, DTO validation, and error handling.

**Use when:**
- Reviewing a pull request for .NET code quality
- Enforcing team-wide C# coding standards
- Validating a feature or service before release

**Example prompt:**
```
Check this .NET project against current best practices and flag any violations.
```

**Output:** Violations report with prioritized action plan, saved to `./reports/<YYYY-MM-DD>-<project>-dotnet-best-practices.md`

---

## Harness Audit

**Aliases:** `ha`, `somnio-ha`

Framework-agnostic **AI Harness Audit**. Scores how complete a project's AI coding harness is — CLAUDE.md, `.claude/rules`, settings.json permissions and hooks, commands/skills, agents, and the autotest-to-PR lifecycle — against a weighted rubric, and returns a score out of 100, a band reading (no harness / basic / solid / paved path), and the top highest-impact next steps.

**Use when:**
- Assessing how well a repo is set up for AI coding agents
- Prioritizing what to add to a project's AI harness next
- Tracking AI-adoption maturity across repos

**Example prompt:**
```
Run a harness audit on this project and score its AI setup.
```

**Output:** Harness score report, saved to `./reports/<YYYY-MM-DD>-<project>-harness-audit.md` (+ a `.json` export). Trend state for the next run is kept in `./reports/.history/last_harness_scores.json`

---

## Architecture Audit

**Aliases:** `aa`, `somnio-aa`

**Modular Architecture Audit** against a written standard, the Modular Application Architecture Standard shipped with the skill (`skills/architecture-audit/references/architecture-standard.md`). The standard defines module roles (composition root, contract, feature, shared, global service, foundation), an allowed-dependency matrix, ten rules (feature isolation, an acyclic graph, navigation through contracts, substitutable composition, public surfaces, layering, mechanical enforcement, and more), five anti-patterns, the metrics with their thresholds, and the order in which to fix what an audit finds.

The audit is proportionate. It first measures the codebase's profile — Compact, Standard or Large, from handwritten lines and feature count — and expects only the structure that profile calls for: a small app is not asked for physical feature packages, and splitting one into packages it does not need is itself a finding (premature modularisation). Drivers such as code shared by several apps or published as a package call for physical boundaries whatever the size. The operator can override the profile with a stated reason.

The audit maps every module into a role, extracts the import graph with a fixed metrics script (Dart/Flutter, TypeScript/JavaScript and Python; other stacks by writing the edge list by hand), inspects implementation selection, route assembly and navigation, checks which rules tools enforce, and scores four contours — structural, integration, composition, control — out of 100 with a maturity band (monolithic / partially modular / modular / governed modular) and a staged remediation plan. Checks the profile does not call for leave the score's denominator, so scores are relative to the profile; rule classes are required only where the module graph can break them; a codebase whose required rules no tool enforces is capped at partially modular, and governed modular needs every required class enforced and a boundary form that fits the profile (S1 above 0). Only production code is audited, not tests. In a white-label application the audit also looks for brand names outside the composition root; that is reported and not scored.

**Use when:**
- A growing codebase needs to know whether its module boundaries hold
- Planning a modularisation, and deciding what to fix first
- Tracking architectural drift across releases or repos

**Example prompt:**
```
Run an architecture audit on this app and tell me which feature boundaries leak.
```

**Output:** Architecture report, saved to `./reports/<YYYY-MM-DD>-<project>-architecture-audit.md` (+ a `.json` export). The graph data (`module_map.tsv`, `edges.tsv`, `module_edges.tsv`, `metrics.json`) stays in `./reports/.artifacts/architecture-audit/data/`, and trend state for the next run is kept in `./reports/.history/last_architecture_scores.json`

---

## Next.js Health Audit

**Aliases:** `nxh`, `somnio-nxh`

> You don't need to remember the Next.js aliases: the React audits (`rh`, `rp`) and the Security Audit (`sa`) detect `next` in `package.json` and run the Next.js version instead, both with `somnio run` and in a Claude session. `somnio run ... --no-nextjs` keeps the requested audit.

Next.js project health audit in the unified health-audit format (same sections and weights as React, Performance included). Detects App Router / Pages Router, middleware or proxy, output mode and monorepo layout; installs with pnpm first; checks the installed `next` and `react` versions against live advisory sources (OSV, GitHub Advisory Database, Next.js advisories, endoflife.date) — no version is hardcoded in the skill.

**Use when:**
- Assessing a Next.js app before a refactor, upgrade or handover
- Checking whether the release line in use is still supported and patched

**Example prompt:**
```
Run a Next.js health audit on this project.
```

**Output:** Weighted score report, saved to `./reports/<YYYY-MM-DD>-<project>-nextjs-health-audit.md`

---

## Next.js Best Practices

**Aliases:** `nxp`, `somnio-nxp`

Micro-level Next.js code review against the docs of the installed version (bundled `node_modules/next/dist/docs/` or `.next-docs/` when present): App Router architecture, Server/Client Component boundaries, data fetching and caching, Server Actions and Route Handlers, rendering performance, testing and TypeScript. Points to the official Next.js agent skills (`npx skills add vercel/next.js`) where they apply.

**Use when:**
- Reviewing App Router code or a migration from the Pages Router
- Checking caching and Server Action patterns against the version in use

**Example prompt:**
```
Validate this Next.js project against best practices.
```

**Output:** Violations report with prioritized action plan, saved to `./reports/<YYYY-MM-DD>-<project>-nextjs-best-practices.md`

---

## Next.js Security Audit

**Aliases:** `nxs`, `somnio-nxs`

Next.js-specific security audit. Resolves the installed versions of `next`, `react`, `react-dom`, `react-server-dom-*` and every dependency from the lockfile and checks them, at run time, against OSV, the GitHub Advisory Database, the `vercel/next.js` security advisories and endoflife.date — the skill holds no vulnerable or patched version, so new advisories are found as soon as they are published. Also checks package-manager hardening (pnpm recommended: frozen lockfile, minimum release age, blocked exotic sub-dependencies, build-script allowlist), secrets and `NEXT_PUBLIC_` exposure, Server Actions, Route Handlers, middleware-only authorization, image optimizer config and security headers.

**Use when:**
- Before a release, or right after a Next.js / React security announcement
- Hardening a Next.js app's dependency supply chain

**Example prompt:**
```
Run a Next.js security audit on this project.
```

**Output:** Severity-classified, scored report, saved to `./reports/<YYYY-MM-DD>-<project>-nextjs-security-audit.md`. Trend state is kept in `./reports/.history/last_nextjs_security_scores.json`

---

## Terraform Health Audit

**Aliases:** `th`, `somnio-th`

Static Terraform / OpenTofu repository health audit in the unified health-audit format. Scores tech stack and version pinning, architecture (root vs reusable modules, environment separation), state and backend configuration, module interfaces, testing, code quality (`fmt`, `validate`, TFLint), documentation, CI/CD for plan and apply, and AI harness. Generic and cloud-agnostic; the HashiCorp style guide is the reference. Terragrunt is out of scope.

Static only: it never runs `plan`, `apply`, `state` or `terraform test`, and never reads remote state. `fmt`, `init -backend=false` and `validate` run through a bundled runner on a temporary copy of the repository, with cloud credentials, git credential helpers, SSH keys and instance metadata cut off; `init` may still download public providers and modules. Missing tools (Terraform or OpenTofu, TFLint) are reported, never installed. Security is not scored: run the [Security Audit](#security-audit) (`sa`), which scans tracked `.tf` files with `trivy config`. Known gap: the Security Audit detects infrastructure code with `git ls-files '*.tf'` only, so only a repository with no tracked `*.tf` file (its Terraform lives in `*.tofu` or `*.tf.json` files) is reported there as not applicable; any other repository gets `trivy config` on the whole tree.

**Use when:**
- Measuring a Terraform repository the same way as an application repository
- Reviewing module structure, state layout and plan/apply pipelines before a handover

**Example prompt:**
```
Run a Terraform health audit on this repository.
```

**Output:** Weighted score report, saved to `./reports/<YYYY-MM-DD>-<project>-terraform-health-audit.md`

---

## Terraform Best Practices

**Aliases:** `tp`, `somnio-tp`

Code-level Terraform / OpenTofu review against the HashiCorp style guide and module structure guidance: module design and composition, variables and outputs, naming and code style, version constraints, state and environment separation, testing and documentation. Reads code only; runs no tool. Security is out of scope; run the [Security Audit](#security-audit) for it. Known gap: the Security Audit detects infrastructure code with `git ls-files '*.tf'` only, so only a repository with no tracked `*.tf` file (its Terraform lives in `*.tofu` or `*.tf.json` files) is reported there as not applicable; any other repository gets `trivy config` on the whole tree.

**Use when:**
- Reviewing a module library or a new root module
- Checking variable, output and version-constraint hygiene before publishing a module

**Example prompt:**
```
Validate this Terraform repository against best practices.
```

**Output:** Violations report with prioritized action plan, saved to `./reports/<YYYY-MM-DD>-<project>-terraform-best-practices.md`

---

## Security Audit

**Aliases:** `sa`, `somnio-sa`

Framework-agnostic security audit with 10 analysis steps. Scans for hardcoded secrets, runs SAST checks, audits dependencies, and integrates with Trivy and Gitleaks. Auto-detects Flutter, NestJS, Node.js, Go, Rust, Python, and generic projects. For Next.js it points to the dedicated [Next.js Security Audit](#nextjs-security-audit).

**Use when:**
- Preparing for a security review or compliance check
- Scanning for leaked credentials and API keys
- Auditing third-party dependency vulnerabilities

**Example prompt:**
```
Run a security audit on this project. Check for secrets, vulnerable dependencies, and misconfigurations.
```

**Output:** Severity-classified report, saved to `./reports/<YYYY-MM-DD>-<project>-security-audit.md`. Trend state for the next run is kept in `./reports/.history/last_security_scores.json`

---

## Workflow Builder

Create and execute custom multi-step AI workflows with parallel wave execution. Each step can target a different AI model. Steps are tagged by role (`research`, `planning`, `execution`) and map to configurable model tiers.

**Use when:**
- Automating a repeatable multi-step task (e.g., dependency cleanup, migration)
- Orchestrating work across different model strengths
- Building team-shared analysis pipelines

**Example prompt:**
```
Create a workflow called "dependency-cleanup" that audits outdated packages, plans upgrades, and executes the migration.
```

See the [Workflow Guide](workflows.md) for full documentation.

---

## Clockify Tracker

Log time and manage time entries in Clockify directly from your AI assistant using the Clockify REST API. Supports two modes:

> **The work-log hook is optional.** Manual mode works with just a Clockify API key and no hook; see **Requirements per platform** below for the runtime it needs. Log-based mode additionally requires the hook to have generated `~/.work-log/` files.

### Manual mode

Provide description, project, dates, and times explicitly.

Before anything is sent, the skill shows a numbered preview (date, local start–end, project, description, duration, total) and waits for an explicit yes. Log-based mode uses the same preview.

**Example prompts:**
```
Log 8 hours today on project "Backend API" in Clockify, starting at 09:00. My time zone is America/Argentina/Buenos_Aires.
```
```
Track 6 hours on "Mobile App" from March 23 to 27, 10:00–16:00, timezone Europe/Madrid.
```
```
carga 8 horas en el proyecto Somnio con la descripción "Technology" empezando a las 09:00
para los días 25, 26, 27, 28 y 29 de mayo usando el timezone de Buenos Aires, Argentina
```

### Log-based mode

> **Prerequisite:** run `somnio hooks` once to install the work-log Stop hook. Without it there are no `~/.work-log/` files to read. See [docs/work-log-stop-hook.md](work-log-stop-hook.md) for the full setup.
> **Claude Code only (current implementation).** Cursor (v1.7+) and Windsurf also expose stop-event hooks, but the script calls the `claude` CLI to generate summaries — so this mode only works out-of-the-box with Claude Code.

Automatically fill Clockify from your `~/.work-log/` daily files. Each file is generated by the Stop hook: after every Claude Code session turn, a background Haiku process appends a 2-3 sentence summary of what was done. Pure Q&A sessions are filtered out automatically — only real work gets logged.

**How the hook works:**

```
After each Claude Code assistant turn
         ↓
Stop hook runs in background (work-log-stop.sh)
         ↓
Haiku classifies: Q&A → skipped / real work → summarised
         ↓
Summary appended to ~/.work-log/YYYY-MM-DD.md
         ↓
/clockify-tracker use logs → entries previewed and posted
```

**Install the hook (once):**

```bash
somnio hooks            # interactive install with confirmation
somnio hooks --force    # skip confirmation
somnio hooks --verbose  # show each step
```

This writes `~/.claude/hooks/work-log-stop.sh` and registers it as a `Stop` hook in `~/.claude/settings.json`. Safe to re-run after CLI updates — fully idempotent.

**Uninstall:**

```bash
rm ~/.claude/hooks/work-log-stop.sh
# then edit ~/.claude/settings.json and remove the work-log-stop.sh entry from hooks.Stop
```

**Example prompts:**
```
/clockify-tracker use logs for this week
```
```
/clockify-tracker usa los logs de los últimos 5 días
```

The skill will:
1. Ask which days to cover (if not specified)
2. Read `~/.work-log/YYYY-MM-DD.md` for each day
3. Map root repos to Clockify projects (asked once per repo, saved forever)
4. Ask for an hour split on days with multiple projects
5. Generate a 2-sentence executive summary per entry
6. Show a full preview of all entries before posting

**Preferences file — `~/.clockify-prefs.json`**

Created and managed by this skill — the hook does not touch it. Created automatically on first use of log-based mode; all values are saved and reused on subsequent runs.

```json
{
  "timezone": { "name": "Buenos Aires, Argentina", "zone": "America/Argentina/Buenos_Aires" },
  "default_start": "09:00",
  "default_end": "17:00",
  "workspace_id": "<workspace id>",
  "auto_cleanup": true,
  "repo_mappings": {
    "mini-meta-repo":  { "name": "Nubank",         "id": "<project id>" },
    "somnio-ai-tools": { "name": "ignore",          "id": null }
  }
}
```

Keys explained:

| Key | Description |
|-----|-------------|
| `timezone` | Your local timezone as an IANA zone (`zone`, e.g. `Europe/Madrid`, `Asia/Kolkata`) plus a display `name` — asked once, applied to every entry. DST changes and half-hour zones are converted correctly. Older prefs with a whole-hour `offset` are still read as a fixed-offset fallback (no DST) but never written; the skill offers to replace it with a zone. |
| `default_start` / `default_end` | Default time block for each day (e.g. 09:00–17:00). |
| `workspace_id` | Resolved automatically from the API on first run. |
| `auto_cleanup` | If `true`, deletes processed `~/.work-log/` files after posting without asking. Set by answering "always" to the cleanup prompt. |
| `repo_mappings` | Maps root repo names to Clockify projects. Use `"name": "ignore"` to permanently skip a repo. |

> **Note on repo mappings:** the hook logs entries using the **root git repo name** (e.g. `mini-meta-repo`), not the worktree or branch name. Any worktree from the same repo (e.g. `mini-meta-repo/fix-NU-334`) maps to the same project automatically. If you have stale per-worktree entries in `repo_mappings` from before this behaviour was introduced, you can safely remove them and keep only the root repo key.

**API key:** the prefs file never holds the key. The skill looks it up in this order: `CLOCKIFY_API_KEY` env var → `CLOCKIFY_API_KEY_FILE` env var (path to a file containing only the key, for vault-mounted files or hosts with no secret store) → your OS secret store (service `clockify`: macOS Keychain, Linux Secret Service via `secret-tool`, Windows Credential Manager via the `CredentialManager` PowerShell module). If none has it, the skill gives you the save command for your OS to run in your own terminal. It never asks you to paste the key into the chat. Save it once:

```bash
# macOS
security add-generic-password -U -s clockify -a "$USER" -w
# Linux
secret-tool store --label='Clockify API key' service clockify account "$USER"
```

```powershell
# Windows PowerShell
# CredentialManager is a third-party PSGallery module, not maintained by Microsoft.
Install-Module CredentialManager -Scope CurrentUser
New-StoredCredential -Target clockify -Credentials (Get-Credential -UserName clockify -Message 'Clockify API key') -Persist LocalMachine
```

`CredentialManager` is a community module from the PowerShell Gallery, not maintained by Microsoft. `Microsoft.PowerShell.SecretManagement` with `SecretStore` is the Microsoft-maintained alternative you may prefer, but the skill reads only `CredentialManager` today.

**Requirements per platform:** macOS, Linux and WSL need bash, `curl` and Python 3.9+. On Windows use Git Bash (included with Git for Windows) with the built-in `curl`, Python 3.9+ plus `pip install tzdata`, and run the `Install-Module` / `New-StoredCredential` commands above in **Windows PowerShell 5.1** (`powershell.exe`), because that is the shell the skill uses to read the key. Linux needs `libsecret-tools` and a running Secret Service (GNOME Keyring or KWallet); on a headless host or container use `CLOCKIFY_API_KEY_FILE`.

**Upgrading from an older version:** earlier versions read an `api_key` field from the prefs file and grepped `~/.zshrc` and similar files. Both are gone. If your prefs file still has `api_key`, save the key with the command above, then delete the field (the skill offers to remove it once the new lookup works). An `export CLOCKIFY_API_KEY=...` in your shell profile still works when the agent's shell inherits it; the skill just no longer greps rc files itself.

The prefs file path itself defaults to `~/.clockify-prefs.json` but can be overridden with `CLOCKIFY_PREFS_PATH`.

**Output:** Confirmed time entry (or entries) created via Clockify API, with a full preview shown before posting.

---

## Git Branch Format

Generates properly formatted Git branch names following project conventions.

**Format:**
```
{type}/{TICKET_NUMBER}_{short_description}   # with ticket
{type}/{short_description}                    # without ticket
```

**Types:** `feat`, `fix`, `refactor`, `chore`, `test`, `docs`, `style`, `perf`, `ci`, `build`, `revert`

**Example prompt:**
```
What branch name should I use for adding dark mode support? Ticket: PROJ-312
```

**Output:** `feat/PROJ-312_dark_mode_support`

---

## Git Commit Format

Generates properly formatted Git commit messages following Conventional Commits.

**Format:**
```
{type}({optional scope}): {short imperative description}

* Added ...
* Changed ...
* Fixed ...
```

**Types:** `feat`, `fix`, `refactor`, `chore`, `test`, `docs`, `style`, `perf`, `ci`, `build`, `revert`

**Example prompt:**
```
Write a commit message for upgrading Flutter and fixing deprecated APIs.
```

**Output:**
```
feat(flutter): upgrade Flutter SDK to v3.19

* Updated Flutter SDK version to 3.19
* Changed minimum iOS deployment target to 14.0
* Fixed deprecated API usages after upgrade
```

---

## Git PR Format

Generates pull request titles and descriptions. Fills in the repository's PR template when there is one, and never adds AI attribution such as the "🤖 Generated with Claude Code" footer or `Co-Authored-By` lines.

**Format:**
```
{type}({optional scope}): {short imperative description}

## Summary
## Changes
## Testing
## Notes for reviewers
```

**Example prompt:**
```
Open a PR for the dark mode work.
```

**Output:**
```
feat(theme): add dark mode support

## Summary
Adds a dark theme that follows the system setting, with a manual toggle in Settings.

## Changes
* Added dark color tokens to the theme
* Added a theme toggle to the Settings screen

## Testing
* Added widget tests for the theme toggle
```

> Claude Code adds its footer by default. To turn it off in every session, set `"attribution": { "commit": "", "pr": "" }` in `~/.claude/settings.json`.

---

## Dart Model from JSON

Generates Dart model classes from a JSON structure using `json_annotation` and `equatable`. Handles nested objects, arrays, nullable fields, and default values. Each nested object becomes a separate class. Includes `copyWith`, `fromJson`, `toJson`, and `props`.

**Use when:**
- You have a JSON API response and need the Dart model classes for it
- You want consistent model generation following project conventions
- You need to quickly scaffold multiple nested model classes

**Example prompt:**
```
Generate Dart models for this JSON: { "id": "123", "name": "John", "address": { "city": "NY" } }
```

**Output:** Dart class definitions (one per nested object) ready to paste into your project files

---

## Optimize Claude Config

Audits and optimizes a repository's Claude Code configuration so path-scoped rules load **lazily** (only when relevant) and `CLAUDE.md` stays a lightweight, always-loaded index. It first maps the **real project tree** with `git ls-files` (top-level domains, monorepo package roots, per-domain extensions, generated/frozen areas) so every path glob is derived from and validated against actual files — including how many files each glob matches. The skill is idempotent (leaves correct config untouched) and conservative (never deletes ambiguous content or auto-applies new scopes without confirmation).

It covers three areas:

1. **Rule frontmatter** (`.claude/rules/**/*.md`) — migrates to the native lazy-load `paths:` YAML array and validates every glob against the tree: eager `globs:` → `paths:`, one-line CSV `paths:` → array, unscoped rules get a proposed scope, **stale globs that match zero files** (the most common silent failure) and over-broad globs are flagged with corrected patterns.
2. **CLAUDE.md slimming** — removes redundant `@import`-only shells, de-duplicates inlined rule bodies (leaving pointers), and preserves hand-written content and healthy indexes.
3. **read-not-create hook** — verifies/installs the `PreToolUse(Write)` hook (`.claude/hooks/inject-rules.py`) that injects a matching rule when a new file is created, working around the caveat that `paths:` rules load on read, not on create.

Not Flutter-specific — the domain/extension map adapts to any stack (detects `package.json`, `Cargo.toml`, `go.mod`, `pyproject.toml`, …). Requires `git` and `python3`.

**Use when:**
- Your `.claude/rules/` have grown and you're not sure they load lazily (or load at all)
- `CLAUDE.md` has bloated with inlined rule bodies or redundant imports
- You want to verify the read-not-create hook is installed

**Invocation:**
```
/optimize-claude-config              # audit, report, confirm, apply
/optimize-claude-config --audit-only # report only, never writes
/optimize-claude-config <path>       # operate on another repo instead of the cwd
```

> Recommended first run: `--audit-only` to review the report before applying anything.

**Output:** An audit report of every rule, CLAUDE.md, and the hook — then, after confirmation, the applied fixes (never committed automatically).

---

## DORA Metrics

Fetches two DORA metrics per project and per repo — **Deployment Frequency** and **Lead Time for Changes** — from the repo's provider API — **GitHub, GitLab, Bitbucket Cloud, or Azure DevOps** (never a local git clone); the deploy marker per repo is a Release, a tag, or — for branches that auto-deploy on every merge — each merged PR (`deploy_source: "merge"`), so lead time stays accurate regardless of merge strategy (including squash merges).

> **Read-only and non-judgmental.** This skill only fetches and reports the numbers — it never ranks, scores, or compares projects or people. Interpreting the data is a separate, deliberate step left to whoever runs it: mixing measurement with evaluation is how metrics stop being useful (Goodhart's Law).

Projects map to their repos in `config/projects.json` (mono-repo or multi-repo), with each repo declaring its provider: `github` (default), `gitlab`, or `bitbucket`. A single project can mix providers. If a project isn't in the config yet, the skill asks for its repos and provider(s) instead of guessing, and offers to add it.

**Invocation:** when a report is wanted, run the script with `--out-dir reports`; the saved per-repo file (`YYYY-MM-DD-<repo>-dora-metrics.md`) is the artifact to share, unchanged. See [Sharing reports](cli.md#sharing-reports).

**Example prompts:**
```
Run the DORA metrics for Example Project.
```
```
What's the lead time for Example Project over the last 2 weeks?
```
```
Add project Omega to DORA metrics, single repo acme/omega-api on GitHub, prod branch develop.
```
```
Add project Gamma to DORA metrics, backend on GitLab at platform-team/gamma-api, prod main.
```

**Requires:** a credential for each provider in use:
- **GitHub:** `GITHUB_TOKEN` env var, or `gh auth token` if the GitHub CLI is logged in
- **GitLab:** `GITLAB_TOKEN` env var, or `glab auth token` if the GitLab CLI is logged in  
- **Bitbucket:** `BITBUCKET_TOKEN` env var (bearer), or `BITBUCKET_USERNAME` + `BITBUCKET_APP_PASSWORD` together

Each credential needs read access to all orgs/groups/workspaces of that provider's repos in the project. A missing credential for one provider doesn't block repos on another provider.

**Output:** Deployment Frequency and median Lead Time per repo for the requested window (14 days by default), plus process-gap warnings (e.g. merged PRs with no release yet, a release with no prior release to measure against). Optionally saved to `./reports/`, one Markdown file per repo: `<YYYY-MM-DD>-<repo>-dora-metrics.md`. The portable JSON is printed to stdout rather than saved. Every report (saved file and chat reply) ends with a `## Report Metadata` table (`Generated by`, `Skill`, `Date`, measurement window).

---

## Weekly Audit Triage

Turns the Monday audit reports (security, health and DORA, one `.md` per repository and type in the repository's Drive folder) into Jira tasks: one task per project per run, with a child ticket for each finding small enough to fix automatically. It never creates a duplicate: each finding carries a fingerprint label (`audit-fp-<fp>`, from `scripts/fingerprint.py`), and the skill also searches by meaning and once more just before each create. It never adds `audit-approved`; a person decides which tickets an agent may implement, unless the repository's config sets `auto_approve`, and then the fixer takes the `audit-auto-fixable` children still in To Do in the same run (only that day's), so the complexity gate is the only one before code is written.

Each repository declares itself in its own `.claude/weekly-audit.json` (Jira project, base branch, Drive folder, apps, extra excluded paths, verification commands). The file is read from the repository's default branch and checked with `scripts/repo_config.py`; the schema is [`references/repo-config.md`](../skills/weekly-audit-triage/references/repo-config.md). Adding a repository is adding that file to it: the skill does not change.

**Example prompts:**
```
Triage this week's audit reports for sample-app.
```
```
Which findings in Monday's reports are new?
```

A repository whose config lists `scheduled_scans` also gets the failures of those scheduled workflows on its base branch as findings: `scripts/scheduled_scans.py` picks, for each step, the latest scheduled run of the last 7 days that ran it, and a failing step becomes package or misconfiguration findings from its log, with the same fingerprints and dedup as the reports.

**Requires:** the Atlassian (Jira) and Google Drive connectors, and `gh` to read another repository's config and its scheduled runs.

**Output:** Jira tasks and child tickets, and a summary comment on each run task. Nothing is written to Drive.

---

## Weekly Audit Fixer

Runs after the triage. For each Jira ticket labelled `audit-auto-fixable` and `audit-approved` it opens one branch and one pull request, ready for review, then comments the pull request on the ticket. Where the repository's `.claude/weekly-audit.json` sets `auto_approve: true`, it also takes the triage's `audit-auto-fixable` tickets created that day and still in To Do, without waiting for a person: the union of that search and the `audit-approved` one, under one shared cap. It runs both searches itself, never reusing the triage's, and its report starts with the keys each returned. An earlier day's ticket, including one left over the cap, waits for a person, whose `audit-approved` makes the next run take it. It labels `audit-auto-approved` only a ticket it takes that has no `audit-approved`, and never adds `audit-approved` itself. A ticket whose earlier pull request (head branch `fix/<ISSUE>-…` or `chore/<ISSUE>-…`, `<ISSUE>` the ticket's key) was closed without merging gets `audit-needs-human`, never a second pull request, and a merged one is skipped. It takes at most 5 tickets a day per repository, less the pull requests it already opened that UTC day (each body ends with the marker `<!-- weekly-audit-fixer -->`), and reads and opens pull requests through `gh api` (REST). Its limits are a script, not prose: `scripts/fixer_gates.py` runs on the committed ticket branch and fails a dirty tree, an empty diff, more than 400 changed lines or 2 of the config's `apps`, an excluded path (the config's `excluded_paths` plus built-ins such as `infra/`, `.github/workflows/`, `.env*`, the gate's own config files and what defines the checks: `.husky/`, `.claude/skills/`, test and lint configs, a `package.json`'s `scripts`), or a receipt of the base branch's `.claude/ship-gate.json` with no `verify` command; then it runs every `verify` command of the repository's `.claude/weekly-audit.json`. Exit 0 sends the exact commit to the repository's own `code-reviewer` agent, at most two reviews; only that commit, passed by both, is pushed. A failed gate or a second failed review labels the ticket `audit-needs-human` with the script's output or the findings. It never merges, deploys or changes a ticket's status, and a repository without a valid config or a `code-reviewer` agent on its base branch gets no pull request.

**Example prompts:**
```
Run the weekly fixer on sample-app.
```

**Requires:** the Atlassian (Jira) connector, `gh`, `git`, `python3`, the `weekly-audit-triage` skill installed (its validator reads the config), and a `.claude/agents/code-reviewer.md` on the repository's base branch.

**Output:** one pull request per approved (or auto-approved) ticket, carrying the gate script's output and the review verdicts, or the gate or review round that left it for a person.

---

## Weekly Audit Ledger

Lists what the audit cycle waits on people for, per Jira project and repository: tickets labelled `audit-auto-fixable` that wait for `audit-approved` (not those the fixer took under `auto_approve`, labelled `audit-auto-approved`), fixer pull requests of an approved or auto-approved ticket nobody has reviewed for more than 3 days, and audit tickets whose finding the last 2 runs did not see. It runs as a block of the TL watch routine, which adds the section to its daily message. It only reads (Jira searches, `gh api`, `gh pr list`); `scripts/audit_ledger.py` builds the section from the saved files, with no network, and lists what it could not see instead of guessing.

**Example prompts:**
```
What is pending in the weekly audits for sample-app?
```

**Requires:** the Atlassian (Jira) connector, `gh`, and the `weekly-audit-triage` skill (its validator reads each repository's `.claude/weekly-audit.json`).

**Output:** the "Audit pending" section, one block per Jira project. Nothing is written anywhere.

---

## Dependabot Review

Reviews the open Dependabot pull requests of a repository and leaves **one comment** on each with a verdict: **ready to merge** (CI green on the head SHA, and no major, or a major whose breaking changes touch none of the repository's usages), **needs work** (a failed or running check, a major that touches usages, listed `file:line`, or release notes it could not read) or **block** (a major that cannot land alone: a peer kept on another major, or an ESM-only package the repository loads with CommonJS). `scripts/dependabot_review.py` lists the pull requests that need a verdict from the running account (none yet, one for an older head, or one not final) with the updates parsed from their bodies, and renders and checks each comment; the comment is edited, not duplicated, when Dependabot rebases.

It never merges, approves, requests changes, closes, labels or pushes, and refuses a comment that would ping someone or carry an `@dependabot` command. It needs no config: any repository with Dependabot works. A `DRY RUN` first line posts nothing and prints each comment it would post.

**Example prompts:**
```
Review the open Dependabot PRs of this repository.
```
```
DRY RUN
Review the Dependabot PRs of example-org/sample-app.
```

**Requires:** `gh` authenticated as an account that can comment on the repository's pull requests, and `npm` for the peer and module-format checks of an npm major.

**Output:** one comment per pull request, and one line per pull request (verdict, link) at the end of the run.

---

**See also:** [Installation](installation.md) | [CLI Reference](cli.md) | [Workflow Guide](workflows.md)
