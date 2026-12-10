# Terraform/OpenTofu Project Health Audit Report

**Project:** [PROJECT_NAME]
**Date:** [AUDIT_DATE]
**Auditor:** AI-Assisted Analysis
**Framework:** [Terraform/OpenTofu — root/reusable modules]

> **Exclusions:** Never recommend CODEOWNERS/SECURITY.md files. Security (secrets, IAM, misconfigurations, `sensitive`, OIDC) is not scored here: it belongs to `security-audit` (`somnio run sa`), which runs `trivy config` over `.tf`.

---

## 1. Executive Summary

**Description:** Comprehensive analysis of [Project Name] Terraform/OpenTofu [single root/multi-root repository] demonstrating [key characteristics].

**Overall Score:** [Score]/100 ([Label])

**Top Strengths:**
- [Strength 1]
- [Strength 2]
- [Strength 3]
- [Strength 4]
- [Strength 5]

**Top Risks:**
- [Risk 1]
- [Risk 2]
- [Risk 3]
- [Risk 4]
- [Risk 5]

**Priority Recommendations:**
1. [Recommendation 1]
2. [Recommendation 2]
3. [Recommendation 3]
4. [Recommendation 4]
5. [Recommendation 5]

---

## 2. At-a-Glance Scorecard

| Section | Score | Label |
|---------|-------|-------|
| Tech Stack | [Score]/100 | [Label] |
| Architecture | [Score]/100 | [Label] |
| State Management | [Score]/100 | [Label] |
| Module Interfaces | [Score]/100 | [Label] |
| Testing | [Score]/100 | [Label] |
| Code Quality (Linter & Warnings) | [Score]/100 | [Label] |
| Documentation & Operations | [Score]/100 | [Label] |
| CI/CD (Configs Found in Repo) | [Score]/100 | [Label] |
| AI Harness & Adoption | [Score]/100 | [Label] |
| **Overall** | **[Score]/100** | **[Label]** |

> **Test Coverage:** [X]% (lines) — full breakdown in the Testing section.
> Fallback when no coverage tool is detected: `Not measured (no coverage tool detected/configured)`

> **Scoring:** Strong (85–100) · Fair (70–84) · Weak (0–69)

[One-sentence interpretation of the Overall Score.]

---

## 3. Tech Stack

**Description:** [One-sentence description of the tech stack analysis].

**Score:** [Score]/100 ([Label])

### Key Findings
- [Finding 1]
- [Finding 2]
- [Finding 3]
- [Continue as needed]

### Evidence
- [File path or configuration reference]
- [Continue as needed]

### Risks
- [Risk item 1]
- [Continue as needed]

### Recommendations
- [Recommendation 1]
- [Continue as needed]

### Counts & Metrics
- [Metric name]: [Value]
- [Continue as needed]

---

## 4. Architecture

**Description:** [One-sentence description of the architecture analysis].

**Score:** [Score]/100 ([Label])

### Key Findings
- [Finding 1]
- [Finding 2]
- [Finding 3]
- [Continue as needed]

### Evidence
- [File path or configuration reference]
- [Continue as needed]

### Risks
- [Risk item 1]
- [Continue as needed]

### Recommendations
- [Recommendation 1]
- [Continue as needed]

### Counts & Metrics
- [Metric name]: [Value]
- [Continue as needed]

---

## 5. State Management

**Description:** [One-sentence description of the state management analysis].

**Score:** [Score]/100 ([Label])

### Key Findings
- [Finding 1]
- [Finding 2]
- [Finding 3]
- [Continue as needed]

### Evidence
- [File path or configuration reference]
- [Continue as needed]

### Risks
- [Risk item 1]
- [Continue as needed]

### Recommendations
- [Recommendation 1]
- [Continue as needed]

### Counts & Metrics
- [Metric name]: [Value]
- [Continue as needed]

---

## 6. Module Interfaces

**Description:** [One-sentence description of the module interfaces analysis].

**Score:** [Score]/100 ([Label])

### Key Findings
- [Finding 1]
- [Finding 2]
- [Finding 3]
- [Continue as needed]

### Evidence
- [File path or configuration reference]
- [Continue as needed]

### Risks
- [Risk item 1]
- [Continue as needed]

### Recommendations
- [Recommendation 1]
- [Continue as needed]

### Counts & Metrics
- [Metric name]: [Value]
- [Continue as needed]

---

## 7. Testing

**Description:** [One-sentence description of the testing analysis].

**Score:** [Score]/100 ([Label])

**Code Coverage:** [X]% (lines)
> Multi-dimension stacks (JS/TS): `[X]% lines / [Y]% branches / [Z]% functions`
> Monorepo / multi-app: `App [name]: [X]%, App [name2]: [Y]%`
> No coverage tool: `Not measured (no coverage tool detected/configured)`

**Coverage Breakdown:**
- `[module/package/app]`: [X]% (lines[, [Y]% branches, [Z]% functions — where extracted])
- [Continue per module/package/app]
- [Single-package projects: "N/A — single package, see Code Coverage above"]
- [No data: "(no coverage data — artifact missing or no coverage tool configured)"]

### Key Findings
- [Finding 1]
- [Finding 2]
- [Finding 3]
- [Continue as needed]

### Evidence
- [File path or configuration reference]
- [Continue as needed]

### Risks
- [Risk item 1]
- [Continue as needed]

### Recommendations
- [Recommendation 1]
- [Continue as needed]

### Counts & Metrics
- [Metric name]: [Value]
- [Continue as needed]

---

## 8. Code Quality (Linter & Warnings)

**Description:** [One-sentence description of the code quality analysis].

**Score:** [Score]/100 ([Label])

### Key Findings
- [Finding 1]
- [Finding 2]
- [Finding 3]
- [Continue as needed]

### Evidence
- [File path or configuration reference]
- [Continue as needed]

### Risks
- [Risk item 1]
- [Continue as needed]

### Recommendations
- [Recommendation 1]
- [Continue as needed]

### Counts & Metrics
- [Metric name]: [Value]
- [Continue as needed]

---

## 9. Documentation & Operations

**Description:** [One-sentence description of the documentation and operations analysis].

**Score:** [Score]/100 ([Label])

### Key Findings
- [Finding 1]
- [Finding 2]
- [Finding 3]
- [Continue as needed]

### Evidence
- [File path or configuration reference]
- [Continue as needed]

### Risks
- [Risk item 1]
- [Continue as needed]

### Recommendations
- [Recommendation 1]
- [Continue as needed]

### Counts & Metrics
- [Metric name]: [Value]
- [Continue as needed]

---

## 10. CI/CD (Configs Found in Repo)

**Description:** [One-sentence description of the CI/CD analysis].

**Score:** [Score]/100 ([Label])

### Key Findings
- [Finding 1]
- [Finding 2]
- [Finding 3]
- [Continue as needed]

### Evidence
- [File path or configuration reference]
- [Continue as needed]

### Risks
- [Risk item 1]
- [Continue as needed]

### Recommendations
- [Recommendation 1]
- [Continue as needed]

### Counts & Metrics
- [Metric name]: [Value]
- [Continue as needed]

---

## 11. AI Harness & Adoption

**Description:** [One-sentence description of the AI harness state].

**Score:** [Score]/100 ([Label])

**Maturity:** [sin harness | harness básico | harness sólido | paved path]

### Harness Coverage
| Dimension | Status | Points |
|---|---|---|
| CLAUDE.md | [Status] | [Score]/13 |
| Rules | [Status] | [Score]/9 |
| Permissions | [Status] | [Score]/13 |
| Hooks | [Status] | [Score]/14 |
| Pre-push git hook | [Status] | [Score]/11 |
| Agents | [Status] | [Score]/11 |
| Commands / Skills | [Status] | [Score]/9 |
| Advanced orchestration | [Status] | [Score]/5 |
| Lifecycle | [Status] | [Score]/3 |
| Harness versioning | [Status] | [Score]/12 |
| **Total** | | **[Score]/100** |

### Key Findings
- [Finding 1]
- [Finding 2]
- [Continue as needed]

### Evidence
- [File path or configuration reference]
- [Continue as needed]

### Risks
- [Risk item 1]
- [Continue as needed]

### Actions to Raise the Score
1. **[+N] [Action 1].** [Concrete how-to] → dimension D, X/Y → Y/Y.
2. **[+N] [Action 2].** [Concrete how-to] → dimension D, X/Y → Y/Y.
- [Continue as needed, sorted by points recovered descending]

### Counts & Metrics
- [Metric name]: [Value]
- [Continue as needed]

---

## 12. Additional Metrics

- **Engine:** [terraform/tofu and version, or not detected]
- **Root modules count:** [Count]
- **Child (reusable) modules count:** [Count]
- **Resources / data sources:** [Count] / [Count]
- **Providers:** [Count and names]
- **Providers downloaded for validate:** [list from the runner's `providers_downloaded` line, or none]
- **`.tf` files:** [Count]
- **Test files:** [Count]
- **`required_version` constraint:** [Constraint per root, or none]
- **Lock files committed:** [N]/[M] roots
- **Security:** not scored - run security-audit (`somnio run sa`)

---

## 13. Risks & Opportunities

- [Risk/Opportunity 1]
- [Risk/Opportunity 2]
- [Risk/Opportunity 3]
- [Risk/Opportunity 4]
- [Risk/Opportunity 5]
- [Risk/Opportunity 6]
- [Risk/Opportunity 7]
- [Risk/Opportunity 8]

---

## 14. Recommendations

1. **[Priority Level]:** [Recommendation 1]
2. **[Priority Level]:** [Recommendation 2]
3. **[Priority Level]:** [Recommendation 3]
4. **[Priority Level]:** [Recommendation 4]
5. **[Priority Level]:** [Recommendation 5]
6. **[Priority Level]:** [Recommendation 6]
7. **[Priority Level]:** [Recommendation 7]
8. **[Priority Level]:** [Recommendation 8]
9. **[Priority Level]:** [Recommendation 9]
10. **[Priority Level]:** [Recommendation 10]

---

## 15. Appendix: Evidence Index

**Tech Stack:**
- [File path or config reference]
- [Continue as needed]

**Architecture:**
- [File path or config reference]
- [Continue as needed]

**State Management:**
- [File path or config reference]
- [Continue as needed]

**Module Interfaces:**
- [File path or config reference]
- [Continue as needed]

**Testing:**
- [File path or config reference]
- [Continue as needed]

**Code Quality:**
- [File path or config reference]
- [Continue as needed]

**Documentation:**
- [File path or config reference]
- [Continue as needed]

**CI/CD:**
- [File path or config reference]
- [Continue as needed]

**AI Harness & Adoption:**
- [File path or config reference]
- [Continue as needed]

---

## Appendix: Scoring Methodology

**Weighted formula** (weights sum to 1.00 — the authoritative source is this skill's
`references/report-generator.md`; this table is a read-only summary of what was applied):

| Section | Weight |
|---------|--------|
| Tech Stack | 0.18 |
| Architecture | 0.18 |
| State Management | 0.18 |
| Module Interfaces | 0.10 |
| Testing | 0.10 |
| Code Quality (Linter & Warnings) | 0.10 |
| Documentation & Operations | 0.03 |
| CI/CD (Configs Found in Repo) | 0.03 |
| AI Harness & Adoption | 0.10 |
| **Total** | **1.00** |

**Rounding rule:** Standard mathematical rounding (0.5 rounds up). No subjective adjustment.

**Scoring bands:** Strong (85–100) · Fair (70–84) · Weak (0–69)

---

## Report Metadata

| Field | Value |
|-------|-------|
| Generated by | Somnio CLI v3.5.0 |
| Skill | terraform-health-audit |
| Date | [YYYY-MM-DD] |
| Somnio AI Tools | https://github.com/somnio-software/somnio-ai-tools |
