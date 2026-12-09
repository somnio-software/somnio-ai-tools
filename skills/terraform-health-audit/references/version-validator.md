# Terraform Version Validator

> Runs the static `validate` (no backend, no state, no plan/apply) for every root through the runner and records the diagnostics.

---

Goal: Learn whether each root initializes (backend disabled; public providers are downloaded) and validates, without
touching a backend, state or any cloud API.

STEPS:

1. Extract the runner freshly as in `static-runner.md` § Extraction (same directory as this file), immediately before this call and never reusing an earlier file (if extraction fails, stop this step and report its tool checks as not run), then run `/bin/sh reports/.artifacts/terraform-health-audit/tf-static.sh validate`

2. The runner validates all roots (at most 10) in one call. For each root it
   prints `== root: <r> status: ok|invalid|init_failed|not_run reason: ...`
   followed by the `validate` JSON, and the last line is
   `providers_downloaded=...`. Record, per root:

   | Status | Meaning | Check outcome |
   |--------|---------|---------------|
   | `ok` | initialized and validated (exit 0; warnings may still exist) | pass; read warnings from the validate JSON `warning_count` and diagnostics, never from the status alone |
   | `invalid` | validate reported errors (`"valid": false`); warnings alone leave the status `ok` | fail, list each diagnostic with file and line |
   | `init_failed` | init could not complete (for example, providers could not be fetched) | not run, state the reason |
   | `not_run` | no engine, over the 10-root cap, or skipped | not run, state the reason |

3. Record `providers_downloaded` as printed. Never repeat the runner's
   initialization by hand and never run `init` with a backend.

   If the note lines show `unreadable_skipped` above 0 or a `REFUSED` line, report reduced coverage (some files or directories were not read), never a clean pass.

4. A root with `init_failed` or `not_run` is not a defect of the repository:
   that root is not scored for `validate`; list it in Key Findings. The Code
   Quality 84 cap applies only if `validate` ran for no root (see
   `report-generator.md`).

5. Roots beyond the first 10 are listed as `not_run (over the 10-root cap)`.

Output format:
- Per root: status, reason, diagnostic count by severity
- Every error diagnostic with `file:line` and summary
- `providers_downloaded` value
- The number of roots validated out of the total from `roots`
