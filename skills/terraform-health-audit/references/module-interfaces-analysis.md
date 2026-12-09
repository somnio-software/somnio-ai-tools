# Terraform Module Interfaces Analysis

> Analyze the quality of variables and outputs across roots and reusable modules for the Terraform/OpenTofu Project Health Audit.

---

Goal: Judge how clearly each module and root declares its inputs and
outputs, against the HashiCorp style guide
(https://developer.hashicorp.com/terraform/language/style): every variable
and output has a `type` and a `description`; optional variables carry a
sensible `default`.

EFFICIENCY REQUIREMENTS:
- Target: 6 or fewer total tool calls for this entire analysis
- Use batch `grep -c` and `awk` over `variables.tf` and `outputs.tf`; read
  only the files with findings
- Never call terraform, tofu or tflint directly; this step needs no tool

CHECKS:

| # | Check | Tool-free | How to verify |
|---|-------|-----------|---------------|
| 1 | Every variable has a `type` | yes | count `variable` blocks versus `type =` lines; untyped variables are findings |
| 2 | Every variable has a `description` | yes | count `description =` per variable |
| 3 | No bare `any` type | yes | `type = any` (and `list(any)`, `map(any)`) is a finding unless the module is a deliberate pass-through; prefer `object({...})` with `optional()` attributes where the pinned `required_version` supports it |
| 4 | Validation on constrained inputs | yes | enums, CIDRs, names and sizes have `validation` blocks; the style guide asks for them only for uniquely strict requirements, so absence is a finding only for inputs that are clearly constrained (environment names, CIDRs, ARNs) |
| 5 | `nullable` is deliberate | yes | `nullable = false` on variables whose `null` would break the module; variables with `default = null` and no handling downstream are findings |
| 6 | Every output has a `description` | yes | count `output` blocks versus `description =` lines |
| 7 | Outputs expose useful, minimal values | yes | outputs that dump a whole resource object, or modules with no outputs at all, are findings; do not judge `sensitive` flags (security is not scored here) |
| 8 | No unused variables | yes | for each declared variable `<name>`, count matches in the current module directory's own configuration files only, never recursing into child module directories and never printing matched lines: `find <dir> -maxdepth 1 -type f \( -name '*.tf' -o -name '*.tf.json' -o -name '*.tofu' -o -name '*.tofu.json' \) -exec cat {} + | grep -cE "var\.<name>([^A-Za-z0-9_-]|$)"` (a count only; a variable whose own `variable` block is the only place it appears has no `var.` match). Zero is an unused variable; report the count and the names. Never use `grep -r`, `-n` or any output of matched lines, because value and state files must not be echoed |
| 9 | Style-guide ordering and placement | yes | variables in `variables.tf`, outputs in `outputs.tf`; alphabetical order is a nicety, not a finding |

NOTES:
- Interface checks apply to child modules and to roots alike, but weigh
  reusable modules higher: a root's variables are read by one team, a
  module's by every caller.
- `tflint` rules about variable quality (`terraform_documented_variables`,
  `terraform_typed_variables`, `terraform_unused_declarations`) are reported
  in `code-quality.md`; do not recount them here.

OUTPUT FORMAT:
- Variables total and per module/root: with type, description, validation,
  `nullable` set
- `any` usages with `file:line`
- Outputs total: with description
- Unused variables (names, files)
- Check table with pass / fail per check
- Risks and recommendations (version-aware: `optional()` object attributes
  and cross-variable validation need a new enough `required_version`; check
  the pin before recommending)

SCORING GUIDANCE (Module Interfaces):

Strong (85-100): all variables typed and described, no `any`, constrained
inputs validated, all outputs described, no unused variables.

Fair (70-84): small gaps (a few undescribed outputs, one or two `any`, a
handful of unused variables).

Weak (0-69): many untyped or undescribed variables, widespread `any`,
undescribed outputs, many unused variables.

This section has no tool-backed check, so no cap applies.
