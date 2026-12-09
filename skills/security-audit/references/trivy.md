# Security Trivy Scan

> Run Trivy filesystem scan for vulnerabilities if Trivy is installed. Optional step; skips gracefully if Trivy is not installed. If not installed, adds installation recommendation to report.

---

Goal: Run Trivy filesystem scan if installed. If not installed,
output NOT_INSTALLED status and installation instruction for report
integration.

TRIVY DETECTION (execute first):

```bash
echo "=== Trivy Filesystem Scan ==="
mkdir -p reports/.artifacts/security-audit

if ! command -v trivy &> /dev/null; then
  echo "Trivy: NOT_INSTALLED"
  echo "Recommendation: Install Trivy for comprehensive vulnerability scan"
  echo "  macOS: brew install trivy"
  echo "  Linux: see https://github.com/aquasecurity/trivy"
else
  echo "Trivy: INSTALLED"
fi
```

TRIVY SCAN (only if installed):

```bash
if command -v trivy &> /dev/null; then
  trivy fs . -f table 2>/dev/null | head -100 \
    || echo "Trivy fs scan complete"
fi
```

INFRASTRUCTURE (run last and once, after the artifact is saved, in every
repository; it replaces any earlier INFRASTRUCTURE part of the artifact
with its own, see ARTIFACT SAVE):

A repo that tracks no `.tf` file gets `NOT_APPLICABLE`. Static part:
Trivy's misconfiguration scanner on the Terraform files. Declared part:
the GCP default firewall rules `default-allow-ssh` and
`default-allow-rdp`, matched as whole names (not inside
`default-allow-ssh-iap`), that a tracked Markdown (`*.md`) file names and
no tracked `.tf` or `.tfvars` file names outside a comment line (a line
whose first non-blank characters are `#` or `//`; a `/* */` block or a
comment after code still counts as naming it). The Markdown files searched are
every one, at any depth, under each top-level directory that holds a
tracked `.tf` file, plus the root-level ones when a `.tf` file sits at
the repository root. `INFRA-001` comes from what the docs say, never
from the live GCP project: a doc that names a rule already deleted
raises it too (the fix is the doc), and a rule no doc names is never
reported. The static part runs with `--config /dev/null`, so a
`trivy.yaml` in the repository (its `output`, `exit-code`, `format`,
`severity`, skipped directories) cannot hide or redirect its rows. Run
the shell exactly as written; never add, drop or reword a row.

```bash
A=reports/.artifacts/security-audit/step_07_security_trivy.md
mkdir -p reports/.artifacts/security-audit
TF=$(git ls-files '*.tf' | wc -l | tr -d ' ')
# A re-run replaces its own part: cut an earlier ## INFRASTRUCTURE and the blank lines before it.
[ -f "$A" ] && awk '/^## INFRASTRUCTURE$/ { exit } /^$/ { b = b "\n"; next } { printf "%s%s\n", b, $0; b = "" }' "$A" > "$A.tmp" && mv "$A.tmp" "$A"
{
printf '\n## INFRASTRUCTURE\n\n'
printf 'TERRAFORM_FILES=%s\n' "$TF"
if [ "$TF" -eq 0 ]; then
  printf 'INFRASTRUCTURE: NOT_APPLICABLE (no tracked .tf files)\n'
else
  if ! command -v trivy &> /dev/null; then
    printf 'STATIC_STATUS: NOT_INSTALLED\n'
  else
    IGN=/dev/null  # Trivy exits FATAL when --ignorefile names a missing file
    [ -f .trivyignore ] && IGN=.trivyignore
    [ -f .trivyignore.yaml ] && IGN=.trivyignore.yaml
    ERR=reports/.artifacts/security-audit/trivy_config.stderr
    # --config /dev/null: Trivy otherwise loads ./trivy.yaml, whose output, exit-code, severity or skip-dirs would read as a clean scan.
    if ROWS=$(trivy config --config /dev/null --misconfig-scanners terraform \
        --severity MEDIUM,HIGH,CRITICAL --ignorefile "$IGN" -f template \
        --template '{{ range . }}{{ $t := .Target }}{{ range .Misconfigurations }}{{ .ID }}|{{ .Severity }}|{{ $t }}:{{ .CauseMetadata.StartLine }}|{{ .Title }}{{ "\n" }}{{ end }}{{ end }}' \
        . 2>"$ERR"); then
      ROWS=$(printf '%s\n' "$ROWS" | sed '/^[[:space:]]*$/d' | LC_ALL=C sort -u)
      printf 'STATIC_STATUS: OK\n'
      printf 'STATIC_ROWS=%s\n' "$(printf '%s' "$ROWS" | grep -c .)"
      [ -n "$ROWS" ] && printf '%s\n' "$ROWS"
    else
      printf 'STATIC_STATUS: FAILED %s\n' "$({ grep -m1 -E 'FATAL|ERROR' "$ERR" || head -1 "$ERR"; } | tr '|\t' '/ ')"
    fi
    rm -f "$ERR"
  fi
  DECL=$(git -c core.quotePath=false ls-files '*.tf' \
    | awk -F/ '{ print (NF > 1 ? $1 "/*.md" : ":(glob)*.md") }' \
    | LC_ALL=C sort -u | tr '\n' '\0' \
    | xargs -0 git -c core.quotePath=false grep -noE '[-[:alnum:]_]*default-allow-(ssh|rdp)[-[:alnum:]_]*' -- \
    | awk -F: '$3 ~ /^default-allow-(ssh|rdp)$/ && !seen[$1 FS $3]++' \
    | while IFS=: read -r f l n; do
        # Managed: a .tf or .tfvars line that names it and is not a comment line.
        git grep -hE "(^|[^-[:alnum:]_])$n([^-[:alnum:]_]|\$)" -- '*.tf' '*.tfvars' \
          | grep -qvE '^[[:space:]]*(#|//)' && continue
        printf 'INFRA-001|MEDIUM|%s:%s|GCP default firewall rule `%s` is described in the infra docs and not managed in Terraform\n' "$f" "$l" "$n"
      done | LC_ALL=C sort -u)
  printf 'DECLARED_ROWS=%s\n' "$(printf '%s' "$DECL" | grep -c .)"
  [ -n "$DECL" ] && printf '%s\n' "$DECL"
fi
} | tee -a "$A"
```

OUTPUT FORMAT (mandatory):

Include in artifact:
1. TRIVY STATUS: INSTALLED or NOT_INSTALLED
2. If INSTALLED: Vulnerability count by severity, critical findings
   summary, affected packages
3. If NOT_INSTALLED: Installation instruction (brew install trivy
   for macOS)
4. INFRASTRUCTURE: the last section of the artifact, written by the
   INFRASTRUCTURE block, one item per line in this order:
   - `## INFRASTRUCTURE`
   - `TERRAFORM_FILES=<n>`
   - n = 0: `INFRASTRUCTURE: NOT_APPLICABLE (no tracked .tf files)`
     and nothing else
   - `STATIC_STATUS: OK`, `STATIC_STATUS: NOT_INSTALLED` or
     `STATIC_STATUS: FAILED <first error line Trivy printed, with each
     | turned into / and each tab into a space>`
   - only when OK: `STATIC_ROWS=<n>`, then n rows
     `ID|Severity|file:line|Title` (ID and Title as Trivy writes them;
     severity MEDIUM, HIGH or CRITICAL; sorted, no duplicates)
   - `DECLARED_ROWS=<n>`, then n rows `INFRA-001|MEDIUM|file:line|<title>`,
     one per file and rule name, where <title> is exactly:
     GCP default firewall rule `<name>` is described in the infra docs and not managed in Terraform
   NOT_INSTALLED and FAILED mean the static part did not run: report
   them as such, never as zero findings. `STATIC_ROWS=0` is a clean
   scan. The rule id INFRA-001 and its title are fixed strings: the
   findings are fingerprinted by source (the audit type, `security`),
   rule, file and title.

ARTIFACT SAVE (mandatory):
Save the full analysis output to: reports/.artifacts/security-audit/step_07_security_trivy.md
Then run the INFRASTRUCTURE block once, in every repository: it cuts
any earlier `## INFRASTRUCTURE` part out of that file and appends its
section to the end. Do not rewrite the file after it; if you must, keep
that section byte for byte.
