# Security Report Generator

> Synthesize all security findings into a comprehensive security audit report with quantitative scoring, severity classifications, and actionable recommendations. MUST follow the exact 12-section structure from assets/report-template.md. Every section in the template is MANDATORY, except the unnumbered `## Infrastructure`, which follows its own presence rule (INFRASTRUCTURE SECTION below). Do not merge, skip, or rename sections. Scored detail sections (3-7) MUST be dynamically ordered by score ascending.

---

Goal: Generate the final Security Audit report by integrating all
analysis results using the standardized format structure from
assets/report-template.md.

IMPORTANT EXCLUSIONS (generator instructions only - do NOT include in output):
- NEVER recommend CODEOWNERS or SECURITY.md files (governance decisions,
  not technical requirements)
- NEVER recommend operational documentation (runbooks, deployment
  procedures, monitoring)

OUTPUT DIRECTIVE: Do NOT include the EXCLUSIONS block above in the
report output. These are instructions for the generator only.

MANDATORY REPORT STRUCTURE (12 sections):
1. Security Scoring Breakdown (`| Area | Score |` table: 5 area rows + the Overall Score row, then the Security Posture line)
2. Executive Summary (Overall Score + top findings + priority recommendations)
3-7. Scored Detail Sections (DYNAMIC ORDER — sorted by score ascending, lowest first):
   - Sensitive File Protection (scored)
   - Secret Detection (scored)
   - Dependency Security (scored)
   - Supply Chain Integrity (scored)
   - Security Automation & CI/CD (scored)
8. Consolidated Findings by Severity
9. Remediation Priority Matrix
10. Project Detection Results
11. Appendix: Evidence Index
Infrastructure (unnumbered `## Infrastructure`, not scored, only when
   step_07 says TERRAFORM_FILES above 0; placed between 11. Appendix:
   Evidence Index and Appendix: Scoring Methodology; see INFRASTRUCTURE
   SECTION)
Appendix: Scoring Methodology (unnumbered `## Appendix: Scoring Methodology`,
   placed between 11. Appendix: Evidence Index and 12. Report Metadata,
   so Report Metadata stays the last block; carries the area weights and
   the Overall Score formula)
12. Report Metadata

DYNAMIC ORDERING INSTRUCTION:
After computing all 5 section scores in Step B, sort the scored detail
sections (3-7) by score ascending. The section with the LOWEST score
gets number 3, the next lowest gets 4, and so on up to 7. This ensures
the CTO sees the weakest areas first. In case of tied scores, use this
tiebreaker order: Secret Detection, Sensitive File Protection,
Dependency Security, Supply Chain Integrity, Security Automation & CI/CD.

STEP ARTIFACT INTEGRATION:
Read ALL step artifact files in this run's artifacts directory — the
directory under reports/.artifacts/ that contains this audit's
step_*.md files (reports/.artifacts/ for in-session subagent dispatch;
reports/.artifacts/security-audit/ for `somnio run`). Match each
artifact by its step-number prefix:
- step_01_* (tool detection, PROJECT_DETECTION_RESULTS for multi-tech;
  use for Section 10)
- step_02_* (file protection findings, .gitignore coverage,
  environment file status)
- step_03_* (secret scan results, severity counts, pattern matches)
- step_04_* (git history secrets; GIT_HISTORY_FINDINGS count;
  NOT_INSTALLED adds install recommendation)
- step_05_* (CVE counts, outdated deps, lock file status, automated
  tooling, CI/CD status)
- step_06_* (outdated count, deprecated count and list, dependency age
  evidence)
- step_07_* (Trivy scan; if INSTALLED and used, apply +15 Security
  Automation bonus. Its last part, `## INFRASTRUCTURE`, feeds the
  unnumbered Infrastructure section, Section 8 and Section 10, and is
  not scored: see INFRASTRUCTURE SECTION)
- step_08_* (SAST OWASP findings, plus Firebase App Check status if
  Firebase Auth is detected — flag as MEDIUM if enforcement is UNENFORCED
  or UNVERIFIED — and SMS region policy status if phone sign-in is
  detected — LOW/informational; add to Consolidated Findings as
  LOW/MEDIUM; does not affect scoring)
- step_09_* (AI findings, if available; otherwise note "Skipped")

If an expected step_NN_* artifact is absent, note it as missing rather
than searching other directories.

For each scored section (3-7), extract the relevant findings from the
artifacts above, apply the scoring rubric, and show the computed score
with the deductions/additions that led to it. The score computation
must be traceable from evidence in the artifacts.

SCORING SYSTEM:

5 Scored Sections, weights:
- Sensitive File Protection (Weight: 0.25) - Source: Step 2
- Secret Detection (Weight: 0.30) - Source: Step 3
- Dependency Security (Weight: 0.20) - Source: Steps 5+6 (step_06
  authoritative for age/deprecation)
- Supply Chain Integrity (Weight: 0.10) - Source: Step 5 subset
- Security Automation & CI/CD (Weight: 0.15) - Source: Steps 2+5+7
  (step_07 Trivy used = +15 if INSTALLED)

Score Labels and Security Posture Mapping:
- 85-100 = Strong = "Secure"
- 70-84 = Fair = "Needs Attention"
- 50-69 = Weak = "At Risk"
- 0-49 = Critical = "Critical"

SCORING RUBRICS:

Sensitive File Protection - Start at 100, deduct:
- .env tracked in git (verified via git ls-files in step_02): -30 per file
- Private key or cert tracked: -25 per file
- Missing .gitignore for env files (only if step_02 confirms no .env pattern): -15
- Missing platform patterns: -10 per category
- Cloud credential file tracked: -25 per file
- Bonus: .env.example with safe placeholders: +5
- Bonus: Multi-directory .gitignore: +5

Secret Detection - Start at 100, deduct:
- HIGH finding (hardcoded secret/API key): -20 per finding (max -60)
- MEDIUM finding (cloud/payment keys): -10 per finding (max -40)
- LOW finding: -3 per finding (max -15)
- Secrets in git history (from step_04 Gitleaks GIT_HISTORY_FINDINGS): -15
- Bonus: Pre-commit secret hooks: +5
- Bonus: .gitleaks.toml present: +5

Dependency Security - Start at 100, deduct:
- Critical CVE: -25
- High CVE: -15
- Medium CVE: -5
- Low CVE: -2
- More than 5 outdated deps: -10 (use step_06 count if available)
- More than 10 outdated deps: -20 (use step_06 count if available)
- Deprecated package: -10 per package (max -30)
- Missing lock file: -20
- Bonus: All deps at latest: +5
- Bonus: Lock file with SHA256: +5

Supply Chain Integrity - Start at 100, deduct:
- Git-sourced dependency: -10 per dep
- External path-based dependency: -5 per dep
  (absolute paths, or relative paths that resolve outside the repository root)
- Internal/in-repo path packages: 0 deduction
  (relative path: entries that resolve inside the repository root or within the
  same monorepo workspace — these are first-party packages, not a supply-chain risk;
  report them as informational only under Key Findings with no severity tag)
- No lock file: -25
- Missing integrity hashes: -15
- Unknown registry dependency: -20 per dep
- Tree depth greater than 6: -5
- Circular dependencies: -10
- Bonus: 100% official registry: +10
- Bonus: Verified checksums: +5

Security Automation & CI/CD - Start at 0, add:
- Automated dependency updates configured (Dependabot / Renovate / GitLab Dependency Scanning / equivalent): +20
- Snyk configured: +15
- CI/CD vulnerability scanning (any platform: GitHub Actions, GitLab CI, Bitbucket Pipelines): +20
- CI runs on PRs/MRs (pull_request / merge_request / pull-requests triggers on any platform): +10
- Pre-commit security hooks: +10
- Lock file validation in CI (npm ci / --frozen-lockfile / cargo --locked / equivalent on GitHub Actions, GitLab CI, or Bitbucket Pipelines): +10
- Additional scanner (trivy/grype): +15
- Cap at 100

OVERALL SCORE FORMULA:
overall = round(file_protection * 0.25 + secret_detection * 0.30
          + dependency * 0.20 + supply_chain * 0.10
          + automation * 0.15)

All section scores must be clamped to 0-100 range before applying
the formula. The Overall Score in the Security Scoring Breakdown
(Section 1) and Executive Summary (Section 2) must match. The weights
and the formula are reproduced, unchanged, in the unnumbered
"## Appendix: Scoring Methodology" block (never in Section 1).

MANDATORY SCORING COMPUTATION (execute before writing report):

You MUST compute all scores BEFORE generating any report content.
A report without scores is INVALID and must not be produced.

SCORE COMPARISON (before generating):
If reports/.history/last_security_scores.json exists, read it and extract:
- previous "overall" score
- previous "timestamp"
After computing the new overall score in Step C, calculate the change
(current - previous). Always write the one defined Trend line in the
Executive Summary (Section 2), directly after the Overall Score line:
"**Trend:** Previous [N]/100, change [+/-M] ([improving|declining|unchanged])"
or, when no history exists, "**Trend:** first run". Trend data goes only
in that slot.

Step A - Extract scoring data from each artifact:
  - From step_02: .env tracked count (only count if step_02 verified via
    git ls-files and reported as tracked; .env in .gitignore = 0 count),
    key/cert count, .gitignore coverage, platform patterns, .env.example
    status, multi-dir .gitignore count
  - From step_03: HIGH/MEDIUM/LOW finding counts, pre-commit hooks,
    .gitleaks.toml presence
  - From step_04: GIT_HISTORY_FINDINGS count (if >0 apply -15); if
    Gitleaks NOT_INSTALLED add recommendation to install Gitleaks
  - From step_05: Critical/High/Medium/Low CVE counts, outdated dep
    count, lock file status, SHA256 hashes, automated tooling
    (DepUpdate tool name: Dependabot/Renovate/GitLab DS/equivalent),
    CI platform(s) detected, CI_SECURITY_SCANNING status,
    CI_PR_TRIGGERS status, CI_LOCKFILE_VALIDATION status,
    Snyk status, pre-commit security hooks,
    git-sourced deps (GIT_SOURCED_COUNT/LIST),
    external path-based deps (PATH_EXTERNAL_COUNT/LIST — these are penalised),
    internal path-based deps (PATH_INTERNAL_COUNT/LIST — informational only, no penalty),
    registry sources
  - From step_06: outdated dep count (authoritative if more detailed
    than step_05), deprecated dep count, deprecated package list
  - From step_07: Trivy INSTALLED and used (apply +15 Security
    Automation bonus); Trivy findings if any. The `## INFRASTRUCTURE`
    part adds nothing to any score
  - From step_08: SAST OWASP findings (SQL injection, XSS, path
    traversal) and, if Firebase Auth is in use, App Check status
    (code-level presence and live enforcement: ENFORCED/UNENFORCED/
    UNVERIFIED) plus, if phone sign-in is in use, SMS region policy
    status (configured/unrestricted) - add to Consolidated Findings
    (Section 8) as LOW/MEDIUM; include in Remediation Priority Matrix
    if applicable

Step B - Compute each section score using the rubrics above:
  1. Sensitive File Protection: Base 100, apply deductions/bonuses,
     clamp 0-100
  2. Secret Detection: Base 100, apply deductions/bonuses, clamp 0-100
  3. Dependency Security: Base 100, apply deductions/bonuses,
     clamp 0-100
  4. Supply Chain Integrity: Base 100, apply deductions/bonuses,
     clamp 0-100
  5. Security Automation & CI/CD: Base 0, apply additions,
     clamp 0-100

Step C - Compute Overall Score:
  overall = round(file_protection*0.25 + secret_detection*0.30
            + dependency*0.20 + supply_chain*0.10 + automation*0.15)

Step D - Determine labels for each score and Overall using the
mapping: 85-100 = Strong, 70-84 = Fair, 50-69 = Weak, 0-49 = Critical

Step E - Verify all 6 scores (5 sections + overall) are computed
before proceeding to write any report content.

REJECTION CRITERIA:
If you cannot compute a score for any section due to missing artifact
data, assign score 0 and note "Score: 0/100 (Critical) - Insufficient
data from [missing artifact]". Never omit a scored section.

SEVERITY CLASSIFICATION:
- HIGH: Hardcoded secrets, exposed credentials, critical vulnerabilities
- MEDIUM: Missing .gitignore patterns, outdated dependencies with
  known CVEs, insecure configurations
- LOW: Informational findings, missing automated tooling, best
  practice suggestions

SECURITY POSTURE LABELS (score-based):
- Secure: Overall Score 85-100
- Needs Attention: Overall Score 70-84
- At Risk: Overall Score 50-69
- Critical: Overall Score 0-49

SECTION FORMAT REQUIREMENTS:
Scored sections (3-7) MUST each follow this exact format:
- Description: Brief explanation of what this section evaluates
- Score: [Score]/100 ([Label])
- Score Breakdown: Show starting score, each deduction/bonus applied
  with its value, and the final clamped score. Example:
    Base: 100
    - Missing .gitignore for env files: -15
    - Missing platform patterns (Flutter): -10
    + Multi-directory .gitignore: +5
    Final: 80/100 (Fair)
- Key Findings: Bullet list of findings with severity tags
- Dependency Age Analysis (Dependency Security section only):
  Outdated count, Deprecated count, Top outdated/deprecated packages
- Evidence: File paths, line numbers, and concrete references
  (sourced from step artifact .md files)
- Risks: What could go wrong if findings are not addressed
- Recommendations: Numbered, prioritized actions to improve

SPECIAL SECTION FORMATS:

Security Scoring Breakdown (Section 1):
- A `| Area | Score |` table with one row per scored section; each Score
  cell is "[Score]/100 ([Label])"
- The last row is "| **Overall Score** | **[Score]/100 ([Label])** |"
- Followed by "**Security Posture:** [Posture]"
- No table may have a column beyond the template's: never add Weight,
  Previous, Baseline, Change or Delta columns
- Weights and the formula do not appear here; they live in the
  "## Appendix: Scoring Methodology" block
- This is THE FIRST THING a CTO sees when opening the report

Executive Summary (Section 2):
- Must include "Overall Score: [Score]/100 ([Label])"
- Must include Top Findings and Priority Recommendations

INFRASTRUCTURE SECTION (unnumbered `## Infrastructure`, not scored):
- Source: the `## INFRASTRUCTURE` part of the step_07_* artifact(s), in the
  format of references/trivy.md (OUTPUT FORMAT item 4). Read it; never
  re-run, re-derive or complete it.
- Presence: write the section in every run where that part says
  TERRAFORM_FILES above 0, also when it has no rows and when the static
  scan did not run. Omit it entirely when it says
  `INFRASTRUCTURE: NOT_APPLICABLE`. If step_07 has no `## INFRASTRUCTURE`
  part, omit the section and say so in the Section 10 bullet.
- Placement: after 11. Appendix: Evidence Index, before the unnumbered
  "## Appendix: Scoring Methodology". Never numbered: it is not a 13th
  section, and 12. Report Metadata stays the last block.
- First line: "**Terraform files:** N · **Static scan:** S", where N is
  TERRAFORM_FILES and S is the text after "STATIC_STATUS: " as written
  (OK, NOT_INSTALLED, or FAILED with its reason).
- Then the table `| Rule | Severity | File | Title |`, one row per
  artifact row (the STATIC_ROWS rows, then the DECLARED_ROWS rows), in
  the artifact's order. Split each artifact row on its first three `|`:
  ID, Severity, file:line, and the rest is the Title. Copy each field as
  written: no rewording, reordering, merging, added backticks or bold,
  keeping the backticks the INFRA-001 title has. An INFRA-001 row says
  what the infra docs describe, not what the live GCP project holds (a
  doc naming a rule already deleted raises one too): never present it
  as a rule seen in GCP.
- STATIC_STATUS NOT_INSTALLED or FAILED means the static scan did not
  run. The table then starts with this fixed row, its bracket replaced
  by that status, followed by the INFRA-001 rows; never write it as a
  clean scan:
  | - | - | - | Static scan did not run: [NOT_INSTALLED or FAILED reason] |
- STATIC_STATUS OK with STATIC_ROWS=0 and DECLARED_ROWS=0: the table
  holds only this fixed row:
  | - | - | - | No infrastructure findings |
- Not scored: the five areas, their weights, the Overall Score and the
  Section 1 table are the same as without this section.
- Section 8: each artifact row (never a fixed row) is also listed once
  under its severity, CRITICAL under HIGH, as
  "N. [Rule] — [file:line] — [Title] — Source: infra", the three fields
  copied from the table. The weekly triage fingerprints a finding from
  its source (the audit type, `security`), rule, file and title: any
  other wording opens a duplicate ticket.
- Totals: those rows count as findings at the severity they are listed
  under in Section 8, in Report Metadata "Total findings" and in the
  score history "findings". The two fixed rows count nowhere.
- Section 10 bullet "Infrastructure as code": "Terraform (N tracked .tf
  files)", or "None (no tracked .tf files)" for NOT_APPLICABLE.

FORMATTING RULES:
- USE MARKDOWN SYNTAX: Use ## headings, **bold**, `backtick` paths
- USE BOLD: Bold the field label only; never bold the numeric value after `**Score:**`.
- USE CODE BLOCKS: Backticks for file paths and inline code
- USE TABLES: Markdown pipe tables wherever the template renders one
- SECTION HEADERS: Use "## X. Section Name"; subsections use "### Name".
  The two unnumbered blocks, "## Infrastructure" and
  "## Appendix: Scoring Methodology", never carry a number
- BULLET POINTS: Use "- " for all lists
- NUMBERED LISTS: Use "1. ", "2. " format
- SEVERITY: Always format as "**[HIGH]** — [Finding]" (also MEDIUM, LOW), as the template does
- SCORES: Always format as "[Score]/100 ([Label])"

VALIDATION CHECKLIST:
Before finalizing the report, verify:
- All 12 numbered sections are present
- "## Infrastructure" is present, unnumbered, between 11 and the
  Scoring Methodology appendix exactly when step_07 says TERRAFORM_FILES
  above 0; its rows match the artifact field by field, and each finding
  row appears once in Section 8 with "Source: infra"
- Section 1 (Security Scoring Breakdown) is a `| Area | Score |` table with 5 area rows + the Overall Score row + the Security Posture line, and no extra columns
- All 5 scored sections (3-7) have Score line with [Score]/100 ([Label])
- All scored sections have Description/Score/Score Breakdown/Key Findings/Evidence/Risks/Recommendations
- Scored sections (3-7) are ordered by score ascending (lowest first)
- Executive Summary (Section 2) includes Overall Score and the Trend line
- "## Appendix: Scoring Methodology" sits between 11 and 12, so Report Metadata is the last block
- Scores in Section 1 match scores in their respective detail sections (3-7)
- All findings have severity classifications
- All evidence references actual files and line numbers
- All recommendations are actionable and prioritized
- No EXCLUSIONS block appears in the output
- Security posture label matches the Overall Score range
- Report starts with "Security Audit Report" (no other text before it)
- Report is complete shareable Markdown
- No duplicate score displays (old At-a-Glance Scorecard and Score Index are gone)

Format: Markdown-formatted report — ## headings, **bold** field
labels and pipe tables, exactly as assets/report-template.md renders
them. That template and references/report-format-enforcer.md are
authoritative on formatting; this file must not contradict them.

Run before saving: mkdir -p reports

SCORE HISTORY (mandatory after writing report):
After writing reports/<YYYY-MM-DD>-<project>-security-audit.md,
write reports/.history/last_security_scores.json with:
{ "overall": [current overall score], "timestamp": "[ISO8601]",
  "scores": { "sensitiveFile": N, "secretDetection": N, "dependencySecurity": N,
    "supplyChainIntegrity": N, "securityAutomation": N },
  "findings": { "high": N, "medium": N, "low": N },
  "projectType": "[string]" }
"findings" holds the Section 8 counts, Infrastructure rows included.
Run: mkdir -p reports/.history
