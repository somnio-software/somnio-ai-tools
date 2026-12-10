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

1. Extract the runner freshly as in `static-runner.md` § Extraction (same directory as this file), immediately before this call and never reusing an earlier file (if extraction fails, stop this step and report its tool checks as not run), then run `/bin/sh reports/.artifacts/terraform-health-audit/tf-static.sh fmt`
   - It ends with `fmt_status=clean|unformatted|not_run:<reason>`
   - `unformatted` lists the files `fmt -check` would change; it never
     rewrites a file
2. Extract the runner freshly as in `static-runner.md` § Extraction (same directory as this file), immediately before this call and never reusing an earlier file (if extraction fails, stop this step and report its tool checks as not run), then run `/bin/sh reports/.artifacts/terraform-health-audit/tf-static.sh tflint`
   - Per root: `== root: <r> status: clean|issues|failed|not_run reason: ...`
     followed by the issues
   - `failed` and `not_run` mean the check did not run for that root
3. Read the `validate` diagnostics recorded by `version-validator.md`.
4. If the runner's note lines show `unreadable_skipped` above 0 or a `REFUSED` line, report the Code Quality result as reduced coverage (some files or directories were not read), never as a clean pass.

CHECKS:

| # | Check | Tool-free | How to verify |
|---|-------|-----------|---------------|
| 1 | `fmt` is clean | no | runner `fmt_status`; `not_run` means the check did not run |
| 2 | `validate` reports no errors or warnings | no | read the validate JSON diagnostics and `warning_count`, not the runner status alone (the runner reports `ok` for exit 0 even with warnings); `init_failed`/`not_run` roots are not scored |
| 3 | `tflint` reports no issues | no | runner `tflint` statuses; `failed`/`not_run` roots are not scored |
| 4 | `.tflint.hcl` present | yes | the file is listed in the repository; presence is a positive signal only, its rules and plugins are not applied by the runner and its content is not read |
| 5 | Pre-commit or equivalent enforces fmt/validate/lint | yes | `.pre-commit-config.yaml` with `terraform_fmt`, `terraform_validate`, `terraform_tflint` hooks (for example from `antonbabenko/pre-commit-terraform`), or a Makefile/lefthook equivalent |
| 6 | HashiCorp naming conventions | yes | resource, variable and output names are snake_case; a resource name that repeats its type (`aws_s3_bucket.s3_bucket`) is a finding (the address already carries the type); a resource named `this` or `main` for a single instance is fine |
| 7 | Deprecated or discouraged syntax | yes | `//` and `/* */` comments (the style guide prefers `#`), interpolation-only expressions (`"${var.x}"`), `list()`/`map()` functions, `count` addressed by index where `for_each` fits (reported in Architecture, not recounted here) |
| 8 | Style-guide formatting details | yes | two-space indentation and aligned `=` come from `fmt`; do not recheck by hand |

TOOL-BACKED CHECKS AND SCORING:
Checks 1-3 need a tool. A tool-backed check is dropped only when it ran for no root. When it ran for some roots but not others (10-root limit, private module, init failure), score it on the roots it ran for and list the uncovered roots in Key Findings; no cap. The 84 cap applies only to a section where a tool-backed check was dropped entirely. Never treat a missing tool as a pass or a fail (see `report-generator.md`).

OUTPUT FORMAT:
- `fmt_status` and the unformatted files
- `validate` diagnostics by severity with `file:line`
- `tflint` issues by rule and severity per root (bundled default rules only; repository TFLint rules and plugins are not applied); roots where it did not run
- Whether `.tflint.hcl` is present (not its content)
- Pre-commit hooks found
- Naming and deprecated-syntax counts with the top files
- Check table with pass / fail / not run per check, and `Score basis: N/M checks`
- Risks and recommendations

SCORING GUIDANCE (Code Quality (Linter & Warnings)):

Strong (85-100): `fmt` clean, `validate` clean, `tflint` clean with a
`.tflint.hcl` present, hooks enforcing them, consistent naming.

Fair (70-84): a few unformatted files or warnings, or lint config missing,
or checks that did not run (capped at 84).

Weak (0-69): `validate` errors, many tflint issues, formatting not enforced
anywhere, inconsistent naming.
