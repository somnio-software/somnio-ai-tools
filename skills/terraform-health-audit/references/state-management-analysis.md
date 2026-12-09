# Terraform State Management Analysis

> Analyze backends, remote state, locking, state isolation and state hygiene for the Terraform/OpenTofu Project Health Audit.

---

Goal: Judge how state is stored, isolated and protected, from configuration
alone. Never read, list or pull state: no `state`, `output`, `workspace`,
`force-unlock`, `refresh` or `init` against a backend. Everything here is
static.

EFFICIENCY REQUIREMENTS:
- Target: 6 or fewer total tool calls for this entire analysis
- Get the root list from the runner so counts agree: extract the runner as in `static-runner.md` § Extraction (same directory as this file), then run `sh reports/.artifacts/terraform-health-audit/tf-static.sh roots`
- Batch `grep` over `backend` and `cloud` blocks

WHAT TO READ:
- `backend "<type>"` blocks and `cloud {}` blocks in `terraform {}`
- `-backend-config` files (`*.tfbackend`) and how CI passes them
- `data "terraform_remote_state"` blocks
- `.gitignore`, and `git ls-files` for state files

CHECKS:

| # | Check | Tool-free | How to verify |
|---|-------|-----------|---------------|
| 1 | Every root declares a backend or `cloud` block | yes | a root with neither uses local state: critical for any shared environment |
| 2 | Backend is remote and supports locking | yes | `s3` (with `use_lockfile` or `dynamodb_table`; `use_lockfile` is available from Terraform 1.10, recommend it only when the pinned `required_version` allows it), `gcs`, `azurerm`, `consul`, `pg`, `cloud`/HCP are remote with locking; `local` and `s3` without locking are findings; do not recommend a locking option you cannot tie to the declared backend type |
| 3 | Distinct state key or prefix per root and environment | yes | collect the full backend identity per root: backend type, bucket/container/organization, `key`/`prefix`/`path`, and workspace or `workspace_key_prefix`; two roots (or two environments) are a collision, CRITICAL, only when the whole identity matches (they overwrite each other's state); the same key in a different bucket, container or workspace is not a collision |
| 4 | Backend values not hardcoded per environment copy | yes | partial configuration with `-backend-config` or `*.tfbackend` files per environment is preferred over copy-pasted blocks; variables are not allowed in `backend` blocks |
| 5 | `terraform_remote_state` coupling | yes | count the data sources; a chain of roots reading each other's state couples apply order and exposes all outputs; report each edge as `root -> root`; prefer data sources or published outputs |
| 6 | `.gitignore` covers state and cache | yes | patterns for `*.tfstate`, `*.tfstate.*` and `.terraform/` must exist; crash logs (`crash.log`) and local override files are a plus |
| 7 | No state file tracked | yes | `git ls-files | grep -E '\.tfstate(\.|$)'`; any tracked state is a state hygiene finding (secrets inside state are a security topic for `security-audit`, not scored here) |
| 8 | State versioning/locking declared where the backend allows | yes | bucket versioning evidence in the same repo (an `aws_s3_bucket_versioning` resource), a locking setting declared on the backend, or an equivalent declared in repo; absence in repo is "not declared", never "disabled" |

RULES:
- Report "Not declared in repository" for settings that live outside the
  repo (a bucket created by hand); never claim the setting is off.
- Workspaces as the only environment separation are acceptable for small
  repos; note that every workspace shares the backend credentials.
- Security of the state store (encryption, access policies, KMS keys) is not scored: encryption, secrets and credential handling belong to `security-audit`.

OUTPUT FORMAT:
- Per root: backend type, locking yes/no, key/prefix, workspaces
- Shared key table (empty is the good result)
- `terraform_remote_state` edges
- `.gitignore` coverage and tracked state files
- Check table with pass / fail / not run per check
- Risks and recommendations

SCORING GUIDANCE (State Management):

Strong (85-100): every root has a remote locking backend with a distinct key,
state is ignored and untracked, remote-state coupling is minimal.

Fair (70-84): remote backends everywhere but a missing lock setting on one,
heavy `terraform_remote_state` use, `.gitignore` gaps.

Weak (0-69): local state in a shared environment, a shared key between roots
or environments, or tracked state files.

This section has no tool-backed check, so no cap applies.
