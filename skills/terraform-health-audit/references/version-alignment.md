# Terraform Version Alignment

> Reports whether the engine version matches the project's `required_version` and version pin files. It only reports a mismatch; it never switches versions.

---

Goal: Compare the engine version the runner reported with every constraint
and pin the repository declares, and report each mismatch. Never run
`tfenv use`, `tofuenv use`, `asdf install`, `mise use` or any command that
changes the active version, and never install a version.

STEPS:

1. Take the engine and version from the `tools` output of
   `tool-installer.md` (do not call `terraform version` yourself; if you need
   a fresh read, run the runner's `tools` subcommand again after freshly extracting it
   as in `static-runner.md` § Extraction (same directory as this file); if
   extraction fails, report the tool checks as not run).

2. List the roots: first extract the runner freshly with the standard command
   in `static-runner.md` § Extraction, immediately before this call, then run
   `/bin/sh reports/.artifacts/terraform-health-audit/tf-static.sh roots`. Never reuse
   a script extracted earlier or already present in the checkout. If extraction
   fails, stop this step and report its tool checks as not run. Every count in
   this step comes from that list.
   If the runner's note lines show `unreadable_skipped` above 0 or a `REFUSED`
   line, report reduced coverage (some files or directories were not read),
   never a clean pass.

3. Collect the declared constraints:
   - `required_version` in each root's `terraform {}` block (`*.tf`, `*.tf.json`,
     `*.tofu` and `*.tofu.json`; a `.tofu` file overrides a same-named `.tf`
     file in OpenTofu)
   - `.terraform-version`, `.opentofu-version` and `.tool-versions`
     (`terraform` / `opentofu` lines) at the repository root and in each root
   - the `terraform_version` input of any setup action in CI (read only)

4. Compare, per root:

   | Situation | Report |
   |-----------|--------|
   | Engine version satisfies `required_version` | aligned |
   | Engine version violates `required_version` | MISMATCH: the root's `validate` result may be unreliable |
   | Pin file version differs from the engine version | MISMATCH between the pin and the installed engine |
   | `required_version` and the pin file disagree with each other | MISMATCH between declarations |
   | No `required_version` and no pin file | NOT PINNED (a Tech Stack finding) |
   | Engine is `tofu` but the pin file is a `.terraform-version` | note the cross-engine pin |

5. Never "fix" a mismatch. State which version the user would need and stop.

Output format:
- Engine and version used
- Per root: constraint, pin files, aligned / MISMATCH / NOT PINNED
- Cross-declaration disagreements
- The list of roots whose `validate` result is at risk because of a mismatch
