# Terraform Variables & Outputs Analysis

> Analyze the declared interface of every module: variable and output blocks.

---

Goal: Evaluate whether variables and outputs are typed, described, validated
where needed and consistently declared.

STANDARDS SOURCE (embedded, do not fetch the web):
- HashiCorp style guide (Variables, Outputs):
  https://developer.hashicorp.com/terraform/language/style
- HashiCorp standard module structure (descriptions feed generated docs):
  https://developer.hashicorp.com/terraform/language/modules/develop/structure
- Rules not stated in those pages are marked "Somnio recommendation".

STATIC ONLY: read `*.tf`, `*.tf.json`, `*.tofu` and `*.tofu.json` files (a `.tofu` file overrides a same-named `.tf` file in OpenTofu; skip `.terraform/` and `.terragrunt-cache/`). Never run Terraform commands. Security review is
out of scope (use `security-audit`); the `sensitive` flag is noted here only as a
declared-interface attribute.

DISCOVERY: Grep `variable "` and `output "` blocks across all `*.tf`, `*.tf.json`, `*.tofu` and `*.tofu.json` files and
read each block.

ANALYSIS TARGETS:
1.  **Type and Description** (HashiCorp):
    *   Every variable defines a `type` and a `description`.
    *   Every output defines a `description` (the style guide also lists a
        `type` for outputs; Terraform infers output types, so treat a missing
        explicit output type as informational only).
    *   Descriptions are one or two sentences (standard module structure).

2.  **No Untyped `any`** (Somnio recommendation):
    *   Flag `type = any` and untyped collections (`list`, `map` without element
        types). Prefer explicit `object({...})`, `list(string)` or `map(string)`.

3.  **Defaults** (HashiCorp):
    *   Optional variables provide a sensible `default`.
    *   Required variables have no default.
    *   Expose a variable only if its value will change between deployments;
        overuse of variables harms readability. Apply the "never overridden"
        check to child modules only: flag a variable that no caller (`module`
        block) ever overrides and that merely mirrors a literal. Never flag a
        root module variable: it has no module caller, and CI can set it with
        `-var` or a `TF_VAR_` variable even when no tfvars file exists, so the
        code alone cannot show it is never overridden. Mark it Unknown. Never
        read `*.tfvars`, `*.tfvars.json` or `.env*` contents (they may hold
        secrets).

4.  **Validation** (HashiCorp):
    *   `validation` blocks are used only for uniquely restrictive requirements,
        not as boilerplate on every variable. Check each has a clear
        `error_message`.

5.  **Nullable** (Somnio recommendation):
    *   Variables whose `null` value would break the module set `nullable = false`.
        Optional object attributes use `optional(...)` with defaults rather than
        sentinel values.

6.  **Sensitive Flag** (HashiCorp; note only):
    *   Secrets such as passwords and private keys should set `sensitive = true`
        (the guide notes Terraform still stores them in plaintext in state).
    *   Record the presence or absence of the flag on secret-looking names. Do
        not assess secrets handling; refer to `security-audit`.

7.  **Declaration Order and Layout** (HashiCorp):
    *   Variable parameter order: type, description, default (optional),
        sensitive (optional), validation blocks.
    *   Output parameter order: description, value, sensitive (optional) (the
        guide also lists type first).
    *   Variables live in `variables.tf` and outputs in `outputs.tf`,
        alphabetized.
    *   Names are descriptive nouns with underscores.

8.  **Output Quality** (Somnio recommendation): outputs expose only what callers
    need; avoid passing entire resource objects when specific attributes
    suffice; no outputs that merely echo inputs.

OUTPUT FORMAT:
*   **Overview**: Variables and outputs analyzed, quality score (0-100).
*   **Violations**: List specific file paths and lines violating the above rules.
    *   Format: `[File](path) : [Line] - [Issue Description]`
    *   Mark each violation as `style guide` or `Somnio recommendation`.
*   **Compliance**: Highlight good examples found in the codebase.
*   **Recommendations**: Specific refactoring suggestions for violations.
