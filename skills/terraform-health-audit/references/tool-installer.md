# Terraform Tool Detector

> Detects which Terraform/OpenTofu tools are available for the Terraform/OpenTofu Project Health Audit. This step detects tools and never installs anything.

---

Goal: Report which of `terraform`, `tofu`, `tflint` and `terraform-docs` are
present, with their versions, and which one is the audit's engine. A missing
tool is reported, never installed: the checks that depend on it are marked
"not run" and dropped from scoring (see `report-generator.md`).

DETECTION PHILOSOPHY:
- DETECT ONLY: never run `brew install`, `apt`, `curl | sh`, `tfenv install`,
  `tofuenv install` or any other installer
- ONE ENTRY POINT: every `terraform`, `tofu` and `tflint` call, `version`
  included, goes through the runner; never call those binaries directly
- NEVER execute `terraform-docs`: it is only detected, never run
- IDEMPOTENT: running this step twice gives the same result and changes nothing

EXECUTION STEPS:

1. Extract the runner freshly as in `static-runner.md` § Extraction (same directory as this file), immediately before this call and never reusing an earlier file (if extraction fails, stop this step and report its tool checks as not run), then run `/bin/sh reports/.artifacts/terraform-health-audit/tf-static.sh tools`

2. Read the `key=value` lines it prints:
   - `terraform`, `tofu`, `tflint`, `terraform_docs`: a path, `NOT_INSTALLED`,
     or `NOT_RUN:<manager>` (a version-manager shim or managed install recognised by its default path layout; not executed by design. A manager with a relocated data directory, for example `ASDF_DATA_DIR`, may not be recognised and then runs as a plain binary)
   - `terraform_version`, `tofu_version`, `tflint_version`,
     `terraform_docs_version`: the reported versions (always `unknown` for terraform-docs, which is never executed)
   - `engine`: `terraform`, `tofu` or `none`

3. For each tool that is not available, record the consequence:

   | Tool state | Consequence |
   |------------|-------------|
   | `engine=none` | `fmt` and `validate` checks are not run for any root; Tech Stack and Code Quality cap at 84 |
   | `tflint` missing | tflint check not run for any root; Code Quality caps at 84 |
   | `terraform_docs` missing | none: docs checks are static and never need it |

4. Print installation hints for the report, as hints only (never run them):
   - macOS: `brew install hashicorp/tap/terraform` (Homebrew core's terraform is frozen at 1.5.7) or `brew install opentofu`;
     `brew install tflint`
   - Linux and others: see https://developer.hashicorp.com/terraform/install,
     https://opentofu.org/docs/intro/install/ and
     https://github.com/terraform-linters/tflint

Output format:
- Status of each tool (Available / NOT_INSTALLED / NOT_RUN:<manager>)
- Version of each available tool and the selected engine
- The list of checks that will not run and the sections they cap
- Installation hints for the report (never executed)
