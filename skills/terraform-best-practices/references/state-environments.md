# Terraform State & Environment Separation Analysis

> Analyze backend configuration and how environments are separated in code.

---

Goal: Evaluate whether each root module has a deliberate state backend and
whether environments are separated without duplicated or hardcoded values.

STANDARDS SOURCE (embedded, do not fetch the web):
- HashiCorp style guide (Multiple Environments, State Sharing, Secrets
  Management, .gitignore, Repository Structure):
  https://developer.hashicorp.com/terraform/language/style
- Rules not stated in that page are marked "Somnio recommendation".

STATIC ONLY: read `*.tf`, `*.tf.json`, `*.tofu`, `*.tofu.json`, `.gitignore` and CI configuration files.
Never read the contents of `*.tfvars`, `*.tfvars.json`, `.env*` or partial backend
configuration files (`*.tfbackend`) in the original checkout: they may hold secrets.
Hygiene checks use file names and whether git tracks them (`git ls-files`). From
backend configuration extract only the storage-address fields needed for identity
(backend type, bucket/container/organization/workspace name, key/prefix/path,
`workspace_key_prefix`, region), never other values.
Never run `terraform init`, `state` or `workspace` commands and never read state
files. Security review (secrets, access policies) is out of scope; refer to
`security-audit`. Terragrunt is out of scope.

DISCOVERY: Identify root modules (directories with a `backend` block, provider
configuration, or applied from CI). Locate `terraform { backend ... }`,
`*.tfvars`, `*.tfbackend`, workspace references and environment directories.

ANALYSIS TARGETS:
1.  **Backend per Root Module** (HashiCorp):
    *   Backend configuration lives in `backend.tf`.
    *   Each root module declares its own backend (or a documented partial
        configuration supplied at init time).
    *   Local state is flagged: without remote storage the CLI stores state in
        plaintext locally.

2.  **Remote State and Locking** (HashiCorp, Somnio recommendation for locking):
    *   State is stored remotely. Somnio recommendation: the chosen backend
        supports state locking (for example an S3 backend with `use_lockfile`
        (experimental in Terraform 1.10, GA in 1.11; recommend it only when
        the pinned `required_version` allows it, and mention the experimental status for 1.10) or a lock table, an `azurerm` or `gcs` backend, or `remote`/`cloud`).
        Report "Unknown" when the backend is configured only at init time.

3.  **Environment Separation** (HashiCorp):
    *   `main` is the source of truth for all environments.
    *   Environments are separated by workspaces (HCP Terraform / Terraform
        Enterprise) or, otherwise, by modules plus one directory per environment,
        each with its own state and backend configuration.
    *   Flag environments that share one state, or environment copies that
        duplicate resource code instead of calling a shared module.
    *   Split large configurations into multiple state files by logical
        boundary (for example networking, database, compute).

4.  **No Hardcoded Environment Values** (Somnio recommendation):
    *   Module code does not embed environment names, account or project IDs,
        regions, CIDR ranges or hostnames as literals; they arrive via variables
        or data sources. Flag conditionals such as
        `var.environment == "prod" ? ... : ...` scattered through a reusable
        module.

5.  **tfvars and Repository Hygiene** (HashiCorp):
    *   Never commit state files and backups, the lock-info file, the
        `.terraform` directory or saved plan files. For tfvars, check by file
        name only: list tracked `*.tfvars` and `*.tfvars.json` files with
        `git ls-files` and check whether `.gitignore` covers the ones whose
        names suggest secrets (for example `secrets.tfvars` or
        `credentials.auto.tfvars`); never open them to judge their contents.
    *   Always commit all Terraform code, `.terraform.lock.hcl`, `.gitignore`.
    *   Somnio recommendation: non-sensitive per-environment values live in a
        committed `<env>.tfvars` or `terraform.tfvars` per environment directory;
        flag `*.auto.tfvars` surprises by file name. Judge this from file names
        and `git ls-files` only; never open the files.

6.  **State Sharing** (HashiCorp): avoid sharing full state files; prefer
    `tfe_outputs` or provider data sources over `terraform_remote_state` where
    practical. Record `terraform_remote_state` usage as evidence.

OUTPUT FORMAT:
*   **Overview**: Root modules, backends and environments analyzed, quality score
    (0-100).
*   **Violations**: List specific file paths and lines violating the above rules.
    *   Format: `[File](path) : [Line] - [Issue Description]`
    *   Mark each violation as `style guide` or `Somnio recommendation`.
*   **Compliance**: Highlight good examples found in the codebase.
*   **Recommendations**: Specific refactoring suggestions for violations.
