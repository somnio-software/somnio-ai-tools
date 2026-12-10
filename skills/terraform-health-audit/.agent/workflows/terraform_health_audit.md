---
description: >-
  Terraform/OpenTofu repo health audit, static, scored report. Triggers: 'terraform audit', 'terraform health', 'iac audit', 'opentofu audit'.
---

# Terraform/OpenTofu Project Health Audit

Execute the Terraform/OpenTofu Project Health Audit through modular rules
organized in execution waves. Each rule produces output that feeds into the
final report. The audit is static: it never plans, applies or touches state,
and every terraform/tofu/tflint call goes through the runner in
`terraform-health-audit/references/static-runner.md`.

## Execution Discipline (NON-NEGOTIABLE)

- NEVER skip, combine, or abbreviate any step
- NEVER summarize a reference file instead of executing it
- ALWAYS read each reference file completely, then follow ALL its instructions
- ALWAYS log completion after each step: "STEP N COMPLETED: [result summary]"
- NEVER proceed to the next step without completing the current one
- If a step fails: document the failure and attempt recovery before moving on

## Wave 0: Environment Detection (Sequential) # model: cheap

Read `terraform-health-audit/references/tool-installer.md` and follow ALL instructions in the prompt field
STEP 0a COMPLETED: [log result]

Read `terraform-health-audit/references/version-alignment.md` and follow ALL instructions in the prompt field
STEP 0b COMPLETED: [log result]

Read `terraform-health-audit/references/version-validator.md` and follow ALL instructions in the prompt field
STEP 0c COMPLETED: [log result]

CRITICAL: If the repository has no `*.tf`, `*.tf.json`, `*.tofu` or `*.tofu.json` file, STOP and report "not applicable".

## Wave 1: Structure Analysis (Parallelizable) # model: cheap

Read `terraform-health-audit/references/repository-inventory.md` and follow ALL instructions in the prompt field
STEP 1 COMPLETED: [log result]

Read `terraform-health-audit/references/config-analysis.md` and follow ALL instructions in the prompt field
STEP 2 COMPLETED: [log result]

## Wave 2: Domain and Infrastructure Analysis (Parallelizable) # model: mid

Read `terraform-health-audit/references/state-management-analysis.md` and follow ALL instructions in the prompt field
STEP 3 COMPLETED: [log result]

Read `terraform-health-audit/references/module-interfaces-analysis.md` and follow ALL instructions in the prompt field
STEP 4 COMPLETED: [log result]

Read `terraform-health-audit/references/cicd-analysis.md` and follow ALL instructions in the prompt field
STEP 5 COMPLETED: [log result]

Read `terraform-health-audit/references/testing-analysis.md` and follow ALL instructions in the prompt field
STEP 6 COMPLETED: [log result]

Read `terraform-health-audit/references/code-quality.md` and follow ALL instructions in the prompt field
STEP 7 COMPLETED: [log result]

Read `terraform-health-audit/references/harness-analysis.md` and follow ALL instructions in the prompt field
STEP 8 COMPLETED: [log result]

## Wave 3: Documentation (Sequential) # model: cheap

Read `terraform-health-audit/references/documentation-analysis.md` and follow ALL instructions in the prompt field
STEP 9 COMPLETED: [log result]

## Wave 4: Report (Sequential - Requires ALL previous results) # model: frontier

Read `terraform-health-audit/agents/report-writer-agent.md` and follow ALL instructions.
STEP 10 COMPLETED: [log result]

Save the final Markdown report to `./reports/<YYYY-MM-DD>-<project>-terraform-health-audit.md`
STEP 11 COMPLETED: Report exported
