# Terraform Best Practices Format Enforcer

> Enforce Markdown report format for all analysis outputs. Ensures consistent, readable reports suitable for documentation.

---

## FORMAT REQUIREMENTS

**CRITICAL**: All analysis outputs MUST follow these rules:

1.  **USE MARKDOWN FORMATTING**:
    *   `#` for main title, `##` for sections, `###` for subsections
    *   `**bold**` for field labels and key terms. Bold the field label only; never bold the numeric value after `**Score:**`.
    *   Backticks for file paths and code references
    *   `- ` for bullet points

2.  **MARKDOWN STRUCTURE**:
    *   Section headers: `## N. Section Name`
    *   Sub-headers: `### Key Findings`, `### Violations`, etc.
    *   Code refs: `` `path/to/file.tf:42` ``
    *   File paths: `` `modules/network/main.tf:42` ``

3.  **SECTION STRUCTURE**:
    Each scored section (3 to 9) must include, in this order:
    - Score (0-100 integer; a section shown as `N/A` with a reason stays `N/A` with no label, and the overall keeps its note listing excluded sections with renormalised weights; never replace it with a number)
    - Description (one-paragraph summary)
    - The section's structured sub-fields exactly as the template renders them
      (for example `**Module Layout:**`, `**Variable Coverage:**`)
    - `### Key Findings` (3-7 bullet points with dashes)
    - `### Violations` (`path/to/file.tf:line` references with the issue)
    - `### Recommendations` (prioritized, numbered actions)

4.  **SCORING LABELS**:
    - Strong: 85-100
    - Fair: 70-84
    - Weak: 0-69

5.  **FILE REFERENCES FORMAT**:
    - Always use: "path/to/file.tf:line_number"
    - Example: "modules/network/variables.tf:42 - Missing variable description"
    - Label each violation as a HashiCorp style guide point or a Somnio
      recommendation

6.  **CLOSE WITH SCORING METHODOLOGY**:
    *   The report MUST close with an unnumbered `## Appendix: Scoring Methodology` block,
        placed between `## 11. Evidence Index` and `## Report Metadata`
    *   Its `| Section | Weight |` rows MUST match this skill's own `## 2. Score Breakdown`
        row labels, in the same order, and MUST sum to 100%

7.  **WEIGHTS APPEAR ONLY IN THE APPENDIX**:
    *   Weights are shown ONLY in the `## Appendix: Scoring Methodology` block and in
        `references/best-practices-generator.md`
    *   NEVER add a Weight column to the `## 2. Score Breakdown` table

8.  **SECTION NAMES**:
    *   The eleven numbered sections are, in order: Executive Summary, Score
        Breakdown, Module Design & Composition, Variables & Outputs, Naming &
        Code Style, Version Constraints, State & Environment Separation,
        Testing Quality, Documentation, Prioritized Recommendations, Evidence
        Index. Do not rename, merge, add or reorder them.

## EXAMPLE OUTPUT FORMAT

VARIABLES & OUTPUTS
Score: 78 (Fair)
Description: Analysis of variable and output declarations.

Key Findings:
- 85% of variables declare a type and description
- Validation blocks are used sparingly and carry clear error messages
- Two variables use `type = any`
- Outputs are described and alphabetized

Violations:
- "modules/network/variables.tf:15" - Variable `tags` uses `type = any` (Somnio recommendation)
- "modules/storage/variables.tf:42" - Missing description (style guide)

Recommendations:
1. Replace `any` with explicit object or map types
2. Add descriptions to the flagged variables
3. Run terraform-docs in CI so the README stays in step

---

ENFORCE THIS MARKDOWN FORMAT FOR ALL ANALYSIS OUTPUTS.
