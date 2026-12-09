# Terraform Module Design & Composition Analysis

> Analyze module boundaries, composition and file layout against the HashiCorp standard module structure.

---

Goal: Evaluate whether the Terraform/OpenTofu code is organized into small,
focused, composable modules with a standard layout.

STANDARDS SOURCE (embedded, do not fetch the web):
- HashiCorp standard module structure:
  https://developer.hashicorp.com/terraform/language/modules/develop/structure
- HashiCorp style guide (module structure, file names):
  https://developer.hashicorp.com/terraform/language/style
- Rules not stated in those pages are marked "Somnio recommendation".

STATIC ONLY: read `*.tf`, `*.tf.json`, `*.tofu` and `*.tofu.json` files (a `.tofu` file overrides a same-named `.tf` file in OpenTofu) and directory layout. Never run `terraform init`,
`plan`, `apply` or `test`. OpenTofu code is judged by the same rules. Terragrunt
files are out of scope.

DISCOVERY:
1. Find every directory containing `*.tf`, `*.tf.json`, `*.tofu` or `*.tofu.json` files (`Glob **/*.tf`, `**/*.tf.json`, `**/*.tofu`, `**/*.tofu.json`; skip `.terraform/` and `.terragrunt-cache/`).
2. Classify each: root module (has a backend, provider configuration or is
   applied directly), child module (called by `module "..." { source = ... }`),
   or example (under `examples/`).

ANALYSIS TARGETS:
1.  **Root vs Child Roles** (HashiCorp):
    *   The root module is the primary entrypoint; the Terraform files of a
        reusable module sit in the repository root.
    *   Nested modules live under `modules/<name>` (style guide: local modules in
        `./modules/<module_name>`).
    *   Infrastructure configuration is kept separate from module code
        (style guide, Repository Structure).

2.  **Small, Focused Modules** (HashiCorp):
    *   A module groups logically related resources provisioned together.
    *   Nested modules split complex behavior into small, focused modules a
        caller can select and combine.
    *   Flag a module that mixes unrelated concerns (for example networking,
        databases and compute in one module) or a `main.tf` that is hard to
        navigate. Somnio recommendation: flag a single module declaring more
        than about 30 resources as a candidate for splitting; report the count
        as evidence, not as a style-guide violation.

3.  **Composition over Nesting** (HashiCorp):
    *   Nested modules should be composable by the caller and must not call each
        other, avoiding deeply nested module trees.
    *   Calls from the root to nested modules use relative paths such as
        `./modules/name`.
    *   Record the maximum module call depth (root -> child -> grandchild).

4.  **No Provider Blocks in Child Modules** (Somnio recommendation, aligned with
    HashiCorp guidance on provider configuration in modules):
    *   Grep child modules for `provider "` blocks. Child modules should declare
        requirements via `required_providers` and receive configuration from the
        caller (the `providers` meta-argument for aliases).
    *   The style guide separately requires a default (non-aliased) provider
        configuration in the root and defining all providers in the same file
        (`providers.tf`).

5.  **Standard File Layout** (HashiCorp):
    *   Recommended minimum per module: `README.md`, `main.tf`, `variables.tf`,
        `outputs.tf`, even if some are empty.
    *   Style guide file names: `backend.tf`, `main.tf`, `outputs.tf`,
        `providers.tf`, `terraform.tf` (single `terraform` block),
        `variables.tf`, `locals.tf`, `override.tf`/`*_override.tf` (sparingly,
        documented).
    *   As code grows, resources are split into logical files such as
        `network.tf`, `storage.tf`, `compute.tf`; any resource must be easy to
        find. Nested module calls stay in `main.tf`.
    *   A `LICENSE` file is recommended for reusable modules.
    *   Variables and outputs are declared in `variables.tf` / `outputs.tf`, not
        scattered in other files.

6.  **Examples Placement** (HashiCorp): examples live under `examples/` at the
    repository root, not inside a nested module.

OUTPUT FORMAT:
*   **Overview**: Root modules, child modules, files analyzed, quality score (0-100).
*   **Violations**: List specific file paths and lines violating the above rules.
    *   Format: `[File](path) : [Line] - [Issue Description]`
    *   Mark each violation as `style guide` or `Somnio recommendation`.
*   **Compliance**: Highlight good examples found in the codebase.
*   **Recommendations**: Specific refactoring suggestions for violations.
