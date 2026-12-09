---
description: >-
  Terraform/OpenTofu code quality audit (HashiCorp style). Triggers:
  'terraform best practices', 'terraform module review', 'iac code review'.
---

# Terraform Best Practices Check

Execute the Terraform Micro-Code Audit through sequential, modular rules.
Each rule validates the HCL against the HashiCorp style guide and standard
module structure, embedded in the rule file.

> **In-session (subagent) path**: Read `terraform-best-practices/agents/orchestrator.md`
> and follow ALL instructions. The orchestrator dispatches Wave 1 analyzers
> (mid tier) and Wave 2 scanners (cheap tier) in parallel, then hands off to
> the frontier-tier report-writer. This is the preferred path inside a Claude
> Code session.
>
> **CLI path** (`somnio run`): The sequential steps below are used by the
> CLI runner. They remain the authoritative execution order for that path.

## Step 1: Module Design & Composition
# model: mid

Read `terraform-best-practices/references/module-design.md` and follow ALL instructions in the prompt field

## Step 2: Variables & Outputs Analysis
# model: mid

Read `terraform-best-practices/references/variables-outputs.md` and follow ALL instructions in the prompt field

## Step 3: Naming & Code Style Analysis
# model: cheap

Read `terraform-best-practices/references/naming-style.md` and follow ALL instructions in the prompt field

## Step 4: Version Constraints Analysis
# model: cheap

Read `terraform-best-practices/references/version-constraints.md` and follow ALL instructions in the prompt field

## Step 5: State & Environment Separation Analysis
# model: mid

Read `terraform-best-practices/references/state-environments.md` and follow ALL instructions in the prompt field

## Step 6: Testing Quality Analysis
# model: cheap

Read `terraform-best-practices/references/testing-quality.md` and follow ALL instructions in the prompt field

## Step 7: Documentation Analysis
# model: cheap

Read `terraform-best-practices/references/documentation.md` and follow ALL instructions in the prompt field

## Step 8: Report Generation
# model: frontier

Read `terraform-best-practices/references/best-practices-format-enforcer.md` and follow ALL instructions in the prompt field
Read `terraform-best-practices/references/best-practices-generator.md` and follow ALL instructions in the prompt field
