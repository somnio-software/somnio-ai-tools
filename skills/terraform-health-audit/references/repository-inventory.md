# Terraform Repository Inventory

> Detect roots versus reusable modules, environment layout, standard files, provider placement and hardcoded values for the Terraform/OpenTofu Project Health Audit.

---

Goal: Map the repository's structure and judge it against the HashiCorp
style guide (https://developer.hashicorp.com/terraform/language/style).
Terragrunt is out of scope: `terragrunt.hcl` files are noted, not audited.

EFFICIENCY REQUIREMENTS:
- Target: 6 or fewer total tool calls for this entire analysis
- Use batch `find`/`ls`/`grep -c` commands; do not read every file
- Get the root list from the runner, so the counts agree with the other steps:
  extract the runner freshly as in `static-runner.md` § Extraction (same directory as this file), immediately before this call and never reusing an earlier file (if extraction fails, stop this step and report its tool checks as not run), then run `/bin/sh reports/.artifacts/terraform-health-audit/tf-static.sh roots`
- If the runner's note lines show `unreadable_skipped` above 0 or a `REFUSED` line, report reduced coverage (some files or directories were not read), never a clean pass
- Never call terraform, tofu or tflint directly

IMPORTANT: Apply REASONABLE production standards. A small single-root repo
does not need a `modules/` tree.

DEFINITIONS:
- Root module: a directory the runner's `roots` lists: a directory not called
  as a local module, or one with a backend or `cloud` block.
- Child (reusable) module: a directory under `modules/` or referenced by a
  local `module` block `source`; declaring a `provider` block does not make it
  a root (it is a provider-placement finding).
- Root discovery reads the `source` (`./` or `../`) of `module` blocks only,
  every block on a line, so one-line `module` blocks and compact `.tf.json`
  documents are covered; a `source` in `locals` or any other block is ignored,
  and a module `source` must be a literal. Its HCL reader can still lose a
  later module call after a comment or a heredoc inside a multi-line `${...}`
  interpolation: check the root list against the module calls you read, correct
  the inventory by hand, and disclose in the report any called module that took
  one of the 10 validate/tflint root slots.
- Environment layout: directory per environment (`envs/dev`, `envs/prod`),
  Terraform workspaces, or `*.tfvars` per environment.

CHECKS (each is a row in the check table of the artifact):

| # | Check | Tool-free | How to verify |
|---|-------|-----------|---------------|
| 1 | Roots and child modules identified | yes | `roots` output, `find . -type d -name modules`, `module` block `source` values |
| 2 | Environment separation is explicit | yes | directory per env, workspaces (`terraform.workspace`), or tfvars per env; flag env differences hidden in copy-pasted code |
| 3 | Standard files per root and module | yes | `main.tf`, `variables.tf`, `outputs.tf`, and a `terraform.tf` or `versions.tf` holding `required_providers`/`required_version`; `backend.tf` and `providers.tf` in roots |
| 4 | `provider` blocks only in roots | yes | a root is a directory not called as a local module by another directory; `grep -rl '^provider "' ` in a directory that another directory calls through a local `module` `source` is the finding (it blocks `count`/`for_each` on the module); a provider block alone never makes a directory a root |
| 5 | Module nesting depth | yes | `module` blocks calling modules that call modules; more than 2 levels deep is a finding |
| 6 | Root size | yes | resources per root (`grep -c '^resource "'`); a root with more than about 100 resources is a finding (state blast radius) |
| 7 | Hardcoded environment values | yes | account or project IDs, regions, CIDRs, AMI IDs written as literals in `.tf` instead of variables or data sources (`grep -nE '"[0-9]{12}"|"[a-z]{2}-[a-z]+-[0-9]"|"[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+/[0-9]+"'`); report counts and the top files |
| 8 | `for_each` versus `count` | yes | `count` used with a list of distinct items (index-based addresses) is a finding; `count` for a plain on/off toggle or identical copies is fine |
| 9 | Refactoring declarations | yes | `moved`, `removed` and `import` blocks present, kept or left behind after use |

MODULE AND ROOT CONVENTIONS:
- Style guide file layout: `backend.tf`, `providers.tf`, `terraform.tf`,
  `main.tf`, `variables.tf`, `outputs.tf`; larger configs split by logical
  group (`network.tf`, `storage.tf`). A `versions.tf` that holds the
  `terraform` block is an accepted equivalent of `terraform.tf`.
- Variables and outputs in alphabetical order is a style-guide nicety, not a
  finding on its own.
- Terragrunt (`terragrunt.hcl`, `terragrunt.hcl` includes): note the presence
  and say it is out of scope. Never score it.

OUTPUT FORMAT:
- Repository type: single root / multi-root (list from `roots`) / modules only
- Roots count and child modules count
- Environment separation pattern
- Standard files present or missing per root
- Provider placement violations (file paths)
- Nesting depth (deepest chain)
- Root size (resources per root, largest roots) and data sources per root
- Configuration file counts by extension (`.tf`, `.tf.json`, `.tofu`, `.tofu.json`) and test file count
- Hardcoded value counts (IDs, regions, CIDRs) with top files
- `count` versus `for_each` findings
- `moved`/`removed`/`import` block inventory
- Check table with pass / fail / not run per check
- Risks identified and recommendations (respecting the version-aware rule in
  `SKILL.md`)

SCORING GUIDANCE (Architecture):

Strong (85-100): clear root versus module split, explicit environment
separation, standard files everywhere, providers only in roots, shallow
nesting, modest root size, no hardcoded environment values.

Fair (70-84): structure exists but environments share copied code, a few
missing standard files, a provider block in a child module, moderate root
size, scattered hardcoded values.

Weak (0-69): one giant root for every environment, no module reuse or
modules with embedded providers, deep nesting, widespread hardcoded IDs and
regions, `count` over distinct items throughout.

Never score a check that could not run. This step needs no tool, so every
check here is tool-free.
