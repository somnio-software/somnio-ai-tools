# Security Audit Report

---

## 1. Security Scoring Breakdown

| Area | Score |
|------|-------|
| Sensitive File Protection | [Score]/100 ([Label]) |
| Secret Detection | [Score]/100 ([Label]) |
| Dependency Security | [Score]/100 ([Label]) |
| Supply Chain Integrity | [Score]/100 ([Label]) |
| Security Automation & CI/CD | [Score]/100 ([Label]) |
| **Overall Score** | **[Score]/100 ([Label])** |

**Security Posture:** [Secure / Needs Attention / At Risk / Critical]

> **Scoring:** Strong (85–100) · Fair (70–84) · Weak (50–69) · Critical (0–49)

---

## 2. Executive Summary

**Description:** Comprehensive security analysis of [Project Name] [project type] project.

**Overall Score:** [Score]/100 ([Label])

**Trend:** Previous [N]/100, change [+/-M] ([improving|declining|unchanged])
> _(First run, with no previous score: write `**Trend:** first run`.)_

**Top Findings:**
- [Finding 1 with severity]
- [Finding 2 with severity]
- [Finding 3 with severity]
- [Continue as needed]

**Priority Recommendations:**
1. [Recommendation 1]
2. [Recommendation 2]
3. [Recommendation 3]
4. [Continue as needed]

---

> **Sections 3–7** are dynamically ordered by score ascending (lowest score = Section 3, highest = Section 7).

---

## [N]. [Section Name]

> _(One of: Sensitive File Protection · Secret Detection · Dependency Security · Supply Chain Integrity · Security Automation & CI/CD)_

**Description:** [Brief explanation of what this section evaluates]

**Score:** [Score]/100 ([Label])

**Score Breakdown:**
- Base: [100 or 0]
- [Deduction reason]: -[value]
- [Bonus reason]: +[value]
- **Final:** [Score]/100 ([Label])

### Key Findings
- **[HIGH/MEDIUM/LOW]** — [Finding 1]
- [Continue as needed]

### Evidence
- `[File path or config reference with line numbers]`
- [Continue as needed]

### Risks
- [Risk 1]
- [Continue as needed]

### Recommendations
1. [Recommendation 1]
2. [Continue as needed]

> **Dependency Security section MUST include:**
> - Dependency Age Analysis: Outdated count, Deprecated count
> - Top 10 outdated dependencies list
> - Deprecated packages list

---

## 8. Consolidated Findings by Severity

### 🔴 [HIGH] — Immediate Action Required
1. [Finding description] — Source: [file analysis/secrets/deps/sast/infra]
2. [Continue as needed, or "No HIGH severity findings"]

### 🟡 [MEDIUM] — Address Soon
1. [Finding description] — Source: [file analysis/secrets/deps/sast/infra]
2. [Continue as needed, or "No MEDIUM severity findings"]

### 🟢 [LOW] — Best Effort
1. [Finding description] — Source: [file analysis/secrets/deps/sast/infra]
2. [Continue as needed, or "No LOW severity findings"]

> _(Each finding row of the `## Infrastructure` table, never its fixed `| - | - | - |` rows, is listed once under its severity (CRITICAL under HIGH) as `[Rule] — [file:line] — [Title] — Source: infra`, the three fields copied verbatim from that table.)_

---

## 9. Remediation Priority Matrix

| Priority | Finding | Effort | Impact |
|----------|---------|--------|--------|
| 1 | [Finding] | [Low/Medium/High] | [Low/Medium/High] |
| 2 | [Finding] | [Low/Medium/High] | [Low/Medium/High] |
| [Continue as needed] | | | |

---

## 10. Project Detection Results

- **Detected project type(s):** [Type or "N types: X, Y, Z" when multi-tech monorepo]
- **Project paths:** [path per type, e.g. `flutter@.`, `nodejs@apps/web`]
- **Framework/runtime:** [Framework version]
- **Package manager:** [Manager]
- **Repository structure:** [single app / monorepo / multi-tech monorepo]
- **Source files scanned:** [File extensions and directories]
- **Infrastructure as code:** [Terraform ([N] tracked .tf files) or "None (no tracked .tf files)"]

---

## 11. Appendix: Evidence Index

**Sensitive Files:**
- [File path or config reference]
- [Continue as needed]

**Secret Patterns:**
- [File path or config reference]
- [Continue as needed]

**Dependencies:**
- [File path or config reference]
- [Continue as needed]

**Dependency Age:**
- [step_05 artifact reference, outdated/deprecated evidence]
- [Continue as needed]

**Configuration:**
- [File path or config reference]
- [Continue as needed]

---

## Infrastructure

> _(Only when the step_07 artifact says `TERRAFORM_FILES` above 0, with or without rows; omit this block when it says `NOT_APPLICABLE`. Never numbered, never scored. Rows: one per artifact row, in the artifact's order, each field copied verbatim; the "Static scan did not run" row in place of the static rows when the static scan did not run; the "No infrastructure findings" row alone when the scan ran and there are no rows.)_

**Terraform files:** [TERRAFORM_FILES] · **Static scan:** [OK / NOT_INSTALLED / FAILED reason]

| Rule | Severity | File | Title |
|------|----------|------|-------|
| - | - | - | Static scan did not run: [NOT_INSTALLED or FAILED reason] |
| [ID] | [Severity] | [file:line] | [Title] |
| INFRA-001 | MEDIUM | [file:line] | GCP default firewall rule `[name]` is described in the infra docs and not managed in Terraform |
| [Continue as needed] | | | |
| - | - | - | No infrastructure findings |

---

## Appendix: Scoring Methodology

**Area Weights:**
- Sensitive File Protection: 0.25
- Secret Detection: 0.30
- Dependency Security: 0.20
- Supply Chain Integrity: 0.10
- Security Automation & CI/CD: 0.15

**Formula:** overall = round(file_protection * 0.25 + secret_detection * 0.30 + dependency * 0.20 + supply_chain * 0.10 + automation * 0.15)

---

## 12. Report Metadata

| Field | Value |
|-------|-------|
| Scan date | [Date] |
| Project path | [Path] |
| Project type | [Detected type] |
| Tools used | [List of tools] |
| Total findings | [Count] |
| Scan duration | [Duration or N/A] |
| Generated by | Somnio CLI v3.4.22 |
| Skill | security-audit |
| Somnio AI Tools | https://github.com/somnio-software/somnio-ai-tools |
