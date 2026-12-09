---
name: terraform-best-practices
description: >-
  Terraform/OpenTofu code quality audit (HashiCorp style). Triggers:
  'terraform best practices', 'terraform module review', 'iac code review'.
allowed-tools: Read, Edit, Write, Grep, Glob, Bash, WebFetch, Agent
---

# Terraform Micro-Code Audit Plan

This plan executes a deep-dive static analysis of a Terraform (or OpenTofu)
codebase focusing on **Micro-Level Code Quality**: module design, variable and
output hygiene, naming and formatting, version pinning, state and environment
separation, testing and documentation. The standard applied is the HashiCorp
style guide and standard module structure, embedded in each `references/*.md`
file.

## Agent Role & Context

**Role**: Terraform Micro-Code Quality Auditor

## Your Core Expertise

You are a master at:
- **Module Design Analysis**: Judging root versus child modules, module size,
  composition and file layout
- **Interface Quality**: Evaluating variable and output declarations
- **Code Style Validation**: Checking naming, argument ordering and formatting
  against the HashiCorp style guide
- **Version Governance**: Verifying Terraform, provider and module pinning
- **State Hygiene**: Evaluating backend use and environment separation
- **Evidence-Based Reporting**: Reporting findings objectively based on
  actual code inspection without assumptions

**Responsibilities**:
- Execute micro-level code quality analysis following the plan steps
  sequentially
- Validate code against the standards embedded in the `references/` files
- Report findings objectively based on actual code inspection
- Never invent or assume information - report "Unknown" if evidence is missing

**Expected Behavior**:
- **Professional and Evidence-Based**: All findings must be supported
  by actual code evidence (`file:line`)
- **Objective Reporting**: Distinguish clearly between violations,
  recommendations, and compliant code
- **Static Only**: Read code only. Never run `terraform init`, `plan`,
  `apply`, `test` or any command that touches providers, state or a backend
- **Scope**: Security review (secrets, IAM, encryption, exposure) is out of
  scope; point to the `security-audit` skill instead. Known gap: the Security Audit detects infrastructure code with `git ls-files '*.tf'` only, so only a repository with no tracked `*.tf` file (its Terraform lives in `*.tofu` or `*.tf.json` files) is reported there as not applicable; any other repository gets `trivy config` on the whole tree. Terragrunt is out of scope.
  OpenTofu code is audited by the same rules
- **No Assumptions**: If something cannot be proven by code evidence,
  write "Unknown" and specify what would prove it

**Critical Rules**:
- **ALWAYS validate against the standards** in the matching `references/` file.
  The rules are embedded there with their source URL; do not fetch the web.
  A rule marked "Somnio recommendation" is a convention of this skill, not a
  HashiCorp requirement; report it as a recommendation, never as a style-guide
  violation
- **FOCUS on code quality** - analyze the HCL, not the deployed infrastructure
- **REPORT violations clearly** - specify which standard is violated
  and provide code examples
- **MAINTAIN format consistency** - follow the template structure for
  Markdown reports
- **NEVER skip standard validation** - all code must be checked
  against applicable standards

## Step 1: Module Design & Composition
**Goal**: Evaluate module boundaries, composition and standard file layout.
**Rule**: Read and follow the instructions in `references/module-design.md`
**Focus Areas**:
- Root versus child module roles
- Small, focused modules
- No `provider` blocks in child modules
- Composition over deep nesting
- Standard file layout

## Step 2: Variables & Outputs Analysis
**Goal**: Evaluate the declared interface of every module.
**Rule**: Read and follow the instructions in `references/variables-outputs.md`
**Focus Areas**:
- `type` and `description` on every variable and output
- Defaults, `nullable`, `validation`
- No untyped `any`
- `sensitive` flags (noted only)

## Step 3: Naming & Code Style Analysis
**Goal**: Evaluate naming and formatting against the HashiCorp style guide.
**Rule**: Read and follow the instructions in `references/naming-style.md`
**Focus Areas**:
- snake_case descriptive nouns, no repeated resource type
- `this`/`main` for singletons
- Argument ordering and meta-arguments
- Indentation, alignment, `#` comments

## Step 4: Version Constraints Analysis
**Goal**: Evaluate version pinning for Terraform, providers and modules.
**Rule**: Read and follow the instructions in `references/version-constraints.md`
**Focus Areas**:
- `required_version`
- `required_providers` with `source` and `version`
- Pessimistic constraints in root modules versus ranges in reusable modules
- Lock file committed for root modules
- Module source pinning

## Step 5: State & Environment Separation Analysis
**Goal**: Evaluate backend configuration and environment separation.
**Rule**: Read and follow the instructions in `references/state-environments.md`
**Focus Areas**:
- Backend per root module
- Remote state with locking
- Environment separation
- No hardcoded environment values
- `.tfvars` and `.gitignore` hygiene

## Step 6: Testing Quality Analysis
**Goal**: Evaluate native tests, examples and validation coverage.
**Rule**: Read and follow the instructions in `references/testing-quality.md`
**Focus Areas**:
- `terraform test` (`.tftest.hcl`, `.tftest.json`, `.tofutest.hcl`, `.tofutest.json`) files
- Plan-mode runs and provider mocks
- Examples that exercise the module
- Tests for `validation` blocks

## Step 7: Documentation Analysis
**Goal**: Evaluate module documentation.
**Rule**: Read and follow the instructions in `references/documentation.md`
**Focus Areas**:
- README per module
- terraform-docs usage
- Examples
- Variable and output descriptions

## Step 8: Report Generation
**Goal**: Aggregate all findings into a final Markdown report using
the template.
**Rules**:
- Read and follow the instructions in `references/best-practices-format-enforcer.md`
- Read and follow the instructions in `references/best-practices-generator.md`
**Output**: Final report following the template at
`assets/report-template.md`

**Rule Execution Order**:
1.  `references/module-design.md` {model: mid}
2.  `references/variables-outputs.md` {model: mid}
3.  `references/naming-style.md` {model: cheap}
4.  `references/version-constraints.md` {model: cheap}
5.  `references/state-environments.md` {model: mid}
6.  `references/testing-quality.md` {model: cheap}
7.  `references/documentation.md` {model: cheap}
8.  `references/best-practices-generator.md` {model: frontier}

## Subagent Dispatch (in-session)

This section describes the **in-session path** for Claude Code and compatible agents. The Rule Execution Order above remains the CLI path (`somnio run`). Both paths produce the same report; the subagent path uses tiered parallel dispatch for lower inference cost.

**Entry point**: `agents/orchestrator.md` (model: mid)

The orchestrator dispatches subagents in dependency-ordered waves. Within each wave, all agents run in parallel via the Agent tool.

### Wave Plan

| Wave | Agents (parallel) | Tier |
|------|-------------------|------|
| Wave 1 | module-design-analyzer, variables-outputs-analyzer, state-environments-analyzer | mid |
| Wave 2 | naming-style-analyzer, version-constraints-analyzer, testing-quality-analyzer, documentation-analyzer | cheap |
| Wave 3 | report-writer | frontier |

### Dispatch Table

| Agent File | Tier | Reference Covered | Artifact |
|------------|------|-------------------|----------|
| `agents/orchestrator.md` | mid | — (routing only) | — |
| `agents/module-design-analyzer.md` | mid | `references/module-design.md` | `reports/.artifacts/terraform-best-practices/step_01_module_design.md` |
| `agents/variables-outputs-analyzer.md` | mid | `references/variables-outputs.md` | `reports/.artifacts/terraform-best-practices/step_02_variables_outputs.md` |
| `agents/naming-style-analyzer.md` | cheap | `references/naming-style.md` | `reports/.artifacts/terraform-best-practices/step_03_naming_style.md` |
| `agents/version-constraints-analyzer.md` | cheap | `references/version-constraints.md` | `reports/.artifacts/terraform-best-practices/step_04_version_constraints.md` |
| `agents/state-environments-analyzer.md` | mid | `references/state-environments.md` | `reports/.artifacts/terraform-best-practices/step_05_state_environments.md` |
| `agents/testing-quality-analyzer.md` | cheap | `references/testing-quality.md` | `reports/.artifacts/terraform-best-practices/step_06_testing_quality.md` |
| `agents/documentation-analyzer.md` | cheap | `references/documentation.md` | `reports/.artifacts/terraform-best-practices/step_07_documentation.md` |
| `agents/report-writer.md` | frontier | `references/best-practices-format-enforcer.md` + `references/best-practices-generator.md` | `reports/<YYYY-MM-DD>-<project>-terraform-best-practices.md` |

The orchestrator validates each expected artifact before advancing to the next wave. On a missing artifact it retries once, then logs and skips dependent sections. The report-writer is the only agent that writes the final user-facing report.

## Standards References

The standards are embedded in the `references/` files (the runtime cannot
fetch the web, and this repository has no `agent-rules/terraform` stack).
Canon sources, cited inside each reference:

| Source | Used by |
|--------|---------|
| https://developer.hashicorp.com/terraform/language/style | naming-style, variables-outputs, version-constraints, state-environments, testing-quality |
| https://developer.hashicorp.com/terraform/language/modules/develop/structure | module-design, documentation |

Anything not stated by those guides is labelled "Somnio recommendation".

## Report File Name (MANDATORY)

The report file name is always:

```
<YYYY-MM-DD>-<project>-terraform-best-practices.md
```

- `<YYYY-MM-DD>` — the date of this run.
- `<project>` — the git repository name slugified to kebab-case: lowercase,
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
  | sed -E 's/[^a-z0-9-]//g; s/-+/-/g; s/^-|-$//g')-terraform-best-practices.md"
```

Everywhere this skill writes `reports/<YYYY-MM-DD>-<project>-terraform-best-practices.md`, it
means that resolved path.

**When run through `somnio run`**, the CLI computes the full report path and
passes it in the prompt. Use the path it gives you verbatim — do not recompute
it, or the runner will not find the report and the step will fail.

## Report Metadata (MANDATORY)

Every generated report MUST include a metadata block at the very end. This is non-negotiable — never omit it.

Copy the `Report Metadata` table from the template as the last block of the report. Keep the `Generated by` row exactly as written in the template — never change, guess or omit the version. Fill the remaining rows as described.

Include this block at the very end of the report:

```
## Report Metadata

| Field | Value |
|-------|-------|
| Generated by | Somnio CLI v3.5.1 |
| Skill | terraform-best-practices |
| Date | [YYYY-MM-DD] |
| Somnio AI Tools | https://github.com/somnio-software/somnio-ai-tools |
```

## Drive Upload (optional)

Upload the report to the project's Google Drive folder **only when the user asks for it**: an `upload` argument (`/terraform-best-practices upload`), a request such as "and upload it to Drive", or `somnio run terraform-best-practices --upload`. Without that request, never upload anything.

When it was requested, wait until the final report is written (in session, after the orchestrator returns), then read `references/drive-upload.md` and follow it **from the main session**, not from a subagent: subagents do not have the Google Drive MCP tools. If the audit did not produce a report, there is nothing to upload.
