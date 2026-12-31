# Architecture Scoring

> Apply the fixed four-contour rubric to the evidence of steps 1 to 4 for
> the codebase's effective profile, map the result to a maturity band, read
> the five quality criteria, judge every rule and anti-pattern, and order
> the remediation plan. This step computes; it does not re-scan the
> repository.

---

Goal: Turn the step artifacts into a defensible score out of 100, a band,
and a plan whose order follows the standard and fits the profile.

INPUT (artifacts in `reports/.artifacts/architecture-audit/`):
- The step artifacts matching `step_*_module-map.md`,
  `step_*_dependency-graph.md`, `step_*_composition-analysis.md` and
  `step_*_control-analysis.md`.
- `data/metrics.json` (written by step 2). Read no other file under
  `data/`; the TSV files there are raw data for the earlier steps.
- Optionally, `reports/.history/last_architecture_scores.json`, the
  previous audit's scores in the audited checkout. It is read only for
  the change-locality trend in Step E; it never decides a check's outcome,
  a contour or the Total.
- `architecture-standard.md`, in the same directory as this file. Every
  metric ID (M1–M10), rule (R1–R10), anti-pattern (AP1–AP5), profile and
  driver below is defined there.

READ-ONLY DISCIPLINE:
- Do not modify or re-read the audited repository; work from the
  artifacts. A fact they do not settle is Not measured.

## THREE OUTCOMES PER CHECK

Every check ends in exactly one of these:

- **Scored**: points awarded from the table, with a one-line justification
  citing the artifact value or file.
- **Not applicable (N/A)**: the check's N/A condition below holds for this
  profile or stack. The check drops out of both the points earned and the
  points possible.
- **Not measured**: the check applies, but its evidence is missing (an
  artifact is absent, a metric is `null` where it should not be,
  extraction failed). Award 0 and write "Not measured: <reason>". Never
  estimate a value the artifacts do not hold, and never read a missing
  value as Healthy.

Read the effective profile (`profile.effective` in `metrics.json`) and the
drivers from the step 1 artifact before awarding anything.

## THE RUBRIC (4 contours × 25 points before N/A)

### Structural contour — 25

| Check | Points | Award | N/A when |
|---|---|---|---|
| **S1. Boundary form fits the profile** (R10, AP5) | 8 | Base by profile. **Compact**: 8. **Standard**: features each map to their own directory or directories → 8; some feature code lives in layer-wide or shared directories → 4; fewer than two features can be told apart → 0. **Large**: M10 ≥ 90 % → 8; ≥ 50 % → 4; < 50 % → 0. Then subtract 4 if code a driver concerns does not meet the driver's requirement (R10), and 4 if AP5 is Confirmed. Floor at 0. | never |
| **S2. Feature size balance** (M7, AP4) | 6 | M7 ≤ 2 → 6; ≤ 3 → 3; > 3 → 0. | fewer than four features |
| **S3. File size** (M8) | 5 | M8 = 0 → 5; ≤ 1 % → 3; > 1 % → 0. | never |
| **S4. Lower roles point down** (R7, AP1) | 6 | Count the sites of violation kinds whose `rule` is R7 or R3 (`contract->feature`) in `metrics.json`. Judge AP1 here on its signals other than "depends on a feature", which these sites already count. 0 sites and no such AP1 signal → 6; 1–5 sites, or one such signal → 3; more sites, or two or more such signals → 0. Signals count by kind, as AP1 lists them: the same signal in several modules is one signal. | never |

### Integration contour — 25

| Check | Points | Award | N/A when |
|---|---|---|---|
| **I1. Feature isolation** (R1, M1) | 7 | M1 = 0 → 7; ≤ 1 → 4; ≤ 1.5 → 2; > 1.5 → 0. In the Standard and Large profiles, fewer than two features → 0, because isolation cannot be shown. | Compact profile with fewer than two features |
| **I2. Acyclic graph** (R2, M2) | 6 | `largestCycleAllEdges` 0 → 6; 2–3 → 3; ≥ 4 → 0. Cycles are counted over every edge, forbidden ones included, except edges into the root: the root imports what it wires, so such an edge always closes a cycle, and C2 alone counts it (R5). A forbidden edge between other modules keeps its R1, R3 or R7 penalty, and a cycle through it also costs I2. | fewer than three modules |
| **I3. Public surfaces** (R6, M3) | 4 | M3 = 0 % → 4; ≤ 5 % → 2; > 5 % → 0. When `uncheckedEdgeShare` is above 50 %, or `deepEdgeShare` is `null` while allowed cross-module edges exist → Not measured (0). | Compact profile; no allowed cross-module edges |
| **I4. Navigation contracts** (R3, AP3) | 4 | Sites = route string literals passed to navigation calls outside contract modules. **Compact**: route names or paths are declared in one contract file and there are 0 sites → 4; 1–5 sites → 2; no such file, or more sites → 0. **Standard and Large**: cross-feature navigation goes through contract identifiers and there are 0 sites → 4; contracts exist and 1–5 sites remain → 2; no contracts, or more sites → 0. A feature importing another feature's screen is already counted by I1; do not count it here. | no navigation between features (a backend, a single-flow app); fewer than two features |
| **I5. Layering and containment** (R8) | 4 | R8 sites from step 3: its layering sites, one per file-level edge, plus its containment sites, one per (module, package) pair, a package reached through a re-export included when a name of it is used. 0 → 4; 1–5 → 2; 6–40 → 1; more → 0. | never |

### Composition contour — 25

| Check | Points | Award | N/A when |
|---|---|---|---|
| **C1. Substitutable wiring** (R4) | 8 | Count the R4 violation sites from step 3, one per (file, reached type) and kind however many calls the file makes, in any module other than the composition root: constructing another module's implementation, reaching its static singleton, looking up its implementation type where the root binds an interface, writing its registration. Step 3 says what is no site (a logger and a UI-kit helper that only shows something among them). 0 sites → 8; 1–5 → 4; 6–15 → 3; 16–40 → 2; 41–100 → 1; more → 0. No injection mechanism at all, with features constructing their own collaborators → 0 whatever the count. | never |
| **C2. Root holds composition only** (R5) | 7 | Sites from step 3 = the union, each file once, of: non-composition files inside the root (those that meet one of step 3's five tests: state kept outside a widget, its own access to stored or remote data, product text of its own, a product type, something for other modules); the smaller side of each directory that directly holds handwritten files of the root and of other modules (`rootMixedDirectories` in `metrics.json`, as step 3 recounted it; the other modules' side on a tie); and the files that meet one of those tests in a shared module only the root imports (`rootOnlyImported`), as step 3 counts them (an implementation of an interface the root binds, and the code only it uses, are not). A product rule that keeps no state is not a site: it earns or costs nothing here and is reported as a finding (Step F). Add the imports of the root from outside it, one per importing file and imported root file, leaving out importing files already counted (against the recounted site files). A module in a directory of its own is never a site because of where that directory sits, and AP1 still judges what it holds. 0 → 7; 1–5 → 3; 6–20 → 2; more → 0. | never |
| **C3. Route assembly** (R4) | 5 | The route tree (or HTTP route registration) is assembled in the root, from per-feature groups or directly, and no feature assembles another's routes → 5; central assembly, but 1–2 features assemble another's routes → 2; no central assembly, or more → 0. | the framework derives routes from the file system; the product has a single route |
| **C4. Proportionate root** (AP2) | 5 | Count the AP2 signals from step 3: M9 in Risk; a handwritten wiring file over 500 lines; one handwritten wiring file registering the bindings of more than five features. A wiring file passes instances it creates or obtains to application code, registers bindings, or provides instances through a scope (step 3 cites the line); start-up configuration and route definitions alone are not wiring, whatever the file is called. Generated wiring is left out. None → 5; one → 2; two or three → 0. | never |

### Control contour — 25

| Check | Points | Award | N/A when |
|---|---|---|---|
| **K1. Written standard** | 5 | A module map and dependency rules are written and match the code → 5; only one, or stale → 2; neither → 0. | never |
| **K2. Mechanical enforcement** (R9, M6) | 10 | Required classes are the profile's classes (standard section 2) that the module graph can break: R1 with at least two features, R2 with at least three modules, R6 when a module declares a public surface, R7 when a contract, shared, global-service or foundation module exists, R5 and R8 whenever the profile lists them. A class is judged in its graph form (standard R9): what the root or a shared module holds is C2's, S4's and AP1's, never a gap here. R1 is never partial because the project keeps as shared, common or core code a module that step 1 made a feature by standard section 3, line 1 (its own product screen and state holder). Enforced = 1 per class, 0.5 per class with partial coverage (step 4). Ratio = enforced ÷ required: 1 → 10; ≥ 0.5 → 6; > 0 → 3; 0 → 0. | no class is required (Compact profile with fewer than two features and fewer than three modules) |
| **K3. Debt ratchet** (R9) | 5 | For each class rated enforced or partial that has existing violations, in the class's graph form (standard R9), inside the modules its check covers (step 4; an edge that passes only because the check gives a module another role than step 1, or a kind of its own, is not one of them: step 4 lists it as a coverage gap, or leaves it to I1 where R1's exception holds): all of them are held in a baseline that fails on growth and fails on or prunes stale entries → 5; a baseline exists but misses growth or staleness → 2; violations are silenced ad hoc (ignore comments, a disabled rule, an allowlist nothing shrinks), or neither held nor silenced → 0. A baseline misses growth when a violation that is not in it can pass the check, also one that takes the place of a removed violation (a swap at the same count is growth): a total, a count per key that can span several violations, a wildcard entry, or a key coarser than the unit (for a file-level site, a (source, target) module pair or a file; for R8 containment, a module or a file alone; in each a new import inside a listed key passes), is such a baseline and earns 2, not 5. An entry per violation holds each one, in the unit step 4 names (a file-level site; one cycle for R2; one (module, package) pair for R8 containment, as I5 counts it), and so does an entry per finer key that every new violation must add (a file and package for R8 containment; a module-to-module edge for an R2 cycle). | no class rated enforced or partial, required or not, has existing violations, as this check counts them, inside the modules its check covers, including when nothing is enforced |
| **K4. Local feedback** | 5 | Count the required classes (K2) that step 4 rates enforced or partial and whose check also runs locally: a Git hook that stops the commit or push on a violation, an analyzer or lint rule the editor shows at error severity, or a build that rejects the import. One check that covers several classes counts for each of them. Two or more classes, or the only class required → 5; one of several → 2; none → 0. | Compact profile |

## COMPUTATION (execute before writing anything)

Step A. Decide every check's outcome (scored, N/A or not measured) and
award it, with a one-line justification citing the artifact value or file.
Only the condition in a check's *N/A when* column makes it N/A, and only
for the profile that column names; a check whose column says *never* is
scored or not measured.

Step B. For each contour, *earned* is the sum of its scored and not-measured
checks, and *possible* is the sum of the maxima of its checks that are not
N/A. Show each contour as `earned / possible`.

Step C. **Total** = round(100 × Σ earned ÷ Σ possible), over all four
contours, rounding halves up (62.5 → 63). With no N/A check, possible is
100 and the Total is the plain sum.

**Caps.** The Total is capped by K2 and by S1:
- K2 earns 0 (scored 0 or not measured): at most 64. A codebase that
  enforces none of its required rule classes is at most Partially
  modular, however few checks apply to it.
- K2 earns 3 or 6, or is N/A because no class is required yet: at most 84.
  Governed modular means tools hold every required class, which takes
  K2 = 10.
- K2 earns 10: no K2 cap.
- S1 earns 0 (scored 0 or not measured): at most 84. A codebase whose
  boundary form does not fit its profile is at most Modular, because the
  Governed band says the standard holds for the profile. S1 is never N/A.
  A Compact codebase starts at 8 and reaches 0 only through both
  deductions; a Standard or Large one can reach 0 on its base.
- S1 earns any points: no S1 cap.

A cap applies when the uncapped Total is above it. When several apply the
lowest sets the Total (K2 6 with S1 0 at an uncapped 88 gives 84, with
both reasons; with K2 0 and S1 0 the uncapped Total cannot pass 82, so
only the 64 cap applies). State the
uncapped value and the reason of every cap that applies next to the capped
one.

Step D. Map the Total to a maturity band. The band describes fitness for
the effective profile:
- **0–39 — Monolithic**: boundaries are conventions at best; the codebase
  behaves as one unit.
- **40–64 — Partially modular**: some modules are real, but features are
  coupled or the rules are not enforced.
- **65–84 — Modular**: modules, roles and dependencies mostly follow the
  standard for this profile; gaps remain in enforcement or in a contour.
- **85–100 — Governed modular**: the standard holds for this profile, the
  boundary form fits it (S1 earns points) and tools enforce every rule
  class it requires (K2 = 10).

Step E. **Quality criteria reading**: for every metric M1–M10 in standard
section 7, state the value and Healthy, Watch, Risk, N/A or Not measured.
A criterion's status is the worst status among its applicable metrics; a
criterion with no applicable metric is N/A. Change locality (M4, M5) is
read, not scored; when `reports/.history/last_architecture_scores.json`
exists, state the trend of M4 (the file stores `meanFeaturesPerChange`
only; M5 has no stored previous value); when it does not, say no history file was found,
not that no previous audit exists.

Step F. **Rule compliance**: for each of R1–R10, state **Met** (nothing
breaks it), **Partial** (only a SHOULD clause is broken), **Violated** (a
MUST clause is broken at any site) or **Not applicable** (the standard
says when), with the evidence, and whether it is enforced (from step 4:
Yes, Partial or No for the rule classes R1, R2 and R5–R8, and "—" for R3,
R4, R9 and R10, which step 4 does not rate). Map violation kinds to rules
by the `rule` field in `metrics.json`. Cycles have no `rule` field: R2's
violations are the cycles in `cyclesAllEdges`. With three or more modules,
a cycle over every edge (`largestCycleAllEdges` above 0) violates R2, one
through a forbidden edge included (edges into the root are left out, as R2
says); with fewer, R2 is Not applicable. A stateless product rule in the
root, or in a module only the root imports (step 3 lists them), violates R5 even when C2 has 0 sites: cite it and
say it costs no points. Brand hits outside the root (step 3, white-label
builds only) break R4's SHOULD clause: R4 is Partial when none of its MUST
clauses is broken, Violated when one is, and the hits themselves cost no
points in either case; a site C1 or C2 counts for another reason still
counts. When no rule class is required,
R9 is Not applicable; say which class becomes required first (R1 with a
second feature, R2 with a third module).

Step G. **Anti-patterns**: for each of AP1–AP5, list its signals from steps
1 to 3 (AP1 signals count by kind, as in S4: the same signal in several
modules is one). Two or more → **Confirmed**; one → **Warning**; none → **Not
found**. A signal that does not apply (the AP4 size signal with fewer than
four features, its fan-out signal with one) is left out, and an
anti-pattern the standard calls not applicable (AP3 with fewer than two
features) is **Not applicable**, whatever step 3 recorded.

Step H. **Remediation plan**: at most eight actions, each restoring a rule
or recovering points; never pad it, and with nothing to restore say so in
one line; with more than eight, merge actions of one stage. Order them by the stages
of standard section 9. Skip a stage the profile does not call for: never
recommend physical feature modules for a Compact or Standard codebase
unless a module driver applies (standard section 2), and recommend
merging modules when AP5 is Confirmed. For D3 code deferred by library or
chunk, the action is removing its eager imports, in stage 6. Within a stage, order by points recovered. Each action names
the modules or files involved, the rule it restores, the checks and points
it recovers, and the stage.

## ARTIFACT SAVE (mandatory)

Write `reports/.artifacts/architecture-audit/step_05_architecture-scoring.md`:
- **Profile**: measured and effective, the inputs, any override with its
  reason, and the drivers that apply.
- **Per-check table**: contour · check · outcome · points awarded / max ·
  justification with the evidence.
- **Contour scores** as `earned / possible`, and the **Total**:
  `[total]/100`, with the uncapped value and the reason when a
  cap lowers it.
- **Maturity band** with a one-sentence reading that names the profile.
- **Quality criteria reading** (Step E).
- **Rule compliance** (Step F).
- **Anti-patterns** (Step G).
- **Remediation plan** (Step H).

If the runner gave you a different artifact path for this step, write the
artifact there instead.
