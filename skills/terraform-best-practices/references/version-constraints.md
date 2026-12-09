# Terraform Version Constraints Analysis

> Analyze version pinning for Terraform core, providers and modules.

---

Goal: Evaluate whether Terraform, provider and module versions are pinned
deliberately and the dependency lock file is handled correctly.

STANDARDS SOURCE (embedded, do not fetch the web):
- HashiCorp style guide (Version Pinning, Workflow Style, .gitignore):
  https://developer.hashicorp.com/terraform/language/style
- Rules not stated in that page are marked "Somnio recommendation".

STATIC ONLY: read `*.tf`, `*.tf.json`, `*.tofu`, `*.tofu.json`, `.terraform.lock.hcl` and `.gitignore`. Never run
`terraform init` or `providers lock`. OpenTofu code is judged by the same rules.

ANALYSIS TARGETS:
1.  **Terraform Core Version** (HashiCorp):
    *   Set a minimum Terraform version with `required_version`.
    *   The style guide places a single `terraform` block in `terraform.tf`.
    *   Flag configurations with no `required_version`.
    *   Version-aware: recommend no feature the pinned `required_version`
        lacks (`terraform test` 1.6+, `mock_provider` 1.7+, `moved` 1.1+,
        S3 `use_lockfile` experimental in 1.10, GA in 1.11).

2.  **Provider Requirements** (HashiCorp):
    *   Pin provider versions in `required_providers`.
    *   Somnio recommendation: each entry declares both `source` and `version`
        (an entry with only `version`, or a bare string, is incomplete).
    *   Flag provider blocks for which no `required_providers` entry exists.

3.  **Constraint Style** (Somnio recommendation, consistent with the guide's
    "pin versions"):
    *   Root modules use pessimistic constraints (`~> 5.40`) or tighter, so
        applies are repeatable.
    *   Reusable child modules use lower-bound ranges (`>= 5.0, < 6.0`) so they
        stay compatible with many callers; an exact pin (`= 5.40.0`) in a reusable
        module is a finding.
    *   Flag unbounded constraints (`>= 1.0` with no upper bound) in root modules
        and missing constraints anywhere.

4.  **Module Source Pinning** (HashiCorp):
    *   Pin modules to a major and minor version; looser constraints are
        acceptable only when the module is trusted not to break outside major
        versions.
    *   The `version` argument applies to registry modules; Terraform ignores it
        for local modules (do not flag local `./modules/...` calls).
    *   Somnio recommendation: Git module sources pin a tag or commit with
        `?ref=`; flag `?ref=main`, `?ref=master` and sources with no `ref`.

5.  **Lock File** (HashiCorp):
    *   `.terraform.lock.hcl` is committed for root modules and is not listed in
        `.gitignore`.
    *   Somnio recommendation: reusable modules (published to a registry) do not
        need a committed lock file; do not flag their absence.

OUTPUT FORMAT:
*   **Overview**: Configurations, providers and module calls analyzed, quality
    score (0-100).
*   **Violations**: List specific file paths and lines violating the above rules.
    *   Format: `[File](path) : [Line] - [Issue Description]`
    *   Mark each violation as `style guide` or `Somnio recommendation`.
*   **Compliance**: Highlight good examples found in the codebase.
*   **Recommendations**: Specific refactoring suggestions for violations.
