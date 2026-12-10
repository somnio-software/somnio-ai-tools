# Terraform Testing Analysis

> Find and classify tests of the Terraform/OpenTofu repository statically. Nothing is executed.

---

Goal: Inventory and judge the tests by reading them. NEVER run
`terraform test` or `tofu test`: its `run` blocks default to apply, so a run
could create real infrastructure. Never run Terratest, `go test`, or any
example either. Classification is static.

EFFICIENCY REQUIREMENTS:
- Target: 6 or fewer total tool calls for this entire analysis
- Batch `find` and `grep -c`; read only a sample of test files for quality
- No tool is needed, so every check here is tool-free

WHAT TO FIND:
- `*.tftest.hcl` and `*.tftest.json` (Terraform), `*.tofutest.hcl` and `*.tofutest.json` (OpenTofu)
  files, in a `tests/` directory or the module root
- Terratest: `*_test.go` importing `github.com/gruntwork-io/terratest`
- `examples/` directories (each a runnable root that doubles as a smoke test)
- CI steps that run any of the above

CHECKS:

| # | Check | Tool-free | How to verify |
|---|-------|-----------|---------------|
| 1 | Native test files exist | yes | count `*.tftest.hcl` and `*.tftest.json` files (for OpenTofu also `*.tofutest.hcl` and `*.tofutest.json`) in a `tests/` directory or the module root; note that `terraform test` needs Terraform 1.6 or later, so a repo pinned lower cannot use them and the finding is to raise `required_version` first |
| 2 | `run` blocks use `command = plan` where possible | yes | count `command = plan` versus default/`apply` runs per file; apply-mode runs create real resources and are a risk finding unless the file mocks the provider |
| 3 | Providers are mocked in apply-mode tests | yes | `mock_provider` blocks and `override_resource`/`override_data`/`override_module` (`mock_provider` needs Terraform 1.7 or later; do not recommend it for an older pin) |
| 4 | Negative cases covered | yes | `expect_failures` in `run` blocks, matched to `validation` blocks and checks in the module |
| 5 | Terratest or equivalent integration tests | yes | `*_test.go` files using Terratest; note they apply for real and need credentials, so they are a risk to run, never run by this audit |
| 6 | `examples/` per reusable module | yes | each module with a runnable example directory |
| 7 | Tests run in CI | yes | a CI step that runs `terraform test`, `go test` for Terratest or equivalent; scan the CI files yourself (the list under FILES TO READ in `cicd-analysis.md`) because the CI/CD step runs in parallel and its artifact may not exist; do not depend on it |
| 8 | Test coverage of modules | yes | modules with at least one test file versus modules without: report `N/M` modules |

COVERAGE:
No coverage tool exists for Terraform. The report uses the canonical
fallback: `Not measured (no coverage tool detected/configured)`, in both the
scorecard line and the Testing `**Code Coverage:**` field. Module test
coverage `N/M` is a count in Counts & Metrics, never a percentage of lines.

OUTPUT FORMAT:
- Test files by type: native tests, Terratest, examples
- Native tests: `run` blocks by command (plan / apply), mocked providers,
  `expect_failures` count
- Modules with and without tests (`N/M`)
- Tests run in CI yes/no
- Check table with pass / fail per check
- Risks (apply-mode tests without mocks, tests that need credentials) and
  recommendations (version-aware)

SCORING GUIDANCE (Testing):

Strong (85-100): native tests or Terratest cover most modules, mostly
plan-mode or mocked, negative cases covered, tests run in CI.

Fair (70-84): tests exist for some modules or run only locally, or rely on
apply-mode runs without mocks.

Weak (0-69): no tests, or only an unreferenced example directory.

This section has no tool-backed check, so no cap applies.
