# Terraform Documentation Analysis

> Analyze module documentation: READMEs, generated docs, examples and descriptions.

---

Goal: Evaluate whether every module explains itself and its interface.

STANDARDS SOURCE (embedded, do not fetch the web):
- HashiCorp standard module structure (README, LICENSE, descriptions, examples):
  https://developer.hashicorp.com/terraform/language/modules/develop/structure
- HashiCorp style guide (.gitignore section: always commit a `README.md`
  describing the code, inputs and outputs; Comments):
  https://developer.hashicorp.com/terraform/language/style
- Rules not stated in those pages are marked "Somnio recommendation".

STATIC ONLY: read Markdown, `*.tf`, `*.tf.json`, `*.tofu`, `*.tofu.json` and tooling configuration. Do not run
terraform-docs or any command.

ANALYSIS TARGETS:
1.  **README per Module** (HashiCorp):
    *   The root module and each nested module has a `README` or `README.md`
        describing the module and its purpose. A nested module without one is
        treated as internal-only; flag a README-less module that is called from
        outside its own repository or listed as reusable.
    *   A diagram of the resources and their relationships is suggested.
    *   Links to files or images in the repo use commit-specific absolute URLs.

2.  **Generated Interface Docs** (HashiCorp: README need not document inputs and
    outputs because tooling generates them; Somnio recommendation: terraform-docs):
    *   Look for a `.terraform-docs.yml`, `<!-- BEGIN_TF_DOCS -->` markers, or a
        pre-commit/CI step running terraform-docs.
    *   Inputs and outputs are documented either by tooling or in the README. Flag
        modules whose README is stale relative to `variables.tf` (variables
        present in code but missing from the README table).

3.  **Descriptions** (HashiCorp): every variable and output has a one- or
    two-sentence `description` (these feed the generated docs). Cross-reference
    step `variables-outputs` rather than recounting; report the coverage only.

4.  **Examples** (HashiCorp):
    *   Examples live under `examples/` at the repository root, each ideally with
        a README explaining its goal and usage.
    *   Example `module` blocks use the source address an external caller would
        use, not a relative path.

5.  **License and Repository Docs** (HashiCorp): a `LICENSE` file is recommended
    for reusable modules. Somnio recommendation: a CHANGELOG or release notes for
    published modules.

6.  **Comments** (HashiCorp): complexity that is not self-evident is explained
    with `#` comments; flag undocumented non-obvious `count`/`for_each`
    conditionals and `lifecycle` blocks (`ignore_changes`, `prevent_destroy`)
    with no explanation.

OUTPUT FORMAT:
*   **Overview**: Modules and documents analyzed, quality score (0-100).
*   **Violations**: List specific file paths and lines violating the above rules.
    *   Format: `[File](path) : [Line] - [Issue Description]`
    *   Mark each violation as `style guide` or `Somnio recommendation`.
*   **Compliance**: Highlight good examples found in the codebase.
*   **Recommendations**: Specific refactoring suggestions for violations.
