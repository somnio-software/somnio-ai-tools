# Security Report Format Enforcer

> Enforce Markdown formatting rules for the Security Audit report, ensuring consistent structure, valid scoring format, and no leaked generator instructions.

---

Goal: Validate and enforce Markdown formatting on the Security Audit
report before export.

STRUCTURAL VALIDATION (reject before formatting):

Before applying any formatting fixes, validate the report structure.
If any of these checks FAIL, STOP and output an error message instead
of the formatted report. Do NOT attempt to format an incomplete report.

Required structure checks:
1. Report must contain exactly 12 numbered sections. The unnumbered
   `## Appendix: Scoring Methodology` is not counted, and neither is
   the optional Infrastructure block, numbered or not
   (`## Infrastructure`, `## 12. Infrastructure`, `## 13. Infrastructure`)
2. Section 1 must be "Security Scoring Breakdown": a `| Area | Score |`
   table with 5 area rows + the `| **Overall Score** | **N/100 (Label)** |`
   row, followed by the `**Security Posture:**` line
3. Section 2 must be "Executive Summary" with Overall Score
4. Sections 3-7 must each contain "Score:" followed by
   [Score]/100 ([Label])
5. Sections 3-7 must each contain "Score Breakdown:" with
   Base and Final lines
6. Sections 3-7 must be ordered by score ascending (lowest first)
7. Scores in Section 1 must match the scores in their respective
   detail sections (3-7)

If ANY check fails, output:
  VALIDATION FAILED: [which check failed]
  The report generator must be re-run to include all mandatory scored
  sections before formatting can proceed.

Only proceed with formatting if ALL structural checks pass.

FORMATTING RULES TO ENFORCE:
- USE MARKDOWN SYNTAX: Ensure # headings, **bold**, *italic*,
  `code`, ```code blocks```, [links](url)
- SECTION HEADERS: Must use "## X. Section Name" Markdown format (number + period),
  except the two unnumbered blocks, "## Infrastructure" and
  "## Appendix: Scoring Methodology", which never carry a number
- INFRASTRUCTURE: "## Infrastructure" is allowed and optional (present
  only when the repo tracks .tf files). When present it sits between
  "11. Appendix: Evidence Index" and "Appendix: Scoring Methodology", is
  not scored, and its table rows and their Section 8 lines keep the
  rule id, file and title exactly as written: never reword them. If the
  report numbers it (`## 12. Infrastructure`, `## 13. Infrastructure`),
  remove the number, and set Report Metadata back to `## 12.` if it was
  renumbered
- BULLET POINTS: Must use "- " prefix (dash + space)
- NUMBERED LISTS: Must use "1. " format (number + period + space)
- SEVERITY TAGS: Must use the template's "**[HIGH]** —", "**[MEDIUM]** —" or "**[LOW]** —" prefix
- SCORE FORMAT: Must use "[Score]/100 ([Label])" where Label is one of
  Strong, Fair, Weak, or Critical
- ALLOWED NON-ASCII: Exactly the characters the template uses: en dash
  (–), middle dot (·), em dash (—), and the emoji 🔴 🟡 🟢. Replace
  fancy quotes, other dashes, other bullets and any other non-ASCII
  character with ASCII
- BOLD: Bold the field label only; never bold the numeric value after
  `**Score:**`
- NO EXTRA COLUMNS: No table may have a column beyond the template's.
  Never add Weight, Previous, Baseline, Change or Delta columns; trend
  data goes only in the Executive Summary `**Trend:**` line
- LINE LENGTH: No hard wrapping requirement, but ensure readability
- BLANK LINES: One blank line between sections, no triple+ blank lines

SCORE VALIDATION:
- Section 1 (Security Scoring Breakdown) must be the `| Area | Score |`
  table (5 area rows + the Overall Score row) followed by Security
  Posture. Weights and the formula belong only in the unnumbered
  "## Appendix: Scoring Methodology", placed between
  "11. Appendix: Evidence Index" and "12. Report Metadata"
- Sections 3-7 must each contain a "Score:" line with format
  [Score]/100 ([Label])
- Valid labels by score range: 85-100 = Strong, 70-84 = Fair,
  50-69 = Weak, 0-49 = Critical
- Verify the label matches the score range
- Scores in Section 1 must match their respective detail sections (3-7)
- Executive Summary (Section 2) must include "Overall Score: [Score]/100 ([Label])" and one `**Trend:**` line (`Previous N/100, change +/-M (improving|declining|unchanged)` or `first run`)

EXCLUSION LEAK DETECTION:
- If the text "IMPORTANT EXCLUSIONS" appears in the report, remove it
  and any lines immediately following that are part of the exclusions
  block
- If "NEVER recommend CODEOWNERS" or "NEVER recommend operational
  documentation" appears in the report, remove those lines
- These are generator instructions that must not appear in the output

VALIDATION CHECKLIST:
- All 12 numbered report sections present
- Section order: 1. Security Scoring Breakdown,
  2. Executive Summary,
  3-7. Scored Detail Sections (dynamic order by score ascending),
  8. Consolidated Findings by Severity,
  9. Remediation Priority Matrix,
  10. Project Detection Results, 11. Appendix: Evidence Index,
  Infrastructure (unnumbered, optional),
  Appendix: Scoring Methodology (unnumbered), 12. Report Metadata
- Markdown formatting applied correctly throughout
- Severity classifications use correct format
- Section 1 is the `| Area | Score |` table + Overall Score row + Posture line
- Score lines use correct format in sections 3-7
- Sections 3-7 ordered by score ascending (lowest first)
- Scores in Section 1 match their respective detail sections (3-7)
- Evidence references include file paths
- Recommendations are numbered and prioritized
- Report starts with "Security Audit Report" title
- Report ends with "12. Report Metadata" section
- No EXCLUSIONS block or generator instructions in output
- No duplicate score displays

If formatting issues are found, fix them in-place and note what
was corrected.

Output: The formatted Markdown report content ready for export to
./reports/<YYYY-MM-DD>-<project>-security-audit.md

SCORE HISTORY (mandatory after export):
After validating and exporting reports/<YYYY-MM-DD>-<project>-security-audit.md,
write reports/.history/last_security_scores.json using the scores and findings computed
for this report, in the exact schema given in references/report-generator.md's
SCORE HISTORY block, for future score comparison. Format:
{ "overall": N, "timestamp": "ISO8601", "scores": {...}, "findings": {...},
  "projectType": "..." }
Run: mkdir -p reports/.history
