# Terraform Report Generator

> Generate the final Terraform/OpenTofu Project Health Audit report by integrating all analysis results and calculating scores using the standardized format structure from assets/report-template.md.

---

Goal: Generate the final Terraform/OpenTofu Project Health Audit report by
integrating all analysis results and calculating scores using the
standardized format structure from
assets/report-template.md.

Apply the "Terraform/OpenTofu Project Health Audit" rule to generate the full
report with:
- 9 section scores (0-100 integer): Tech Stack, Architecture, State
  Management, Module Interfaces, Testing, Code Quality, Documentation
  & Operations, CI/CD, AI Harness & Adoption
- Weighted overall score using: Tech Stack 0.18, Architecture 0.18,
  State Management 0.18, Module Interfaces 0.10, Testing 0.10, Code Quality 0.10,
  Documentation & Operations 0.03, CI/CD 0.03, AI Harness & Adoption 0.10
- ROUNDING RULE: Use standard mathematical rounding (0.5 rounds up).
  Do NOT apply subjective adjustments.
- CHECKS THAT COULD NOT RUN: each analysis artifact ends with a check
  table. A check whose tool is missing or whose runner status is
  `not_run` (also `init_failed` and `failed`) did not run there. A tool-backed check is dropped only when it ran for no root. When it ran for some roots but not others (10-root limit, private module, init failure), score it on the roots it ran for and list the uncovered roots in Key Findings; no cap. The 84 cap applies only to a section where a tool-backed check was dropped entirely. The remaining checks are re-weighted, so the section
  score reflects only what ran. A missing tool is never scored
  as a pass or as a failure. Each such section states
  `Score basis: N/M checks` as a bullet in its Key Findings (N checks
  scored out of M checks in the table); that line appears in Key
  Findings only and never in the Appendix: Scoring Methodology. The
  tool-backed checks are: engine and version (Tech Stack), `fmt`,
  `validate` and `tflint` (Code Quality).
- Important exclusions:
  * Do NOT recommend CODEOWNERS or SECURITY.md files - these are
    governance decisions, not technical requirements
  * Do NOT score or recommend on security (secrets, IAM,
    misconfigurations, `sensitive`, OIDC): it belongs to the standalone
    Security Audit (`somnio run sa`). A tracked `*.tfstate` counts only
    as a state hygiene finding
  * Never recommend a feature the pinned `required_version` lacks
    (`terraform test` needs 1.6 or later, `mock_provider` 1.7 or later,
    `moved` blocks 1.1 or later; state no version you did not verify)
- Labels: 85-100=Strong, 70-84=Fair, 0-69=Weak
- Markdown-formatted report ready for reading and sharing
- All sections with: Description, Score, Key Findings, Evidence,
  Risks, Recommendations, Counts & Metrics

NOTE: For security analysis, run the standalone Security Audit (`somnio run sa`, which runs `trivy config` over `.tf`). Security is not scored here: there is no Security section and no scorecard row.

MANDATORY REPORT STRUCTURE (15 numbered sections in exact order, plus
two trailing unnumbered blocks):
1. Executive Summary
2. At-a-Glance Scorecard
3. Tech Stack
4. Architecture
5. State Management
6. Module Interfaces
7. Testing
8. Code Quality (Linter & Warnings)
9. Documentation & Operations
10. CI/CD (Configs Found in Repo)
11. AI Harness & Adoption
12. Additional Metrics
13. Risks & Opportunities
14. Recommendations
15. Appendix: Evidence Index

Followed by two unnumbered blocks, in this order: "Appendix: Scoring
Methodology" (see assets/report-template.md for its exact shape — the
weights below are its authoritative source), then "Report Metadata".

Integrate results from all previous analysis steps:
- Tool detection, version alignment and validate results
- Repository Inventory findings
- Configuration Analysis results
- CI/CD Analysis findings
- Testing Analysis results
- Code Quality Analysis results
- State Management Analysis results
- Module Interfaces Analysis results
- Documentation Analysis results
- AI Harness & Adoption findings

Verify the Overall Score calculation:
- Check that the Overall Score uses the correct weighted formula
- Calculate: overall_score = round( Σ(section_score × weight) )
- Ensure the Overall Score is an integer value (0-100)
- Verify the label assignment: 85-100=Strong, 70-84=Fair, 0-69=Weak

A section whose artifact is missing or UNAVAILABLE is shown as `N/A` with the reason, never `Unknown/100`. It is excluded from the overall: renormalise the remaining weights proportionally (overall = round( Σ(score × weight) / Σ(included weights) )) and add a note beside the overall listing the excluded sections. Reference the missing files/artifacts in that note.

SECTION FORMAT REQUIREMENTS:
Each section MUST follow this exact format:

[Section Number]. [Section Name]

Description: [One-sentence description of the section's purpose]

Score: [Score]/100 ([Label])

Section 7 (Testing) EXCEPTION: MUST include the canonical coverage
fields between Score and Key Findings — "Code Coverage:" (with its
multi-dimension/monorepo/no-tool fallback sub-lines) and "Coverage
Breakdown:" — exactly as shown in assets/report-template.md. Extract
the values from the Testing analysis artifact (no coverage tool exists for Terraform: use the fallback `Not measured (no coverage tool detected/configured)`). Do NOT restate the
coverage percentage anywhere else in the section (Counts & Metrics
must not repeat it).

Key Findings:
- [Bullet point 1]
- [Bullet point 2]
- [Continue as needed]

Evidence:
- [File path or configuration reference]
- [Specific evidence item]
- [Continue as needed]

Risks:
- [Risk item 1]
- [Risk item 2]
- [Continue as needed]

Recommendations:
- [Recommendation 1]
- [Recommendation 2]
- [Continue as needed]

Counts & Metrics:
- [Metric name]: [Value]
- [Metric name]: [Value]
- [Continue as needed]

SPECIAL SECTION FORMATS:

1. Executive Summary:
Description: [Comprehensive analysis description]
Overall Score: [Score]/100 ([Label])
Top Strengths:
- [Strength 1]
- [Strength 2]
- [Continue as needed]
Top Risks:
- [Risk 1]
- [Risk 2]
- [Continue as needed]
Priority Recommendations:
1. [Recommendation 1]
2. [Recommendation 2]
3. [Continue as needed]

2. At-a-Glance Scorecard:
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

The scorecard has exactly the template's columns (`| Section | Score | Label |`). Never add Weight, Previous, Baseline, Change or Delta columns; trend data goes only in its defined slot.

Immediately below the scorecard, in this exact order: a
"> Test Coverage: [X]% (lines) — full breakdown in the Testing
section." blockquote (with its "no coverage tool detected" fallback as
a second line inside the SAME blockquote), the
"> Scoring: Strong (85–100) · Fair (70–84) · Weak (0–69)" legend, then
a one-sentence interpretation of the Overall Score. See
assets/report-template.md for the exact wording and punctuation (en
dash, middle dot).

12. Additional Metrics:
- Engine: [terraform/tofu and version, or not detected]
- Root modules count: [Count]
- Child (reusable) modules count: [Count]
- Resources / data sources: [Count] / [Count]
- Providers: [Count and names]
- Providers downloaded for validate: [list from the runner's `providers_downloaded` line, or none]
- `.tf` files: [Count]
- Test files: [Count]
- `required_version` constraint: [Constraint per root, or none]
- Lock files committed: [N]/[M] roots
- Security: not scored - run security-audit (`somnio run sa`)

Do NOT include a coverage percentage bullet here (no "Coverage %:" or
"Overall aggregated coverage %:"). Coverage lives only in the At-a-
Glance Scorecard's "Test Coverage" line and in the Testing section's
"Code Coverage:" / "Coverage Breakdown:" fields (see Section 7 above).

13. Risks & Opportunities:
- [Risk/Opportunity 1]
- [Risk/Opportunity 2]
- [Continue as needed]

14. Recommendations:
1. [Priority Level]: [Recommendation 1]
2. [Priority Level]: [Recommendation 2]
3. [Continue as needed]

15. Appendix: Evidence Index:
File Paths and Configs by Area:
[Area Name]:
- [File path or config reference]
- [Continue as needed]

FORMATTING RULES:
- USE MARKDOWN SYNTAX: Use ## headings, **bold**, `backtick` paths
- USE BOLD: Bold the field label only; never bold the numeric value after `**Score:**`.
- USE CODE BLOCKS: Backticks for file paths and inline code
- USE TABLES: Markdown pipe tables wherever the template renders one
- SECTION HEADERS: Use "## X. Section Name"; subsections use "### Name"
- FIELD LABELS: Bold them — "**Description:**", "**Score:**", etc.
- BULLET POINTS: Use "- " for all lists
- NUMBERED LISTS: Use "1. ", "2. " format
- SCORES: Always format as "[Score]/100 ([Label])"
- LABELS: Use "Strong" (85-100), "Fair" (70-84), "Weak" (0-69)

MONOREPO HANDLING:
For monorepo repositories (nx, turborepo, lerna):
- Include app-specific metrics in Counts & Metrics
- Report per-app coverage in the Testing section's "Coverage
  Breakdown:" field (e.g. `App [name]: [X]%, App [name2]: [Y]%`)
- Include app-specific evidence in Evidence sections
- Mention app names in descriptions where relevant
- Report cross-app consistency in Key Findings

VALIDATION CHECKLIST:
Before finalizing the report, verify:
✓ All 15 numbered sections are present, plus the two trailing
  unnumbered blocks (Appendix: Scoring Methodology, Report Metadata)
✓ All sections follow the required format
✓ All scores are integers with proper labels
✓ All evidence references actual files
✓ All recommendations are actionable
✓ Markdown formatting is used consistently
✓ Monorepo metrics are included if applicable
✓ Overall score calculation is correct
✓ Report uses proper Markdown headings and formatting

Format: Markdown-formatted report — ## headings, **bold** field
labels and pipe tables, exactly as assets/report-template.md renders
them. That template and references/report-format-enforcer.md are
authoritative on formatting; this file must not contradict them.
