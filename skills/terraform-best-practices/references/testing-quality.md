# Terraform Testing Quality Analysis

> Analyze native Terraform tests, examples and validation coverage.

---

Goal: Evaluate whether modules are covered by native tests and runnable
examples.

STANDARDS SOURCE (embedded, do not fetch the web):
- HashiCorp style guide (Workflow Style: "Write tests for modules"; Integration
  and Unit Testing: run Terraform tests in pre-merge checks or CI/CD; variable
  validation, preconditions, postconditions and check blocks validate deployed
  infrastructure):
  https://developer.hashicorp.com/terraform/language/style
- HashiCorp standard module structure (examples under `examples/`):
  https://developer.hashicorp.com/terraform/language/modules/develop/structure
- The specifics below (`.tftest.hcl`, `command = plan`, `mock_provider`,
  `expect_failures`) are Somnio recommendations built on the native
  `terraform test` framework; mark them as such in findings.

VERSION-AWARE: recommend no feature the pinned `required_version` lacks:
`terraform test` needs 1.6 or later and `mock_provider` 1.7 or later.

STATIC ONLY: read `*.tftest.hcl`, `*.tftest.json`, `*.tofutest.hcl`, `*.tofutest.json`, `*.tf`, `*.tf.json`, `*.tofu`, `*.tofu.json` and CI configuration. Never run
`terraform test` (it can create real infrastructure). OpenTofu `tofu test` files
are judged by the same rules.

DISCOVERY: `Glob **/*.tftest.hcl`, `**/*.tftest.json`, `**/*.tofutest.hcl` and `**/*.tofutest.json`, `**/examples/**`,
`**/tests/**`; grep CI files (`.github/workflows`, `.gitlab-ci.yml`, etc.) for
`terraform test`, `tofu test`, `terraform validate`, `tflint`.

ANALYSIS TARGETS:
1.  **Native Tests Exist** (HashiCorp: write tests for modules):
    *   Each reusable module has at least one native test file (`*.tftest.hcl`, `*.tftest.json`, or for
        OpenTofu `*.tofutest.hcl`/`*.tofutest.json`) in `tests/` or the module root.
    *   Report the share of modules with tests; root modules applied directly
        are lower priority than reusable modules.

2.  **Plan-Mode Runs** (Somnio recommendation):
    *   Fast, side-effect-free checks use `run` blocks with `command = plan`.
        Flag test files whose runs all use `command = apply` without need (they
        create real resources and are slow and costly).
    *   Assertions use `assert` blocks with a meaningful `error_message`; flag
        `run` blocks with no assertions.

3.  **Mocks** (Somnio recommendation):
    *   Unit-style tests use `mock_provider` (or `override_resource` /
        `override_data`) so they run without credentials.
    *   Flag tests that need live provider credentials with no mock path.

4.  **Validation Tests** (HashiCorp validation, Somnio recommendation for tests):
    *   Each variable `validation` block, `precondition` and `postcondition` has
        a test using `expect_failures`.

5.  **Examples** (HashiCorp):
    *   Reusable modules ship at least one example under `examples/`, using the
        source address an external caller would use.
    *   Somnio recommendation: examples are exercised by a test or CI
        `terraform validate`.

6.  **CI Integration** (HashiCorp: run tests in pre-merge checks or CI/CD):
    *   Record whether CI runs `terraform test`/`tofu test`, `validate` and a
        linter. Evidence only.

OUTPUT FORMAT:
*   **Overview**: Modules, test files and examples analyzed, quality score (0-100).
*   **Violations**: List specific file paths and lines violating the above rules.
    *   Format: `[File](path) : [Line] - [Issue Description]`
    *   Mark each violation as `style guide` or `Somnio recommendation`.
*   **Compliance**: Highlight good examples found in the codebase.
*   **Recommendations**: Specific refactoring suggestions for violations.
