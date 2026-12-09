# Terraform Documentation Analysis

> Review READMEs, terraform-docs setup, examples and changelogs for the Terraform/OpenTofu Project Health Audit.

---

Goal: Judge how well roots and modules explain themselves. Read files only.
Never run `terraform-docs`: the checks are static (a config file and
`<!-- BEGIN_TF_DOCS -->` markers).

EFFICIENCY REQUIREMENTS:
- Target: 6 or fewer total tool calls for this entire analysis
- Batch `find` and `grep -L`; reference the roots list from the repository
  inventory artifact

CHECKS:

| # | Check | Tool-free | How to verify |
|---|-------|-----------|---------------|
| 1 | Root `README.md` exists and explains the repo | yes | purpose, layout, how roots map to environments, how to run the pipeline or `init`/`plan` locally |
| 2 | README per root and per reusable module | yes | `N/M` directories with a README; report the ones without |
| 3 | terraform-docs configured | yes | `.terraform-docs.yml` or `.terraform-docs.yaml`, or a pre-commit/CI hook named `terraform_docs` |
| 4 | Generated docs markers present and up to date in shape | yes | `<!-- BEGIN_TF_DOCS -->` and `<!-- END_TF_DOCS -->` in the READMEs; a README with markers but no inputs table is stale-looking; never regenerate to compare |
| 5 | Usage example in module READMEs | yes | a fenced `module "..." { source = ... }` snippet |
| 6 | `examples/` for reusable modules | yes | an `examples/` directory per module or at the root |
| 7 | CHANGELOG for versioned modules | yes | modules published or tagged (module `version`/tags, release workflow) have a `CHANGELOG.md` or release notes |
| 8 | Contribution and local-dev notes | yes | CONTRIBUTING or a README section on tooling versions and pre-commit setup |

RULES:
- Never recommend CODEOWNERS or SECURITY.md files, and never recommend
  operational documentation such as runbooks.
- A repo of roots only (no reusable modules) is not penalized for missing
  module changelogs or examples.

OUTPUT FORMAT:
- README coverage `N/M` and the directories missing one
- terraform-docs config and markers found
- Examples and changelog findings
- Check table with pass / fail per check
- Risks and recommendations

SCORING GUIDANCE (Documentation & Operations):

Strong (85-100): README everywhere, generated docs wired to a hook, usage
examples, changelog for versioned modules.

Fair (70-84): a root README and some module READMEs, docs not generated.

Weak (0-69): no README or a template stub, no docs for modules.

This section has no tool-backed check, so no cap applies.
