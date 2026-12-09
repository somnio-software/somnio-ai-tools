# Terraform CI/CD Analysis

> Read CI/CD configuration and judge the plan/apply pipeline of the Terraform/OpenTofu repository.

---

Goal: Find the automation that formats, validates, lints, plans and applies
the code, and judge its gates. Read configuration only; this step never
triggers or replays a pipeline and never runs `plan` or `apply` itself.

EFFICIENCY REQUIREMENTS:
- Target: 8 or fewer total tool calls for this entire analysis
- Read 3-5 workflow files per call; batch `grep` across `.github/workflows/`
- Reference the repository inventory artifact for roots and environments

FILES TO READ:
- `.github/workflows/*.yml`, `.gitlab-ci.yml`, `Jenkinsfile`,
  `bitbucket-pipelines.yml`, `.circleci/config.yml`, `azure-pipelines.yml`
- `atlantis.yaml`, `.terraform-docs.yml` mentions, HCP Terraform / Terraform
  Cloud workspace configuration in repo (`cloud {}` blocks, `tfe` provider
  resources)
- `.pre-commit-config.yaml` (hooks are covered in `code-quality.md`; here only
  note whether CI runs them)

CHECKS:

| # | Check | Tool-free | How to verify |
|---|-------|-----------|---------------|
| 1 | CI configuration exists | yes | any file above; none found is a high-impact finding |
| 2 | CI runs `fmt -check` | yes | a step running `terraform fmt -check` or `tofu fmt -check` |
| 3 | CI runs `validate` | yes | a step running `validate` after `init -backend=false` or a real init |
| 4 | CI runs `tflint` | yes | a workflow step that actually invokes `tflint` (a `run:` line calling it, or an action that runs it); `setup-tflint` only installs the binary and earns no lint credit on its own |
| 5 | Plan runs on pull request | yes | `pull_request` trigger with a `plan` step, or Atlantis autoplan, or an HCP speculative plan |
| 6 | Apply is gated | yes | apply only on `main`/protected branch, behind a protected `environment` with required reviewers, a manual approval or `workflow_dispatch`, or Atlantis `apply_requirements`; an apply that runs on every pull request push is CRITICAL |
| 7 | Saved plan reused by apply | yes | `plan -out=<file>` then `apply <file>` (artifact or cache); an apply that re-plans with `-auto-approve` loses what was reviewed |
| 8 | Engine version pinned in CI | yes | `terraform_version`/`tofu_version` input on the setup action, or an image tag; `latest` or an unset version is a finding |
| 9 | Per-root or per-environment coverage | yes | a matrix, path filters or one job per root so each root is planned; roots no job references are findings |
| 10 | Workflow hygiene | yes | `needs:` ordering, `concurrency` per root so two applies cannot race |

NOTES:
- CI/CD here is scored: plan and apply pipelines are part of this section.
  Do not apply any "no deployment workflows" exclusion.
- Encryption, secrets, credential handling, OIDC and pinned action versions are security topics for `security-audit`;
  note the mechanism for context but never score it.
- Atlantis and HCP Terraform replace the YAML steps: a check passes when the
  same behavior is declared in `atlantis.yaml` or the workspace settings found
  in the repo. Settings that live only in a web UI are "not declared in
  repository", never "missing".
- No CI configuration at all caps nothing; every check simply fails.

OUTPUT FORMAT:
- CI system(s) and workflow inventory with purposes
- Per workflow: triggers, fmt/validate/tflint/plan/apply steps, approvals,
  engine version
- Plan-on-PR, apply-gating and saved-plan findings with `file:line`
- Roots covered versus roots not referenced
- Atlantis / HCP Terraform configuration found
- Check table with pass / fail per check
- Missing CI/CD configurations, risks and recommendations

SCORING GUIDANCE (CI/CD):

Strong (85-100): fmt, validate and tflint gate every pull request, plan on
PR, apply gated and using the saved plan, engine pinned, every root covered.

Fair (70-84): quality gates present but plan or apply gating is partial, or
the engine is unpinned, or a root is not covered.

Weak (0-69): no CI, or CI without gates, or an ungated apply.

This section has no tool-backed check, so no cap applies.
