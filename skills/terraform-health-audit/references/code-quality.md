# Terraform Code Quality

> Run the runner's `fmt` and `tflint`, read the `validate` diagnostics and check naming and deprecated syntax for the Terraform/OpenTofu Project Health Audit.

---

Goal: Judge formatting, lint cleanliness, validation and style. Every
terraform, tofu and tflint call goes through the runner; never call those
binaries directly, and never run anything that touches state.

EFFICIENCY REQUIREMENTS:
- Target: 8 or fewer total tool calls for this entire analysis
- Reuse the `validate` result of `version-validator.md` (do not rerun it)

EXECUTION:

1. Extract the runner as in `static-runner.md` § Extraction (same directory as this file), then run `sh reports/.artifacts/terraform-health-audit/tf-static.sh fmt`
   - It ends with `fmt_status=clean|unformatted|not_run:<reason>`
   - `unformatted` lists the files `fmt -check` would change; it never
     rewrites a file
2. Extract the runner as in `static-runner.md` § Extraction (same directory as this file), then run `sh reports/.artifacts/terraform-health-audit/tf-static.sh tflint`
   - Per root: `== root: <r> status: clean|issues|failed|not_run reason: ...`
     followed by the issues
   - `failed` and `not_run` mean the check did not run for that root
3. Read the `validate` diagnostics recorded by `version-validator.md`.

CHECKS:

| # | Check | Tool-free | How to verify |
|---|-------|-----------|---------------|
| 1 | `fmt` is clean | no | runner `fmt_status`; `not_run` means the check is dropped |
| 2 | `validate` reports no errors or warnings | no | runner `validate` statuses; `init_failed`/`not_run` roots are dropped |
| 3 | `tflint` reports no issues | no | runner `tflint` statuses; `failed`/`not_run` roots are dropped |
| 4 | `.tflint.hcl` present with rulesets | yes | the file exists and enables the `terraform` ruleset and the provider ruleset in use |
| 5 | Pre-commit or equivalent enforces fmt/validate/lint | yes | `.pre-commit-config.yaml` with `terraform_fmt`, `terraform_validate`, `terraform_tflint` hooks (for example from `antonbabenko/pre-commit-terraform`), or a Makefile/lefthook equivalent |
| 6 | HashiCorp naming conventions | yes | resource, variable and output names are snake_case; a resource name that repeats its type (`aws_s3_bucket.s3_bucket`) is a finding (the address already carries the type); a resource named `this` or `main` for a single instance is fine |
| 7 | Deprecated or discouraged syntax | yes | `//` and `/* */` comments (the style guide prefers `#`), interpolation-only expressions (`"${var.x}"`), `list()`/`map()` functions, `count` addressed by index where `for_each` fits (reported in Architecture, not recounted here) |
| 8 | Style-guide formatting details | yes | two-space indentation and aligned `=` come from `fmt`; do not recheck by hand |

TOOL-BACKED CHECKS AND SCORING:
Checks 1-3 need a tool. If a tool is missing or a root's status is
`not_run`, `init_failed` or `failed`, that check is dropped for that root,
the remaining checks are re-weighted, and the section caps at 84 (see
`report-generator.md`). Never treat a missing tool as a pass or a fail.

OUTPUT FORMAT:
- `fmt_status` and the unformatted files
- `validate` diagnostics by severity with `file:line`
- `tflint` issues by rule and severity per root; roots where it did not run
- `.tflint.hcl` content summary
- Pre-commit hooks found
- Naming and deprecated-syntax counts with the top files
- Check table with pass / fail / not run per check, and `Score basis: N/M checks`
- Risks and recommendations

SCORING GUIDANCE (Code Quality (Linter & Warnings)):

Strong (85-100): `fmt` clean, `validate` clean, `tflint` clean with a
committed config, hooks enforcing them, consistent naming.

Fair (70-84): a few unformatted files or warnings, or lint config missing,
or checks that did not run (capped at 84).

Weak (0-69): `validate` errors, many tflint issues, formatting not enforced
anywhere, inconsistent naming.
