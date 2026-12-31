# Control Analysis

> Find out which of the standard's rules are written down and which are
> enforced by a tool that fails on a new violation, where those tools run,
> and how existing violations are tracked. Covers rule R9.

---

Goal: For each rule class the profile requires, decide whether the codebase
enforces it, by what, over which modules, where it runs, and whether
existing violations are held in a baseline that can only shrink.

INPUT (artifacts in `reports/.artifacts/architecture-audit/`):
- The step 1 to 3 artifacts (`step_*_module-map.md`,
  `step_*_dependency-graph.md`, `step_*_composition-analysis.md`): the
  architecture documentation found, the module map, the profile, and the
  violation counts by rule.
- `architecture-standard.md`, in the same directory as this file: section 2
  (rule classes per profile), rule R9, and the stack notes in section 10.

READ-ONLY DISCIPLINE:
- Never modify the audited repository and never run its checks: running a
  linter or a test suite can write caches or reports into the tree. Read
  configuration and scripts instead.

## 1. Written rules

Using the documentation step 1 found, record for each document:
- whether it contains a **module map** (which modules exist and their roles
  or layers);
- whether it contains **dependency rules** (what may depend on what: a
  matrix, a layering diagram with direction, or explicit "must not import"
  rules);
- whether it is current (yes, partly or no): spot-check two or three
  module or directory names and one dependency rule it states against the
  tree and the graph. When documents contradict each other and none is
  marked as superseded, say so: K1 reads them as stale.

## 2. Enforcement per rule class

The checkable rule classes are **R1** (feature isolation), **R2**
(acyclicity), **R5** (nothing depends on the root), **R6** (public
surface), **R7** (lower roles point down) and **R8** (layering and
containment).

Judge each class in its graph form (standard R9), here and in section 3:
- **R1, R5**: the violation kinds `metrics.json` lists under that `rule`;
- **R7**: the kinds listed under R7, plus `contract->feature`, which it
  lists under R3;
- **R2**: the cycles in `cyclesAllEdges`;
- **R6**: the edges with status `deep` in `data/module_edges.tsv`;
- **R8**: the layering and containment sites of step 3.

`metrics.json` lists only the kinds that occur today. Rate a check
against every edge the class forbids, not only those found.

What a module holds is outside every class. A check that stops every
import of the root enforces R5 even when nothing stops product logic from
being written in the root, and a non-composition file, a mixed directory or
a shared module of mixed roles is no existing violation of R5 or R7: C2, S4
and AP1 judge those.

A class is required when the effective profile lists it (standard
section 2) and the module graph can break it:
- R1 with at least two features;
- R2 with at least three modules;
- R6 when a module declares a public surface;
- R7 when a contract, shared, global-service or foundation module exists;
- R5 and R8 whenever the profile lists them.

Take the counts from the step 1 and step 2 artifacts. Assess every
required class; record the others too when a mechanism exists. When no
class is required, say so: K2 is then N/A.

For each class, find any mechanism that fails a build or a CI job when the
rule is broken (branch protection is not visible from the repository, so
a merge check counts only where the repository itself declares it):

- **Build-system boundaries**: physical modules whose manifests do not
  list each other, where the build rejects an undeclared dependency.
  Read standard section 10 first: a Dart pub workspace, a hoisting
  JavaScript package manager or a shared Python environment resolves
  undeclared siblings, so physical packages there count only together with
  a check that rejects such imports. For Dart, that is
  `depend_on_referenced_packages` and `implementation_imports` enabled, not
  suppressed, and failing CI: raised to `error`, or run by `flutter
  analyze` (fatal on infos and warnings by default), or by
  `dart analyze --fatal-infos`. Gradle `api` dependencies and SwiftPM
  without its explicit import check let undeclared imports through as
  well (section 10).
- **Lint and analyser rules**: Dart analyzer plugins (`plugins:` in
  `analysis_options.yaml`), `custom_lint` (only when CI runs
  `dart run custom_lint`), DCM banned imports (only when CI runs DCM),
  `@internal` with `invalid_use_of_internal_member` failing CI (between
  packages only), Kotlin `internal` or Java package-private declarations
  for R6, ESLint
  `import/no-restricted-paths`, `import/no-cycle`,
  `eslint-plugin-boundaries`, Nx `@nx/enforce-module-boundaries`,
  `dependency-cruiser` (`.dependency-cruiser.*`), Python `import-linter`
  (`.importlinter`, `[tool.importlinter]`), `tach`, ArchUnit, Konsist,
  NetArchTest, Go `depguard`.
- **Custom checks**: scripts in CI or hooks that parse imports. Read them
  and state which rule classes they actually check.

For every mechanism record: the rule classes it covers, the file that
configures it, its severity, which modules it covers, and where it runs (CI
workflow and job, required or optional; pre-commit or pre-push hook; editor
only).

Rate each class:
- **enforced**: a violation anywhere in the handwritten modules (as
  standard R9 counts them) fails CI on
  pull requests or a required merge check. Where changes land as plain
  commits on the trunk with no pull requests (step 2's merge workflow),
  CI that fails on every push to the trunk counts. Branch protection is
  not visible from the repository: rate from the workflow triggers and do
  not assume a required check;
- **partial**: it does, but only for some modules or packages (it counts
  as half). Record the share of handwritten lines the covered modules
  hold. Judge a check by what escapes it in the modules it scans: when a
  violation of another form passes (it catches one import pattern, or a
  test checks some directory pairs but not others), it rates **no** for
  the class; record it anyway. A baseline or allowlist of existing
  violations is not a gap in coverage: rate the class by its check, and
  judge the baseline in section 3. A check that does
  not look behind barrels or re-exports rates **no** for R8 when step 3
  records a layering or containment site reached through one in a module
  the check covers (the site's importing module, not the re-exporting
  one), unless the edge passes only because of the label the check gives a
  module, which is the next case.
  When the check gives a module another role than step 1 does, or a kind
  of its own (client, helper), compare
  edges, not labels. The class is partial when an edge of its graph form
  that exists today passes the check only because of that label, and such
  edges alone never make it **no**;
  those edges are a coverage gap, listed with their count and left out of
  section 3. With no such edge the difference changes nothing. **R1 has
  one exception**: a module the project keeps as shared, common or core
  code, whether the check calls it shared or leaves it off the feature list, and step 1 made a
  feature by line 1 of standard section 3 (its artifact lists them). The
  feature edges into and out of it that pass for that reason do not make
  R1 partial and are left out of section 3 too; I1 counts them. Rate R1
  as if they did not exist, and name the module. A module the project
  keeps as a feature and the check leaves out is an ordinary gap;
- **warn-only**: it reports at a severity CI does not fail on (info or
  warning, unless the CI command is fatal on them, as `flutter analyze` is
  by default), or runs where it cannot block a merge. When CI calls a
  shared template from another repository whose severity cannot be seen,
  take it from the repository's own statements about that job (comments,
  scripts, documentation); with none, rate warn-only and say so;
- **no**: nothing checks it, or only prose states it.

## 3. Existing violations

For each enforced or partial class that has existing violations inside
the modules its check covers (in the class's graph form, section 2), find
how the check tolerates them. Violations outside the covered modules are a
coverage gap, which K2 already scores; list their count, but they are not
held or tolerated by the check:
- a **baseline or allowlist** file the check reads (path, entry count);
- whether the check fails on growth, and whether it fails on, or
  automatically prunes, entries that no longer occur (a ratchet that can
  only shrink). Judge growth from what an entry keys on: the baseline
  misses growth when a violation that is not in it can pass the check,
  also when another violation has gone and the count stays the same (a
  new violation that takes the place of a removed one is growth). An entry
  per violation, in the unit named below, holds each one: a new violation
  has no entry and fails. So does an entry per finer key that every new
  violation must add (a file and package for an R8 pair, a module-to-module
  edge for an R2 cycle). A total, a count per key that can span several
  violations, a wildcard entry, and a key coarser than the unit (for a
  file-level site, a source-and-target module pair or a file; for R8
  containment, a module or a file alone; in each a new import inside a
  listed key passes) do not:
  a count cannot tell a swap from no change, and K3 treats that as the
  limit of a count baseline, not as growth to forgive. K3 scores a
  baseline that misses growth 2, not 5;
- ignore comments, disabled rules or suppressions in source (count them
  with `grep`).

For this section a violation is a file-level site, whatever the class,
except R2, where it is one cycle in `cyclesAllEdges`, and R8 containment,
where it is one (module, package) pair, the unit I5 counts. An entry per
such pair (or per file and package) holds every containment violation, and
a new import of a listed package inside a listed pair is no new violation;
an entry per module, or per file alone, does not hold it, since a new
package passes.
When no enforced or partial class has existing violations inside its
covered modules, write "none to hold": K3 is then not applicable.

## 4. Local feedback

For each **required** class rated enforced or partial, find whether a check
that earns it that rating also runs before code leaves a developer's
machine: in a Git hook (`.githooks/`, `.husky/`, `lefthook.yml`,
`.pre-commit-config.yaml`) that stops the commit or push on a violation, or
as an analyzer or lint rule that the editor shows as an error (info and
warning severities do not count). A build that rejects the
violating import (an undeclared dependency, an inaccessible declaration,
an import cycle) counts as well: it fails on the developer's machine. The local run
may be narrower than the one in CI (staged files, one package), as long as
it applies the same rule; K2 already scores coverage. A tracked hook with a documented install
step counts even though its activation cannot be seen; record that it is
opt-in. Record the hook, rule or build and the command it runs.

Then count the classes that have such a check; K4 scores that count. One
check that covers several classes counts once for each. A class that is not
required, or that is rated warn-only or no, does not count, whatever runs
locally; and a hook that runs other checks (formatting, unit tests) counts
for no class.

## ARTIFACT SAVE (mandatory)

Write `reports/.artifacts/architecture-audit/step_04_control-analysis.md`:
- **Written rules**: each document with module map yes/no, dependency rules
  yes/no, current yes/partly/no, and the evidence.
- **Enforcement table**: one row per rule class R1, R2, R5, R6, R7, R8 with
  required (yes/no, and the condition when the profile lists the class but
  the module graph cannot break it), rating (enforced / partial / warn-only /
  no), mechanism, configuring file, modules covered, where it runs; with
  it, the edges that pass because of a role or label difference and their count,
  and each module under the R1 exception, or "none".
- **Existing violations**: per enforced class, baseline path and size,
  ratchet behaviour, source suppressions; or "none to hold".
- **Local feedback**: one line per required class rated enforced or partial:
  the hook, editor check or build that runs its check locally and the
  command, or "none"; then the count of classes that have one, out of the classes
  required.

If the runner gave you a different artifact path for this step, write the
artifact there instead.
