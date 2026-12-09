# Terraform Naming & Code Style Analysis

> Analyze naming conventions, argument ordering and formatting against the HashiCorp style guide.

---

Goal: Evaluate whether identifiers, block layout and comments follow the
HashiCorp Terraform style guide.

STANDARDS SOURCE (embedded, do not fetch the web):
- HashiCorp style guide (Code Style, Code Formatting, Resource Naming, Resource
  Order, Comments, Local Values, Dynamic Resource Count):
  https://developer.hashicorp.com/terraform/language/style
- Rules not stated in that page are marked "Somnio recommendation".

STATIC ONLY: read `*.tf`, `*.tf.json`, `*.tofu` and `*.tofu.json` files (a `.tofu` file overrides a same-named `.tf` file in OpenTofu; skip `.terraform/` and `.terragrunt-cache/`). Do not run `terraform fmt` or any other command;
judge formatting by reading. OpenTofu code is judged by the same rules.

ANALYSIS TARGETS:
1.  **Naming** (HashiCorp):
    *   Resource, variable, output and local names are descriptive nouns
        separated by underscores (snake_case); the resource type and name are
        wrapped in double quotes.
    *   The resource type is not repeated in the name (flag
        `resource "aws_s3_bucket" "s3_bucket"` and the like).
    *   Each resource has a unique, descriptive name.
    *   Somnio recommendation: a module's single resource of a kind is named
        `this` (or `main`) rather than an invented name.

2.  **Argument Ordering** (HashiCorp). Within a resource, in this order:
    1. `count` or `for_each`
    2. Non-block arguments
    3. Block arguments
    4. `lifecycle` block, if needed
    5. `depends_on`, if needed
    *   Meta-arguments come first, separated by a blank line; meta-argument
        blocks (such as `lifecycle`) come last, separated by a blank line.
    *   Arguments come before nested blocks, separated by one blank line.

3.  **Indentation and Alignment** (HashiCorp):
    *   Two spaces per nesting level (no tabs, no four-space indents).
    *   Equals signs aligned for consecutive single-line arguments at the same
        nesting level.
    *   One blank line between top-level blocks; blank lines separate nested
        blocks except when grouping blocks of the same type.
    *   Blocks of different types are not mixed unless they form a semantic
        family.

4.  **Comments** (HashiCorp):
    *   Use `#` for single- and multi-line comments; avoid `//` and `/* */`.
    *   Comment only where complexity needs clarification; flag comments that
        restate the code, and commented-out resource blocks.

5.  **Meta-Argument Use** (HashiCorp):
    *   `count` and `for_each` are used sparingly: `count` for nearly identical
        resources or conditional creation, `for_each` when arguments need
        distinct values; instances keyed with `each.key`.
    *   Unobvious meta-argument effects are commented.
    *   Locals are used sparingly, to reuse an expression; locals used across
        files live in `locals.tf`, file-specific locals at the top of that file.

6.  **Ordering of Definitions** (HashiCorp): data sources are defined before the
    resources that reference them; dependent resources come after what they
    reference.

7.  **Formatting Tooling Evidence** (Somnio recommendation): record whether the
    repository enforces formatting (a pre-commit hook, CI step or Makefile
    target running `terraform fmt`/`tofu fmt`, or a linter such as TFLint). This
    is evidence only; do not run the tools.

OUTPUT FORMAT:
*   **Overview**: Files analyzed, identifiers checked, quality score (0-100).
*   **Violations**: List specific file paths and lines violating the above rules.
    *   Format: `[File](path) : [Line] - [Issue Description]`
    *   Mark each violation as `style guide` or `Somnio recommendation`.
*   **Compliance**: Highlight good examples found in the codebase.
*   **Recommendations**: Specific refactoring suggestions for violations.
