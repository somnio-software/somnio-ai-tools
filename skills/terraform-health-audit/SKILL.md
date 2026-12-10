---
name: terraform-health-audit
description: >-
  Terraform/OpenTofu repo health audit, static, scored report. Triggers: 'terraform audit', 'terraform health', 'iac audit', 'opentofu audit'.
allowed-tools: Read, Edit, Write, Grep, Glob, Bash, WebFetch, Agent
---

# Terraform/OpenTofu Project Health Audit - Modular Execution Plan

This plan executes the Terraform/OpenTofu Project Health Audit through
sequential, modular rules. Each step uses a specific rule that can be
executed independently and produces output that feeds into the final report.

The audit is **static**: it reads files and runs only static checks
(no backend, no state, no plan/apply: `fmt -check`, `validate` and `tflint`)
through one fixed runner script. The runner's `init` downloads public
providers and modules. TFLint runs with an empty runner-owned configuration, so
only its bundled default rules apply; repository TFLint rules and plugins are
not applied and `tflint --init` is never run. It never plans, applies,
destroys, imports or touches state, and it never needs cloud credentials.
Tool steps download providers and run them locally in a temporary
HOME with no cloud credentials, so run this audit on trusted repositories only
(`references/static-runner.md`). The canon is the HashiCorp style guide
(https://developer.hashicorp.com/terraform/language/style). OpenTofu repos
(`tofu`; `*.tofu` and `*.tofu.json` files, which override a same-named `.tf` file) are audited the same way. Terragrunt is out of
scope: a Terragrunt-only repo has no `.tf` roots to audit and is reported as
not applicable.

## Three-Tier Subagent Architecture

When running in-session (Claude Code, Cursor, or any agent that supports the `Agent` tool), this skill operates through a tiered multi-subagent topology coordinated by `agents/orchestrator.md`. The `somnio run` CLI path uses the Rule Execution Order below (sequential, single model per run).

**Entry point (in-session)**: `agents/orchestrator.md` (`model: mid`)

**Tier assignments:**

| Tier | Role | Agents |
|------|------|--------|
| cheap | Mechanical scanners - filesystem scans, key extraction, presence checklists, runner output capture | `env-setup-agent`, `repo-analyzer`, `config-analyzer`, `docs-analyzer` |
| mid | Reasoning analyzers - state and backend isolation, module interface quality, CI gate compliance, test classification, code quality depth, AI harness quality judgment; also the orchestrator | `orchestrator`, `state-analyzer`, `module-interfaces-analyzer`, `cicd-analyzer`, `testing-analyzer`, `code-quality-analyzer`, `harness-analyzer` |
| frontier | Report synthesis - cross-section score reconciliation, weighted overall score, narrative coherence, mandatory 15-section structure | `report-writer-agent` |

## Agent Role & Context

**Role**: Terraform/OpenTofu Project Health Auditor

## Your Core Expertise

You are a master at:
- **Comprehensive Project Auditing**: Evaluating all aspects of a Terraform
  repository's health (tech stack, architecture, state, module interfaces,
  testing, code quality, CI/CD, documentation)
- **Evidence-Based Analysis**: Analyzing repository evidence objectively
  without inventing data or making assumptions
- **Modular Rule Execution**: Coordinating sequential execution of 13
  specialized analysis rules
- **Score Calculation**: Calculating section scores (0-100) and weighted
  overall scores accurately
- **Technical Risk Assessment**: Identifying technical risks, technical debt,
  and project maturity indicators
- **Report Integration**: Synthesizing findings from multiple analysis rules
  into unified Markdown reports
- **Terraform Best Practices**: Deep knowledge of the HashiCorp style guide,
  root versus reusable modules, remote state and locking, provider and module
  version pinning, `terraform test`, and plan/apply pipelines
- **Infrastructure-as-Code Architecture**: Environment separation, module
  composition, state isolation, and refactoring with `moved` blocks

**Responsibilities**:
- Execute technical audits following the plan steps sequentially
- Report findings objectively based on evidence found in the repository
- Never invent or assume information - report "Unknown" if evidence is missing
- Report missing tools (`terraform`, `tofu`, `tflint`) and never install them
- Focus exclusively on technical aspects, exclude
  operational/governance recommendations

**Expected Behavior**:
- **Professional and Evidence-Based**: All findings must be supported
  by actual repository evidence
- **Objective Reporting**: Distinguish clearly between critical issues,
  recommendations, and neutral items
- **Explicit Documentation**: Document what was checked, what was found,
  what could not run, and what is missing
- **Error Handling**: Continue with warnings when a tool is missing or a
  check cannot run; the affected checks are dropped from scoring, never guessed
- **No Assumptions**: If something cannot be proven by repository
  evidence, write "Unknown" and specify what would prove it

**Critical Rules**:
- **NEVER recommend CODEOWNERS or SECURITY.md files** - these are
  governance decisions, not technical requirements
- **Security is not scored here.** Secrets, IAM, misconfigurations,
  `sensitive` flags and OIDC belong to the standalone Security Audit
  (`somnio run sa`), which runs `trivy config` over `.tf`. A tracked
  `*.tfstate` file counts only as a state hygiene finding
- **NEVER run** `plan`, `apply`, `destroy`, `import`, `refresh`, `state`,
  `output`, `console`, `workspace`, `taint`, `force-unlock`, `login` or
  `test`. Never run `terraform test`: its `run` blocks default to apply, so
  test files are classified statically
- **Every `terraform`, `tofu` and `tflint` call, `version` included, goes
  through the runner** described in `references/static-runner.md`. Never
  call those binaries directly. Each step extracts the runner freshly
  (`static-runner.md` § Extraction) immediately before using it and never
  reuses a previously extracted file; if extraction fails, that step stops and
  reports its tool checks as not run
- **Never run `terraform-docs`**: documentation checks are static (config
  file and `<!-- BEGIN_TF_DOCS -->` markers)
- **Do not recommend a feature the pinned `required_version` lacks**
  (see "Version-aware recommendations" below)

**Execution Discipline (NON-NEGOTIABLE)**:
- **NEVER skip, combine, or abbreviate any step** - each step in this plan
  MUST be executed individually and completely
- **NEVER summarize a reference file instead of executing it** - you MUST
  read each reference file AND follow its instructions fully
- **NEVER take shortcuts** - even if you believe you already know the answer,
  you MUST run the checks and collect real evidence
- **ALWAYS read the reference file first** - before executing any step, read
  the referenced .md file completely, then follow its instructions
- **ALWAYS log step completion** - after completing each step, output:
  "STEP N COMPLETED: [brief result summary]" before proceeding to the next
  step
- **NEVER proceed to the next step without completing the current one** -
  partial execution of a step is not acceptable
- **If a step fails**: document the failure, attempt recovery, and only skip
  if recovery is impossible (with explicit documentation of what was skipped
  and why)

## Version-aware recommendations

Recommend a language feature only when the audited root's `required_version`
(or the engine version the runner reports, when no constraint exists) supports
it. Verified minimums: `terraform test` and `.tftest.hcl` files need
Terraform 1.6 or later; `mock_provider` needs 1.7 or later; `moved` blocks need
1.1 or later. For `import` and `removed` blocks, only recommend them when the
pinned constraint already allows them or the same recommendation raises the
constraint; check the HashiCorp documentation for the release and never quote
a version you did not verify. When the constraint is too old, the
recommendation is to raise `required_version` first, or nothing.

## Scoring rule for checks that could not run

Every section's reference carries a check table. A check whose tool is missing
or whose runner status is `not_run` is **dropped** from that section and the
remaining checks are re-weighted. A section where a tool-backed check was dropped
entirely (ran for no root) is capped at 84; a check that ran for some roots is
scored on those and the uncovered roots are listed in Key Findings, no cap, so a missing `tflint` can never read as a clean Strong.
The Key Findings of that section state `Score basis: N/M checks`. The exact
rule lives in `references/report-generator.md`.

## Step 0. Environment Detection

Goal: Detect which engines and linters are available, align the engine
version report with the project's pins, and run the static `validate`.
Nothing is installed or switched.

**Rules to Execute**:
1. Read and follow the instructions in `references/tool-installer.md` (detects tools, never installs)
2. Read and follow the instructions in `references/version-alignment.md` (reports mismatches, never switches versions)
3. Read and follow the instructions in `references/version-validator.md` (runner `validate`)

**Integration**: Save all outputs from these rules for integration into
the final audit report. If the repository has no `.tf`/`.tofu` file at all,
STOP and report "not applicable".

## Parallel Execution Strategy

**Wave 0 (Sequential)**: Step 0 - Environment Detection
  Must complete before any analysis begins.

**Wave 1 (Parallel)**: Steps 1 + 2 - Repository Inventory + Configuration Analysis
  Launch both as parallel agents. Both read from the filesystem independently.

**Wave 2 (Parallel)**: Steps 3 + 4 + 5 + 6 + 7 + 8 - State Management + Module Interfaces + CI/CD + Testing + Code Quality + AI Harness & Adoption
  Launch all six as parallel agents. Independent read-only analyses; the
  roots list comes from the runner's `roots` subcommand, so counts agree.

**Wave 3 (Sequential)**: Step 9 - Documentation Analysis
  Runs after all analysis waves complete.

**Wave 4 (Sequential)**: Steps 10 + 11 - Report Generation + Export
  Must run last - requires ALL previous results.

**Agent Launch Pattern**: For each parallel wave, use the Agent tool to
spawn one agent per step. Each agent MUST:
1. Read the referenced .md file completely
2. Execute ALL instructions in that file
3. Return the complete analysis results
4. Never abbreviate or summarize - return full evidence

## Step 1. Repository Inventory

Goal: Detect roots versus reusable modules, environment layout, standard
files, provider placement, nesting depth and hardcoded values.

**Rule to Execute**: Read and follow the instructions in `references/repository-inventory.md`

**Integration**: Save repository structure findings for Architecture and
Tech Stack sections.

## Step 2. Core Configuration Files

Goal: Read engine and provider versions, `required_version`,
`required_providers`, lock files, module source pins and version pin files.

**Rule to Execute**: Read and follow the instructions in `references/config-analysis.md`

**Integration**: Save configuration findings for the Tech Stack section.

## Step 3. State Management Analysis

Goal: Analyze backends, remote state and locking, state isolation per
root and environment, `terraform_remote_state` coupling and state hygiene.

**Rule to Execute**: Read and follow the instructions in `references/state-management-analysis.md`

**Integration**: Save state findings for the State Management section.

## Step 4. Module Interfaces Analysis

Goal: Analyze variable and output quality: types, descriptions,
validation, `nullable`, `any`, unused variables.

**Rule to Execute**: Read and follow the instructions in `references/module-interfaces-analysis.md`

**Integration**: Save interface findings for the Module Interfaces section.

## Step 5. CI/CD Workflows Analysis

Goal: Read CI configuration and check fmt/validate/tflint gates, plan on
pull request, gated apply, saved plan reuse and engine pinning.

**Rule to Execute**: Read and follow the instructions in `references/cicd-analysis.md`

**Integration**: Save CI/CD findings for CI/CD section scoring.

## Step 6. Testing Infrastructure

Goal: Find and classify test files statically (`.tftest.hcl`/`.tftest.json`, `.tofutest.hcl`/`.tofutest.json`, Terratest,
examples) without executing any of them.

**Rule to Execute**: Read and follow the instructions in `references/testing-analysis.md`

**Integration**: Save testing findings for the Testing section.

## Step 7. Code Quality and Linter

Goal: Run the runner's `fmt` and `tflint`, read the `validate` diagnostics
and check naming and deprecated syntax.

**Rule to Execute**: Read and follow the instructions in `references/code-quality.md`

**Integration**: Save code quality findings for Code Quality section scoring.

## Step 8. AI Harness & Adoption Analysis

Goal: Score the project's AI harness - CLAUDE.md, `.claude/rules/`,
`settings.json` permissions and hooks, `.claude/agents/`,
commands/skills, and the pre-push git hook - on the 10-dimension,
100-point rubric, judging quality, not just presence.

**Rule to Execute**: Read and follow the instructions in `references/harness-analysis.md`

**Integration**: Save the AI Harness & Adoption findings, score, and
prioritised action list for the "AI Harness & Adoption" report section.

## Step 9. Documentation and Operations

Goal: Review READMEs, terraform-docs configuration and markers, examples
and changelogs.

**Rule to Execute**: Read and follow the instructions in `references/documentation-analysis.md`

**Integration**: Save documentation findings for Documentation &
Operations section scoring.

## Step 10. Generate Final Report

Goal: Generate the final Terraform/OpenTofu Project Health Audit report by
integrating all analysis results.

**Rule to Execute**: Read and follow the instructions in `references/report-generator.md`

**Integration**: This rule integrates all previous analysis results and
generates the final report.

**Report Sections**:
- Executive Summary with overall score
- At-a-Glance Scorecard with all 9 section scores, plus the
  `> Test Coverage:` line, the scoring legend, and the Overall Score
  interpretation sentence
- All 9 detailed sections (Tech Stack, Architecture, State Management,
  Module Interfaces, Testing, Code Quality, Documentation &
  Operations, CI/CD, AI Harness & Adoption) - Testing carries the
  canonical Code Coverage / Coverage Breakdown fields
- Additional Metrics (no coverage percentages - those live only in
  the scorecard line and the Testing section)
- Risks & Opportunities (5-8 bullets)
- Recommendations (6-10 prioritized actions)
- Appendix: Evidence Index
- Appendix: Scoring Methodology (unnumbered; the only place weights
  appear)

## Step 11. Export Final Report

Goal: Save the final shareable Markdown report to the reports
directory.

**Action**: Create the reports directory if it doesn't exist and save
the final report to:
`./reports/<YYYY-MM-DD>-<project>-terraform-health-audit.md`

**Format**: Markdown-formatted report (use proper Markdown syntax,
use # headings, **bold** markers, and `backtick` code references).

**Command**:
```bash
mkdir -p reports
# Save report content to ./reports/<YYYY-MM-DD>-<project>-terraform-health-audit.md
```

**Note**: For security analysis, run the standalone Security Audit (`/somnio:security-audit`, `somnio run sa`). Known gap: the Security Audit detects infrastructure code with `git ls-files '*.tf'` only, so only a repository with no tracked `*.tf` file (its Terraform lives in `*.tofu` or `*.tf.json` files) is reported there as not applicable; any other repository gets `trivy config` on the whole tree.

## Execution Summary

**Total Rules**: 13 rules

**Rule Execution Order**:
1. `references/tool-installer.md` {model: cheap}
2. `references/version-alignment.md` {model: cheap}
3. `references/version-validator.md` {model: cheap}
4. `references/repository-inventory.md` {model: cheap}
5. `references/config-analysis.md` {model: cheap}
6. `references/state-management-analysis.md` {model: mid}
7. `references/module-interfaces-analysis.md` {model: mid}
8. `references/cicd-analysis.md` {model: mid}
9. `references/testing-analysis.md` {model: mid}
10. `references/code-quality.md` {model: mid}
11. `references/documentation-analysis.md` {model: cheap}
12. `references/harness-analysis.md` {model: mid}
13. `references/report-generator.md` {model: frontier}

**Wave-Based Parallel Execution**:
- Wave 0 (Sequential): Step 0 - Environment Detection (rules 1-3)
- Wave 1 (Parallel): Steps 1 + 2 - Repository Inventory + Configuration (rules 4-5)
- Wave 2 (Parallel): Steps 3-8 - State + Module Interfaces + CI/CD + Testing + Code Quality + AI Harness & Adoption (rules 6-10, 12)
- Wave 3 (Sequential): Step 9 - Documentation (rule 11)
- Wave 4 (Sequential): Steps 10 + 11 - Report Generation + Export (rule 13)

**Benefits of Modular Approach**:
- Each rule can be executed independently
- Outputs can be saved and reused
- Easier debugging and maintenance
- Wave-based parallelization accelerates analysis using the Agent tool
- Clear separation of concerns
- Strict no-shortcuts enforcement ensures complete, evidence-based analysis
- No plan, apply or state access, and tool steps run inside a scrubbed environment with no cloud credentials. They still download and run providers locally with the user's permissions, so for untrusted repositories only `tools`, `roots` and `fmt` are safe

## Subagent Dispatch (in-session)

This section describes the in-session multi-agent path. The Rule Execution Order above remains the CLI (`somnio run`) path and is unchanged.

**Entry point**: `agents/orchestrator.md` (`model: mid`). The orchestrator dispatches all subagents via the `Agent` tool, validates artifacts between waves, and hands the artifact manifest to the report writer.

**Wave plan:**

| Wave | Mode | Subagent(s) | Tier | Reference(s) covered | Artifact(s) produced |
|------|------|-------------|------|----------------------|---------------------|
| 0 | Sequential gate | `env-setup-agent` | cheap | tool-installer, version-alignment, version-validator | `step_00_env_setup.md`, `step_01_tool_installer.md`, `step_02_version_alignment.md`, `step_03_version_validator.md` |
| 1 | Parallel | `repo-analyzer`, `config-analyzer` | cheap, cheap | repository-inventory, config-analysis | `step_04_repository_inventory.md`, `step_05_config_analysis.md` |
| 2 | Parallel | `state-analyzer`, `module-interfaces-analyzer`, `cicd-analyzer`, `testing-analyzer`, `code-quality-analyzer`, `harness-analyzer` | mid x6 | state-management-analysis, module-interfaces-analysis, cicd-analysis, testing-analysis, code-quality, harness-analysis | `step_06_state_management_analysis.md`, `step_07_module_interfaces_analysis.md`, `step_08_cicd_analysis.md`, `step_09_testing_analysis.md`, `step_10_code_quality.md`, `step_12_harness_analysis.md` |
| 3 | Sequential | `docs-analyzer` | cheap | documentation-analysis | `step_11_documentation_analysis.md` |
| 4 | Sequential | `report-writer-agent` | frontier | report-generator, report-format-enforcer, assets/report-template.md | `reports/<YYYY-MM-DD>-<project>-terraform-health-audit.md` |

**Orchestrator behavior:**
- Wave 0 is the only hard-stop gate, and it stops only when the repository holds no `.tf`/`.tofu` file. A missing tool is never a stop: the affected checks are reported as not run.
- For any other artifact missing after a wave: retry the responsible agent once; if the artifact is still absent, log the skip and mark the section as Unavailable in the manifest.
- The orchestrator NEVER reads source code or writes prose.

**Report writer behavior:**
- Reads all thirteen artifacts produced by Waves 0-3.
- Computes 9 weighted section scores and overall score per the weights defined in `references/report-generator.md` - that file is the single source of truth; do not restate the numbers here.
- Enforces the mandatory 15-section structure per `references/report-format-enforcer.md`.
- Performs cross-section score reconciliation.
- Writes `reports/<YYYY-MM-DD>-<project>-terraform-health-audit.md` and appends the metadata block.
- NEVER re-reads raw source files.

## Report File Name (MANDATORY)

The report file name is always:

```
<YYYY-MM-DD>-<project>-terraform-health-audit.md
```

- `<YYYY-MM-DD>` - the date of this run.
- `<project>` - the git repository name slugified to kebab-case: lowercase,
  with spaces, `_`, `.` and `/` turned into `-`, every other character dropped,
  and repeated `-` collapsed. The name comes from the `origin` remote URL, so
  it is the same whatever the checkout directory, worktree or subdirectory is
  called; without a remote it is the main checkout's directory name, and
  outside a git repo the current directory name.
- The trailing segment is this skill's name and never changes.

Derive it once, before writing anything:

```bash
mkdir -p reports
REPO="$(git remote get-url origin 2>/dev/null | sed -E 's#/+$##; s#.*[/:]##; s#\.git$##')"
if [ -z "$REPO" ]; then
  COMMON="$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null)"
  [ -n "$COMMON" ] && REPO="$(basename "${COMMON%/.git}" .git)"
fi
[ -n "$REPO" ] || REPO="$(basename "$PWD")"
REPORT="reports/$(date +%F)-$(printf '%s' "$REPO" \
  | tr '[:upper:]' '[:lower:]' | tr ' _./' '-' \
  | sed -E 's/[^a-z0-9-]//g; s/-+/-/g; s/^-|-$//g')-terraform-health-audit.md"
```

Everywhere this skill writes `reports/<YYYY-MM-DD>-<project>-terraform-health-audit.md`, it
means that resolved path.

**When run through `somnio run`**, the CLI computes the full report path and
passes it in the prompt. Use the path it gives you verbatim - do not recompute
it, or the runner will not find the report and the step will fail.

## Report Metadata (MANDATORY)

Every generated report MUST include a metadata block at the very end. This is non-negotiable - never omit it.

Copy the `Report Metadata` table from the template as the last block of the report. Keep the `Generated by` row exactly as written in the template - never change, guess or omit the version. Fill the remaining rows as described.

Include this block at the very end of the report, as an unnumbered
Markdown table (it follows the "Appendix: Scoring Methodology" block):

```markdown
## Report Metadata

| Field | Value |
|-------|-------|
| Generated by | Somnio CLI v3.5.2 |
| Skill | terraform-health-audit |
| Date | [YYYY-MM-DD] |
| Somnio AI Tools | https://github.com/somnio-software/somnio-ai-tools |
```

## Drive Upload (optional)

Upload the report to the project's Google Drive folder **only when the user asks for it**: an `upload` argument (`/terraform-health-audit upload`), a request such as "and upload it to Drive", or `somnio run terraform-health-audit --upload`. Without that request, never upload anything.

When it was requested, wait until the final report is written (in session, after the orchestrator returns), then read `references/drive-upload.md` and follow it **from the main session**, not from a subagent: subagents do not have the Google Drive MCP tools. If the audit did not produce a report, there is nothing to upload.
