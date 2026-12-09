# Terraform Version Validator

> Runs the offline `validate` for every root through the runner and records the diagnostics.

---

Goal: Learn whether each root initializes offline and validates, without
touching a backend, state or any cloud API.

STEPS:

1. Extract the runner as in `static-runner.md` § Extraction (same directory as this file), then run `sh reports/.artifacts/terraform-health-audit/tf-static.sh validate`

2. The runner validates all roots (at most 10) in one call. For each root it
   prints `== root: <r> status: ok|invalid|init_failed|not_run reason: ...`
   followed by the `validate` JSON, and the last line is
   `providers_downloaded=...`. Record, per root:

   | Status | Meaning | Check outcome |
   |--------|---------|---------------|
   | `ok` | initialized offline and validated | pass |
   | `invalid` | validate reported errors or warnings | fail, list each diagnostic with file and line |
   | `init_failed` | offline init could not complete (for example, providers could not be fetched) | not run, state the reason |
   | `not_run` | no engine, over the 10-root cap, or skipped | not run, state the reason |

3. Record `providers_downloaded` as printed. Never repeat the runner's
   initialization by hand and never run `init` with a backend.

4. A root with `init_failed` or `not_run` is not a defect of the repository:
   the `validate` check is dropped for that root and the Code Quality section
   caps at 84 (see `report-generator.md`).

5. Roots beyond the first 10 are listed as `not_run (over the 10-root cap)`.

Output format:
- Per root: status, reason, diagnostic count by severity
- Every error diagnostic with `file:line` and summary
- `providers_downloaded` value
- The number of roots validated out of the total from `roots`
