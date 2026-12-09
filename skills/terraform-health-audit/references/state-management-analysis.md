# Terraform State Management Analysis

> Analyze backends, remote state, locking, state isolation and state hygiene for the Terraform/OpenTofu Project Health Audit.

---

Goal: Judge how state is stored, isolated and protected, from configuration
alone. Never read, list or pull state: no `state`, `output`, `workspace`,
`force-unlock`, `refresh` or `init` against a backend. Everything here is
static.

EFFICIENCY REQUIREMENTS:
- Target: 6 or fewer total tool calls for this entire analysis
- Get the root list from the runner so counts agree: extract the runner freshly as in `static-runner.md` § Extraction (same directory as this file), immediately before this call and never reusing an earlier file (if extraction fails, stop this step and report its tool checks as not run), then run `/bin/sh reports/.artifacts/terraform-health-audit/tf-static.sh roots`
- If the runner's note lines show `unreadable_skipped` above 0 or a `REFUSED` line, report reduced coverage (some files or directories were not read), never a clean pass
- Batch `grep` over `backend` and `cloud` blocks

WHAT TO READ:
- `backend "<type>"` blocks and `cloud {}` blocks in `terraform {}`
- `-backend-config` files (`*.tfbackend`): file names and how CI passes them only. Never read the contents of `*.tfvars`, `*.tfvars.json`, `.env*` or `*.tfbackend` files in the original checkout (they may hold credentials); use file names and `git ls-files`. From backend configuration extract only the storage-address fields needed for identity (backend type, bucket/container/organization/workspace name, key/prefix/path, `workspace_key_prefix`, region, hostname), never other values. Address fields come only from `backend` and `cloud` blocks in `*.tf`, `*.tf.json`, `*.tofu` and `*.tofu.json` files; a value present only in a `*.tfbackend` file or a `-backend-config` flag counts as unresolved (those files are never read)
- `data "terraform_remote_state"` blocks
- `.gitignore`, and `git ls-files` for state files

CHECKS:

| # | Check | Tool-free | How to verify |
|---|-------|-----------|---------------|
| 1 | Every root declares a backend or `cloud` block | yes | a root with neither is a finding only when the checkout shows local state is actually used (a committed or tracked `*.tfstate`, or CI that runs apply with no backend injected); when the checkout cannot establish how the root runs (HCP Terraform or Terraform Enterprise remote runs configure workspace state, or CI injects a backend), report the storage mode as unresolved and name the missing evidence, never as critical |
| 2 | Backend is remote and supports locking | yes | `s3` (with `use_lockfile` or `dynamodb_table`; `use_lockfile` is experimental in Terraform 1.10 and GA in 1.11, recommend it only when the pinned `required_version` allows it), `gcs`, `azurerm`, `consul`, `pg`, `cloud`/HCP are remote with locking; `local` and `s3` without locking are findings; do not recommend a locking option you cannot tie to the declared backend type |
| 3 | Distinct state storage address per root and workspace | yes | a collision is two roots resolving to the same effective storage address for the same workspace (they overwrite each other's state), CRITICAL. S3: bucket + key for the default workspace (`workspace_key_prefix` does not apply to it); bucket + `workspace_key_prefix` + workspace + key for named workspaces. gcs: bucket + prefix. azurerm: storage account + container + key. remote/cloud: effective hostname (`app.terraform.io` when unset) + organization + workspace name, prefix or tags. The same key in a different bucket, container or workspace is not a collision. A remote/cloud workspace selected by `tags` or `prefix` is unresolved (the workspace is chosen at run time) unless the concrete name is known; a `cloud` block missing hostname or organization may get them from `TF_CLOUD_HOSTNAME` / `TF_CLOUD_ORGANIZATION` (and `TF_WORKSPACE`), so treat unset fields as unresolved when CI may set them, never as a collision or a pass. When the address cannot be resolved statically (variables, partial configuration), report it as unresolved, never as a collision or a pass |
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

Weak (0-69): local state in a shared environment, two roots resolving to the same
effective storage address, or tracked state files.

This section has no tool-backed check, so no cap applies.
