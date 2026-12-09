# Terraform Configuration Analysis

> Read engine, provider and module version declarations, lock files and pin files for the Terraform/OpenTofu Project Health Audit.

---

Goal: Establish what the repository pins and how well, feeding the Tech Stack
section. Read files only; the engine version itself comes from the runner's
`tools` output (see `tool-installer.md`), never from a direct call.

EFFICIENCY REQUIREMENTS:
- Target: 8 or fewer total tool calls for this entire analysis
- Use batch `grep` across all `*.tf`, `*.tf.json`, `*.tofu` and `*.tofu.json` files (skip `.terraform/` and `.terragrunt-cache/`), not file-by-file reads
- Reference the repository inventory artifact (roots list) when available

FILES TO READ:
- `terraform {}` blocks: `required_version`, `required_providers`, `backend`,
  `cloud`
- `.terraform.lock.hcl` per root
- `module` blocks: `source` and `version`
- `.terraform-version`, `.opentofu-version`, `.tool-versions`
- `*.tf`, `*.tf.json`, `*.tofu` and `*.tofu.json` files (treat the `.tofu`
  forms like the `.tf` forms; in OpenTofu a `.tofu` file overrides a
  same-named `.tf` file)

CHECKS:

| # | Check | Tool-free | How to verify |
|---|-------|-----------|---------------|
| 1 | Engine and version identified | no | runner `tools` output: `engine`, `*_version`; `NOT_INSTALLED` means not run |
| 2 | `required_version` set per root and module | yes | `find <dir> -type f \( -name '*.tf' -o -name '*.tf.json' -o -name '*.tofu' -o -name '*.tofu.json' \) -not -path '*/.terraform/*' -not -path '*/.terragrunt-cache/*' -exec grep -l required_version {} +\` (file names only), then read the `terraform` block of those files; roots without it are findings; a bare `>= 1.0` with no upper bound is acceptable for modules, roots should pin a range |
| 3 | `required_providers` with `source` and `version` | yes | every provider used has an entry with `source` and a version constraint; providers used implicitly (resource prefixes with no entry) are findings |
| 4 | `.terraform.lock.hcl` committed for every root | yes | `git ls-files` for the lock file per root; report `N/M roots` (child modules do not need one) |
| 5 | Module sources pinned | yes | registry sources have `version`; git sources have `?ref=<tag or sha>`; local paths are fine; an unpinned git source or a registry module with no `version` is a finding; `?ref=main` and branch names are floating |
| 6 | Version pin files present and consistent | yes | `.terraform-version`, `.opentofu-version` or `.tool-versions` agree with `required_version` (mismatches are reported by `version-alignment.md`; do not repeat them) |
| 7 | Provider constraint style | yes | pessimistic `~>` ranges or bounded ranges are preferred; unbounded `>=` for providers in roots is a finding |

COUNTS TO RECORD:
- Roots and child modules (from `roots`)
- Providers (names, sources, constraints)
- `required_version` constraint per root
- Lock files committed `N/M`
- Modules by source type: registry, git, local; how many pinned

NOTES:
- A tracked `*.tfstate` is not a version finding here; it is a state hygiene
  finding in `state-management-analysis.md`.
- Dependency advisories and secrets are security topics and belong to
  `security-audit`; never score them here.

OUTPUT FORMAT:
- Engine and version (or "not detected")
- `required_version` per root and per module
- `required_providers` table: provider, source, constraint, pinned yes/no
- Lock files committed `N/M`
- Module sources table: source, type, pinned yes/no
- Version pin files and what they say
- Check table with pass / fail / not run per check
- Missing configurations, risks and recommendations (version-aware)

SCORING GUIDANCE (Tech Stack):

Strong (85-100): engine pinned with `required_version` everywhere, every
provider declared with source and bounded version, lock files committed for
all roots, every module source pinned, a version pin file present.

Fair (70-84): constraints present but loose or missing in some modules, one
or two unpinned module sources, lock files missing for one root.

Weak (0-69): no `required_version`, implicit providers, no lock files,
module sources on floating branches, no pinning of any kind.

If check 1 was dropped entirely (ran for no root), re-weight the others and cap the section
at 84; if it ran for some roots only, score those and list the rest in Key Findings (see `report-generator.md`).
