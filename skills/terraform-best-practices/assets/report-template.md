# Terraform Best Practices Audit Report

**Project:** [PROJECT_NAME]
**Date:** [AUDIT_DATE]
**Auditor:** AI-Assisted Analysis

---

## 1. Executive Summary

**Overall Score:** [XX]/100 ([Strong/Fair/Weak])

**Description:**
[One paragraph summary of the Terraform/OpenTofu code quality and key findings]

**Top Strengths:**
- [Strength 1]
- [Strength 2]
- [Strength 3]

**Critical Issues:**
- [Critical Issue 1]
- [Critical Issue 2]
- [Critical Issue 3]

**Immediate Action Items:**
1. [Most urgent action]
2. [Second priority action]
3. [Third priority action]

---

## 2. Score Breakdown

| Section | Score | Label |
|---------|-------|-------|
| Module Design & Composition | [XX]/100 | [Label] |
| Variables & Outputs | [XX]/100 | [Label] |
| Naming & Code Style | [XX]/100 | [Label] |
| Version Constraints | [XX]/100 | [Label] |
| State & Environment Separation | [XX]/100 | [Label] |
| Testing Quality | [XX]/100 | [Label] |
| Documentation | [XX]/100 | [Label] |
| **Weighted Overall** | **[XX]/100** | **[Label]** |

> **Scoring:** Strong (85–100) · Fair (70–84) · Weak (0–69)

---

## 3. Module Design & Composition

**Score:** [XX]/100 ([Label])

**Description:**
[Summary of module design and composition findings]

**Module Layout:**
- Root modules: [XX]
- Child modules: [XX]
- Standard files (`main.tf`, `variables.tf`, `outputs.tf`) present: [XX]% of modules
- Nested module calls use relative paths: [Yes/Partial/No]

**Composition:**
- `provider` blocks inside child modules: [None/Found]
- Child modules calling other child modules: [None/Found]
- Maximum module nesting depth: [XX]

### Key Findings
- [Finding 1]
- [Finding 2]
- [Finding 3]

### Violations
- `[path/to/module/main.tf:XX]` — [Module Issue]: [Description]
- `[path/to/module/providers.tf:XX]` — [Composition Issue]: [Description]

### Recommendations
1. [Recommendation 1]
2. [Recommendation 2]
3. [Recommendation 3]

---

## 4. Variables & Outputs

**Score:** [XX]/100 ([Label])

**Description:**
[Summary of variable and output findings]

**Variable Coverage:**
- Variables with `type`: [XX]%
- Variables with `description`: [XX]%
- Optional variables with a `default`: [XX]%
- `type = any` usage: [XX] occurrences
- `validation` blocks: [XX]

**Output Coverage:**
- Outputs with `description`: [XX]%
- `sensitive` flags noted on secret-like values: [XX] (flag usage only; no security assessment)

### Key Findings
- [Finding 1]
- [Finding 2]
- [Finding 3]

### Violations
- `[path/to/variables.tf:XX]` — [Variable Issue]: [Description]
- `[path/to/outputs.tf:XX]` — [Output Issue]: [Description]

### Recommendations
1. [Recommendation 1]
2. [Recommendation 2]
3. [Recommendation 3]

---

## 5. Naming & Code Style

**Score:** [XX]/100 ([Label])

**Description:**
[Summary of naming and code style findings]

**Naming:**
- Identifiers in snake_case: [XX]% compliant
- Resource type repeated in the resource name: [XX] occurrences
- Singleton resources named `this`/`main`: [Used/Not Used/Not Applicable]

**Formatting:**
- Argument order (`count`/`for_each`, arguments, blocks, `lifecycle`, `depends_on`): [Compliant/Violations Found]
- Two-space indentation and aligned `=`: [Compliant/Violations Found]
- Comment style (`#` only): [Compliant/Violations Found]

### Key Findings
- [Finding 1]
- [Finding 2]
- [Finding 3]

### Violations
- `[path/to/file.tf:XX]` — [Naming Issue]: [Description]
- `[path/to/file.tf:XX]` — [Style Issue]: [Description]

### Recommendations
1. [Recommendation 1]
2. [Recommendation 2]
3. [Recommendation 3]

---

## 6. Version Constraints

**Score:** [XX]/100 ([Label])

**Description:**
[Summary of version constraint findings]

**Terraform Core:**
- `required_version` declared: [XX] of [XX] configurations
- Constraint style in root modules: [Pessimistic/Exact/Loose/Missing]

**Providers and Modules:**
- Providers in `required_providers` with `source` and `version`: [XX]%
- Registry/remote module calls with a pinned `version` or `ref`: [XX]%
- `.terraform.lock.hcl` committed for root modules: [Yes/Partial/No]

### Key Findings
- [Finding 1]
- [Finding 2]
- [Finding 3]

### Violations
- `[path/to/terraform.tf:XX]` — [Version Issue]: [Description]
- `[path/to/main.tf:XX]` — [Module Source Issue]: [Description]

### Recommendations
1. [Recommendation 1]
2. [Recommendation 2]
3. [Recommendation 3]

---

## 7. State & Environment Separation

**Score:** [XX]/100 ([Label])

**Description:**
[Summary of state and environment separation findings]

**Backend:**
- Root modules with a `backend` block: [XX] of [XX]
- Remote backend with locking: [Yes/Partial/No/Unknown]

**Environments:**
- Environment separation mechanism: [Directories/Workspaces/Branches/None/Unknown]
- Hardcoded environment values in module code: [None/Found]
- `.tfvars` and `.gitignore` hygiene: [Good/Needs Improvement]

### Key Findings
- [Finding 1]
- [Finding 2]
- [Finding 3]

### Violations
- `[path/to/backend.tf:XX]` — [Backend Issue]: [Description]
- `[path/to/main.tf:XX]` — [Environment Issue]: [Description]

### Recommendations
1. [Recommendation 1]
2. [Recommendation 2]
3. [Recommendation 3]

---

## 8. Testing Quality

**Score:** [XX]/100 ([Label])

**Description:**
[Summary of testing quality findings]

**Native Tests:**
- Native test files (`.tftest.hcl`/`.tftest.json`, `.tofutest.hcl`/`.tofutest.json`): [XX]
- Modules with at least one test: [XX]%
- `run` blocks using `command = plan`: [XX] / `command = apply`: [XX]
- Provider mocks (`mock_provider`): [Used/Not Used]

**Examples and Validation:**
- Modules with an `examples/` directory: [XX]%
- Tests exercising `validation` blocks (`expect_failures`): [XX]

### Key Findings
- [Finding 1]
- [Finding 2]
- [Finding 3]

### Violations
- `[path/to/tests/file.tftest.hcl:XX]` — [Test Issue]: [Description]
- `[path/to/module]` — [Missing Test]: [Description]

### Recommendations
1. [Recommendation 1]
2. [Recommendation 2]
3. [Recommendation 3]

---

## 9. Documentation

**Score:** [XX]/100 ([Label])

**Description:**
[Summary of documentation findings]

**READMEs:**
- Modules with a `README.md`: [XX]%
- README describes purpose and usage: [Good/Needs Improvement]

**Generated Docs and Examples:**
- terraform-docs configuration or markers: [Present/Missing]
- Examples with a README: [XX]%
- Variable/output descriptions present: [XX]%

### Key Findings
- [Finding 1]
- [Finding 2]
- [Finding 3]

### Violations
- `[path/to/module/README.md]` — [Documentation Issue]: [Description]
- `[path/to/module]` — [Missing Documentation]: [Description]

### Recommendations
1. [Recommendation 1]
2. [Recommendation 2]
3. [Recommendation 3]

---

## 10. Prioritized Recommendations

### 🔴 Critical (Must Fix Immediately)
1. [Critical recommendation with file reference]
2. [Critical recommendation with file reference]

### 🟠 High Priority
1. [High priority recommendation]
2. [High priority recommendation]
3. [High priority recommendation]

### 🟡 Medium Priority
1. [Medium priority recommendation]
2. [Medium priority recommendation]
3. [Medium priority recommendation]

### 🟢 Low Priority (Nice to Have)
1. [Low priority recommendation]
2. [Low priority recommendation]

---

## 11. Evidence Index

**Module Files Analyzed:**
- `[path/to/module/main.tf]`
- `[path/to/module/modules/child/main.tf]`

**Variable and Output Files Analyzed:**
- `[path/to/module/variables.tf]`
- `[path/to/module/outputs.tf]`

**Version and Provider Files Analyzed:**
- `[path/to/terraform.tf]`
- `[path/to/.terraform.lock.hcl]`

**Backend and Environment Files Analyzed:**
- `[path/to/backend.tf]`
- `[path/to/envs/prod/main.tf]`

**Test and Example Files Analyzed:**
- `[path/to/tests/main.tftest.hcl]`
- `[path/to/examples/basic/main.tf]`

**Documentation Files Analyzed:**
- `[path/to/module/README.md]`
- `[path/to/.terraform-docs.yml]`

---

## Appendix: Scoring Methodology

**Weighted formula** (weights sum to 100% — the authoritative source is this skill's
`references/best-practices-generator.md`; this table is a read-only summary of what was applied):

| Section | Weight |
|---------|--------|
| Module Design & Composition | 20% |
| Variables & Outputs | 20% |
| Naming & Code Style | 10% |
| Version Constraints | 15% |
| State & Environment Separation | 15% |
| Testing Quality | 10% |
| Documentation | 10% |
| **Total** | **100%** |

**Rounding rule:** Standard mathematical rounding (0.5 rounds up). No subjective adjustment.

**Scoring bands:** Strong (85–100) · Fair (70–84) · Weak (0–69)

---

## Report Metadata

| Field | Value |
|-------|-------|
| Generated by | Somnio CLI v3.5.0 |
| Skill | terraform-best-practices |
| Date | [YYYY-MM-DD] |
| Somnio AI Tools | https://github.com/somnio-software/somnio-ai-tools |
