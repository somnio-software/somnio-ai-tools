# Changelog

All notable changes to the Somnio CLI will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [3.4.12] - 2026-12-03

### Added

- **Kimi Code is a supported agent.** Kimi Code (Moonshot AI's coding agent, `kimi`) loads user skills from `$KIMI_CODE_HOME/skills/<name>/SKILL.md` (default `~/.kimi-code/skills`) and project skills from `.kimi-code/skills` at the git root, and the CLI did not install there. The new `kimi` agent uses the `skillDir` format, like Claude Code, in those folders, and `setup`, `skills install/update/remove`, `uninstall`, `status` and agent detection follow `KIMI_CODE_HOME`. `somnio run --agent kimi` runs each step with `kimi -p`, which already applies Kimi Code's `auto` permission policy. The shared `~/.agents/skills` and `.agents/skills`, which Kimi Code also reads, are left to skills.sh and other agents. While `KIMI_CODE_HOME` is set, remove, update and uninstall do not touch `~/.kimi-code`, because no earlier release installed there and it may be another profile's data root. Kimi Code also loads flat `<name>.md` skills and no release wrote its folders without a manifest, so `uninstall --skills` removes only what a manifest records there. In a folder with no manifest, a file, link or directory with a Somnio skill's name or the `somnio` prefix is kept and reported; with a manifest the sweep is skipped, so it stays without a report. The exception is a link between agents' folders (`~/.claude/skills` or `~/.qwen/skills` → `~/.kimi-code/skills`, or the reverse): with no manifest there, the other agent's sweep reaches the real folder and treats it as its own. Qwen CLI's deletes the plain files and links it matches and keeps folders; Claude Code's also deletes hand-written folders named like a Somnio skill or starting with `somnio-`, with their contents, when the `name` in their `SKILL.md` matches the folder. `setup` and `skills install`, global or project, keep a directory of that name that no manifest records, with a warning, and finish a copy killed part way.

### Changed

- **`~/.kimi-code/skills` is a protected folder for other agents too while `KIMI_CODE_HOME` relocates Kimi Code.** With another agent's folder linked to it (`~/.gemini/skills` or `~/.qwen/skills` → `~/.kimi-code/skills`), `skills install` now refuses, `setup` exits 70, and `skills update`, `skills remove` and `uninstall --skills` skip that folder. When `~/.kimi-code/skills` is itself the link, the agent whose current folder it reaches keeps working on that folder as long as the folder is reached through no link of its own (`yieldsSharedFolder`). With `~/.claude -> ~/dotfiles/claude` Claude Code's install exits 70 instead, and with `~/.kimi-code/skills` → `~/.codex/skills` and `CODEX_HOME` set, `skills remove` and `uninstall --skills` leave `~/.codex/skills`. As an install folder, a real `~/.kimi-code/skills` stays protected from every other agent, also from one whose variable points there (`CODEX_HOME=~/.kimi-code`). A rules folder linked to it (`~/.cursor/somnio_rules` → `~/.kimi-code/skills`) and a variable spelled with `..` after a link (`CODEX_HOME=~/q/lnk/../.kimi-code`) still reach it, as they did before.
- **Kimi Code gives way on a folder that is really another agent's.** While its current folder's real path is another agent's current folder, in either link direction, `setup`, `somnio install --all`, `skills install --all-agents`, an install picked for several agents, and `skills update` and `skills remove` without `--agent` skip Kimi Code and print a line naming the folder, and `uninstall --skills` leaves the folder to the other agent. A link whose target does not exist yet counts too. When Kimi Code's link points to another agent's missing folder, the folder is left to that agent, whose install creates it. When another agent's link points to a missing Kimi Code folder, that agent's install still fails (exit 70) as before, and Kimi Code is skipped instead of creating a folder the other agent reads. `--agent kimi` still works on a shared folder, with a warning. When Kimi Code's own link points to a folder that does not exist yet, `--agent kimi` warns and then fails (exit 70).
- **The refusal to install into a protected folder no longer blames a Claude Code account.** It now says "another profile's config", for Claude Code's protected folder too.
- **The report templates, `dora_metrics.py` and 22 `SKILL.md` and 16 agent files carry the 3.4.12 stamp.** `dart run tool/stamp_version.dart` rewrote the version stamp in each for the version bump; nothing else in those files changed.

## [3.4.11] - 2026-12-03

### Fixed

- **`uninstall --skills` no longer deletes your own skill folders from the current folder of Gemini CLI, Codex CLI, Augment Code, Cline, CodeBuddy and Qwen CLI.** Where the folder had no `.somnio-skills.json` manifest, the sweep by name removed a directory named like a Somnio skill or with the agent's `somnio` prefix whenever its `SKILL.md` frontmatter `name` matched the folder, so a hand-written `~/.gemini/skills/security-audit/` or `~/.codex/skills/somnio-team-style/` was lost. These agents had flat files in that folder until 3.2.12, long after the manifest arrived in 2.10.0, so the CLI's installer never wrote a directory there without recording it. The new `AgentConfig.hasPreManifestSkillDirs` marks the one agent whose skills were directories before the manifest, Claude Code, and the sweep removes directories only from its default `~/.claude/skills`; the flat files and `somnio_rules/` of old installs are still removed as before. The same now holds for `$CLAUDE_CONFIG_DIR/skills`, honoured only since 3.2.14, for a `somnio-` folder in `~/.cursor/commands`, and for any agent added later. A skill of yours in `~/.claude/skills` with a Somnio skill's name and no manifest is still removed, since an old install looks the same, and so is one with the `somnio-` prefix.
- **`uninstall --skills` reports more of the directories it keeps.** A directory kept in one of those folders under a skill's name or the agent's prefix (in `~/.cursor/commands`, the prefix only), or one with a skill's name in an old flat-markdown folder such as `~/.amp/skills`, where it was skipped silently, now gets a `Kept <path>` warning; skill folders in Aider's and Amazon Q's flat-file folders stay silent. A lost manifest, an interrupted first install or a skills.sh install in copy mode leaves the same thing as a skill of your own: the skills.sh cleanup never deletes those real folders, and outside `~/.claude/skills` this sweep no longer does either, so delete it by hand if Somnio wrote it.

### Changed

- **The report templates and `dora_metrics.py` carry the 3.4.11 stamp.** `dart run tool/stamp_version.dart` rewrote the `Generated by` row and `SOMNIO_VERSION` for the version bump; nothing else in those files changed.

## [3.4.10] - 2026-12-03

### Fixed

- **OpenCode skills were installed in an undocumented folder.** OpenCode documents `~/.config/opencode/skills` (its config folder under `$XDG_CONFIG_HOME`), `~/.claude/skills` and `~/.agents/skills` as its global skill folders, but the CLI wrote to `~/.opencode/skills`, which is not among the folders OpenCode documents. Global installs now go to `$XDG_CONFIG_HOME/opencode/skills` (default `~/.config/opencode/skills`), and update, remove, uninstall, status, agent detection and `somnio run` follow it; project installs stay in `.opencode/skills` through `projectInstallPath`. `~/.opencode/skills` is recorded as OpenCode's `legacyInstallPath`, so `skills update` moves the skills its manifest records into the new folder and deletes the old copies, and `skills remove` and `uninstall --skills` also delete what its manifest records. Where the folder has no manifest (installs from before 2.10.0), `uninstall --skills` also removes a file there, but only when it has a skill's exact name and the header Somnio writes for it. Anything in `~/.opencode` that Somnio did not install is left alone. Run `somnio skills update` once after upgrading. Skills a release before 2.10.0 wrote there have no manifest, so nothing moves them: `setup`, `skills install` and `skills update` list them for deletion by hand.
- **A legacy folder linked to the default `~/.claude` could pass for another agent's while `CLAUDE_CONFIG_DIR` was set.** `AgentInstaller.ownLegacyInstallDir` compared legacy folders against the other agents' current install folders only, and with `CLAUDE_CONFIG_DIR` set that is the relocated one. A legacy folder such as `~/.amp/skills` or `~/.copilot/agents` linked to `~/.claude/skills` then let `skills install`, `update` and `remove` move or delete the skills in the `~/.claude` they otherwise leave alone; OpenCode's new `~/.opencode/skills` legacy folder would have had the same hole. The check now also covers each agent's protected default folder.
- **`uninstall --skills`, `skills update`, `skills remove` and `skills install` no longer reach the protected `~/.claude/skills` through another agent's skills folder.** With `CLAUDE_CONFIG_DIR` set, the default `~/.claude/skills` is another account's live folder and these commands leave it alone, but only when a folder was that exact path. `uninstall` read every agent's legacy folder as is, so a `~/.amp/skills -> ~/.claude/skills` link (or OpenCode's `~/.opencode/skills`) deleted what the manifest there records or, with no manifest, the entries named like a Somnio skill; `update` and `remove` checked a current folder against that agent's own protected folder only, and `install` not at all, so a link from another agent's current folder (`~/.cline/skills -> ~/.claude/skills`) replaced or deleted that account's skills and manifest. One visible change: `skills install --project` run from `$HOME` with `CLAUDE_CONFIG_DIR` set used to write the default `~/.claude/skills` and now refuses (exit code 70). Those commands now skip, and `install` refuses to write to, a skills folder that is, holds or lies inside `~/.claude/skills` (`~/.opencode/skills -> ~/.claude/skills/shared` or `-> ~/.claude` included). Only the skills folder is covered: a link from another agent's folder to `~/.claude/commands`, `rules` or `agents` is not. The skills.sh cleanup is a separate command path and still removes skills.sh links in `~/.claude/skills`, as before.
- **`uninstall --skills` no longer deletes your own skill folders from an old folder in the flat-markdown layout.** Once `skills update` had moved the recorded skills out of an old folder such as `~/.amp/skills` and deleted its manifest, the sweep by name treated every directory there with a Somnio skill's name or a `somnio` prefix as an install and removed it. Those releases wrote flat files only, so the sweep now skips directories in that layout (the same holds for Amp, GitHub Copilot, Windsurf, Roo Code, Kilo Code, Aider and Amazon Q).
- **`setup`, `skills install` and `skills update` no longer overwrite your own skill folder in the folder a skill-directory agent moved to.** For an agent that moved its global folder (Amp, GitHub Copilot, Roo Code, Kilo Code, OpenCode), a directory of the new folder (`~/.copilot/skills`, `~/.config/opencode/skills`, ...) that no manifest records and that has a Somnio skill's name was pruned before the skill was written, by a migration and by a plain fresh install alike. It is now kept, with a warning, on every run, whether or not an old manifest records the skill; with an entry in the old manifest, the old copy and the entry stay, so once you move yours the next run finishes the move, and without one the next run installs the skill. Project installs, a skills.sh link (replaced as before) and a folder holding only the start of the files the new copy would write (a run killed part way, its last file possibly empty or cut off) are not held back. A folder with any other file counts as yours, and so does one that cannot be read as text: a file cut inside a multibyte character is kept with a warning, and a subfolder that cannot be listed is kept too. Amazon Q's flat prompts in its new folder are not covered.
- **A move whose old copy could not be deleted is finished by the next `skills update`.** The old manifest's entry was dropped before the old copy was deleted, so a delete that failed (a read-only subfolder) left the old copy behind with no record, and nothing moved it or removed it. The entry now goes only after every delete succeeded.

### Changed

- **The report templates and `dora_metrics.py` carry the 3.4.10 stamp.** `dart run tool/stamp_version.dart` rewrote the `Generated by` row and `SOMNIO_VERSION` for the version bump; nothing else in those files changed.

## [3.4.9] - 2026-12-01

### Added

- **A report missing a section of last week's is not green.** Caliber's security audit of 2026-11-16 lost a section between skill versions and stopped reporting what it covered, which read as a fixed problem. `report_check.py --previous DIR` compares a report's `## ` headings, without the leading `N.` the security audit renumbers by score, with the newest earlier report of the same key and type: a missing one fails until the report carries the note line the check prints, and then passes with `WARN`; the Slack message marks the file ⚠️ (CLOS-419).
- **Gitleaks and Trivy at the version CI pins.** Gitleaks 8.28.0 on a shallow clone gave Caliber 64 false positives. `weekly-audit-checks/scripts/install_tools.py` reads `<TOOL>_VERSION` and `<TOOL>_SHA256` from the CI file the config's `tools` names, downloads the linux x64 asset CI downloads, checks the sha256 before extracting and puts the binary first on `PATH`. The routine unshallows its checkout first; a tool whose install failed, or Gitleaks on a shallow checkout, does not run at all, and the security report says so in a `> ⚠️` note.
- **`.claude/weekly-audit.json` takes `ai_tools_ref`, `tools` and `services`.** `ai_tools_ref` pins the somnio-ai-tools commit both routines load, so a merge here changes no routine until the repository moves its pin; without it they load `main` and say "unpinned". `services` lists what the health audits' tests need (`name`, `run`, `env`); one that does not start in 10 minutes puts a note on every health report, since its coverage is understated. All optional, still `version: 1`.
- **Health audits are skipped when nothing changed.** Every report now starts with `> Run: <repo> @ <sha> · somnio-ai-tools @ <sha> · config <hash>`. `report_check.py --unchanged` skips a health audit only when its previous report was made from today's repository SHA, pin and config with no warning, so a config change runs it even when `base_branch` is not the default branch; the security audit and DORA always run. The check computes the `> Run:` line with `git` and fails a report that does not carry exactly that line, so a SHA copied by hand cannot freeze an audit. The CI files the tool hashes come from are read on the default branch, like the config and the pin.
- **A scanner that cannot run fails instead of reading clean.** `install_tools.py` fails every tool off Linux x86_64, where CI's asset does not execute, and keeps a binary only when its version command prints the pinned version. `services[].env` names are upper-case and never `PATH`, `LD_*`, `DYLD_*` or a shell variable such as `BASH_ENV`; a service's `run` reaches `bash -c` as one argument, so a quote in it needs no escaping; the prompt checks the pin is `main` or a full SHA before fetching it, after `--`.

### Changed

- **The Weekly checks prompt loads the pinned commit.** The stub reads `ai_tools_ref` from the default branch and fetches that commit with `--depth 1`; a commit that cannot be fetched stops the run, never falling back to `main`. The Slack message names the pin, `main`'s SHA and each tool's version. Routines switch to it by hand.
- **The report templates and `dora_metrics.py` carry the 3.4.9 stamp.** `dart run tool/stamp_version.dart` rewrote the `Generated by` row and `SOMNIO_VERSION`; nothing else in those files changed.

## [3.4.8] - 2026-12-01

### Added

- **`dependabot-review`, a verdict on every open Dependabot pull request.** Dependabot's pull requests got no systematic review: one stayed open for three weeks with eleven red checks and no comment, and a major merged with red checks broke a base branch (CLOS-335). The skill leaves one issue comment per pull request with a verdict, `ready to merge`, `needs work` or `block`, and its reason: CI on the head SHA and, for a major, its breaking changes against the repository's usages, peers and module format. `scripts/dependabot_review.py pending` lists the pull requests with no final verdict from the running account for their current head, with the updates parsed from their bodies (a `0.x` minor and a version that is not one count as majors); `comment` renders the body and exits 2 when it would ping someone or carry an `@dependabot` command. The comment is edited, not duplicated, when Dependabot rebases. It never merges, approves, closes, labels or pushes (CLOS-417).
- **`weekly-audit-triage` turns a failed scheduled scan into findings.** A repository's config can list `scheduled_scans`, workflow files in `.github/workflows/` (default none). `scripts/scheduled_scans.py` reads their scheduled runs on the base branch of the last 7 days and picks, for each step, the latest run that ran it, so an image scan that failed on Thursday is not hidden by a Friday run that skipped it, and a failure a later run cleared is not reported. A failing step's log becomes package findings with the security audit's fingerprint, or one step-level finding when the log names none; they go through the same dedup as the reports (CLOS-417).
- **A `needs work` that can clear itself is not final.** A failed check and release notes or peers that could not be read leave the verdict not final, so the next run reviews the same head and edits its comment: a flaky check re-run green no longer keeps "needs work" until Dependabot pushes. `comment` also decodes HTML entities before the `@` checks (`&amp;#64;dependabot` is refused) and refuses a `<!--` that would hide the rest of the comment (CLOS-417).
- **The scheduled-scan reading misses less.** Two steps of a job with the same name are told apart by their number, a listing that returns its 100-run limit says it may be truncated, and a workflow listed twice in `scheduled_scans` is a config error (CLOS-417).

### Changed

- **The report templates and `dora_metrics.py` carry the 3.4.8 stamp.** `dart run tool/stamp_version.dart` rewrote the `Generated by` row and `SOMNIO_VERSION`; nothing else in those files changed.

## [3.4.7] - 2026-12-01

### Added

- **`weekly-audit-ledger` skill.** The audit cycle stops at people, and only the Monday weekly-fixes summary mentioned it, once a week (CLOS-416). The skill builds an "Audit pending" section for the daily TL watch message, one block per Jira project: tickets labelled `audit-auto-fixable` that wait for `audit-approved`, fixer pull requests nobody has reviewed for more than 3 days, and audit tickets whose finding the last 2 runs did not see. It only reads (Jira searches, `gh api`, `gh pr list`) into one folder, and `scripts/audit_ledger.py` prints the section from those files with no network; a missing or unreadable file is listed under "Could not see", never guessed. Summaries are cut to 80 characters and lose `<` and `>`, so ticket text cannot carry Slack link or mention syntax. `SKILL.md` holds the block the TL adds to TL watch. A reviewer counts as a bot only by the `[bot]` suffix or an exact login in the script's `BOTS`, so a person whose login ends in "bot" still counts. In a Jira project two repositories share, the "not seen" list is left out and named under "Could not see": run labels and comments do not say which repository a run belongs to.
- **What `weekly-audit-ledger` cannot know, it says.** The run trail does not name the report a ticket came from, so the third list is titled "possibly gone, check the reports" instead of "can be closed". An issue without a status, and a pull-request list that hit `--limit 200`, are named under "Could not see" instead of counted as open or silently cut; a `"` in a summary becomes `'`. `SKILL.md` now says exactly what to write per Jira issue (its key and the six fields the script reads, comments as plain text), falls back to `getJiraIssue` when `listJiraIssueComments` is missing, reads the config with the raw media type so a 404 fails visibly, and clones into `${TMPDIR:-/tmp}` in the TL watch block.

### Changed

- **The report templates and `dora_metrics.py` carry the 3.4.7 stamp.** `dart run tool/stamp_version.dart` rewrote the `Generated by` row and `SOMNIO_VERSION`; nothing else in those files changed.

## [3.4.6] - 2026-12-01

### Added

- **`weekly-audit-checks`, one procedure for every Weekly checks routine.** Each "Weekly checks — <repo>" routine carried its own prompt of about 8,000 characters, with the Drive folder and Slack channel written in, and the prompts had diverged. A routine's prompt is now a stub that names the repository and follows `skills/weekly-audit-checks/SKILL.md` from a shallow clone of `main`: read the config, run its audits on the base branch, check every report, upload the ones that pass without overwriting, and post one Slack message. A `DRY RUN` first line uploads and posts nothing (CLOS-413). It is not an installable skill: only routines run it.
- **`weekly-audit-triage/scripts/report_check.py` checks a report before it is uploaded.** The Tech Metrics spreadsheet rejected reports for format details nobody checked: a type it does not read (`nextjs-health-audit`), an old repository key, the backticked DORA heading, a DORA window other than the configured one. The script checks the name `<date>-<key>-<type>.md` against the run's date, the config's keys and a closed list of accepted types, and a DORA report's `## <owner>/<name>` heading and `Measurement window` row; a report that fails is not uploaded and the Slack message names it with its reasons.
- **`.claude/weekly-audit.json` takes `slack_channel`, `audits` and `dora`.** They are optional and still `version: 1`, so the configs the triage and the fixer read validate as before. `audits` lists the audits the routine runs (`skill`, `path`, `report_name`), and `dora` is the repository's only DORA config (`window_days`, `prod_branch`, and the optional per-repo keys of `projects.json`). `repo_config.py` checks them; the schema is in `references/repo-config.md`.
- **`flutter-health-audit` is an accepted report type.** Caliber's Weekly checks routine writes a Flutter health report every Monday, and `repo_config.py` rejected `"audits": [{"skill": "flutter-health-audit"}]` while `report_check.py` failed the report. It is one more entry in `ACCEPTED_TYPES`.

### Changed

- **`dora-metrics` writes each repository's heading as `## <owner>/<name>`.** The heading was `` ## `owner/name` (type) — deploy_source: … ``, and the Tech Metrics spreadsheet, which matches a report to its repository by that line, rejected it. Type, deploy source and provider (when it is not GitHub) now go on the line below, and an unmeasured repository says `Not measured.` there (CLOS-413). The JSON output is unchanged.
- **The report templates and `dora_metrics.py` carry the 3.4.6 stamp.** `dart run tool/stamp_version.dart` rewrote the `Generated by` row and `SOMNIO_VERSION`; nothing else in those files changed.
## [3.4.5] - 2026-11-27

### Added

- **`weekly-audit-fixer` checks its limits with a script, `scripts/fixer_gates.py`.** The limits were prose the model had to remember (about 400 lines, at most 2 apps, no excluded path), and the weekly-fixes routine runs the fixer unattended (CLOS-415). The script runs on the committed ticket branch and exits 1 on a dirty tree, an empty diff against the merge base with `origin/<base_branch>`, more than 400 changed lines (added + deleted, lockfiles too; a binary file fails), more than 2 of the config's `apps`, a path in the config's `excluded_paths` or a built-in (`infra/`, `deploy/` and `migrations/` at any depth, `.github/workflows/`, `.env*`, `*.pem`, `*.key`, `.claude/weekly-audit.json`, `.claude/ship-gate.json` and `.claude/agents/`, and what defines the checks: `.husky/`, `.claude/skills/`, `.claude/hooks/` and the test, lint and coverage configs), a change to a `package.json`'s `scripts` (a dependency bump passes), or a receipt of the base branch's `.claude/ship-gate.json` with no `verify` command. Then it runs the `verify` commands itself, stops at the first failure with its last 40 lines (secret-looking assignments redacted), and fails a command that rewrote tracked files. Exit 2 means it could not run; both stop the ticket. Standard library only; the registry entry now ships `skills/weekly-audit-fixer/scripts`.
- **The fixer reviews before it pushes.** The session sends the commit the script passed to the repository's own `code-reviewer` agent, at most twice, and pushes only that commit (`git push origin <sha>:refs/heads/<branch>`). A failed gate or a second `CHANGES_REQUESTED` labels the ticket `audit-needs-human` with the script's output or the findings. A repository whose base branch has no `.claude/agents/code-reviewer.md` gets no pull request.

### Changed

- **The fixer's apps limit is 2, as the triage writes it.** Its text said a third of the config's apps, which with three apps stopped a fix that touched two.
- **The ticket's subagent never pushes.** It creates its worktree in `$TMPDIR`, commits and runs the script; the session reviews, pushes and opens the pull request.
- **The report templates and `dora_metrics.py` carry the 3.4.5 stamp.** `dart run tool/stamp_version.dart` rewrote the `Generated by` row and `SOMNIO_VERSION`; nothing else in those files changed.

## [3.4.1] - 2026-11-26

### Fixed

- **`weekly-audit-triage` gives the same dependency advisory the same fingerprint every week.** Two dry runs of Closebook's routine on the same reports gave `next`, `@hono/node-server`, `glob` and `minimatch` different fingerprints. The run writes each finding's `rule` and `title` itself, and a version, an advisory count or a reworded title was enough to change the hash (CLOS-414). With different fingerprints, the `audit-fp-` labels stop matching and the dedupe can open a second ticket for a finding that already has one. A dependency advisory now carries `package`, and `scripts/fingerprint.py` keys it by `source|dependency|package` alone. Findings without `package` keep the original key, so every value pinned in the tests stays the same. The skill now says how to fill the inputs: one finding per package, and every other `rule` and `title` copied as the report prints them.

### Changed

- **The report templates and `dora_metrics.py` carry the 3.4.1 stamp.** `dart run tool/stamp_version.dart` rewrote the `Generated by` row and `SOMNIO_VERSION`; nothing else in those files changed.

## [3.4.0] - 2026-11-23

### Added

- **`weekly-audit-triage` and `weekly-audit-fixer` skills.** They lived only in closebook-finance-platform's `.claude/skills/`, so a routine on any other repository could not load them (CLOS-412). The triage turns the Monday audit reports into Jira tasks without duplicating earlier runs: one task per project per run, a child ticket for each finding small enough to fix automatically, and a fingerprint label per finding (`scripts/fingerprint.py`, moved unchanged so existing labels still match). The fixer opens one pull request per ticket labelled `audit-auto-fixable` and `audit-approved`, and never merges or changes a ticket's status.
- **Per-repository config, `.claude/weekly-audit.json`.** The tables of repositories, Jira projects, base branches and verification commands that were written in the skill text now live in each repository's own file, so adding a repository is adding that file to it. The file is read from the repository's default branch, never from a branch the fixer opened, because the fixer runs its `verify` commands. `scripts/repo_config.py` validates it, applies the defaults and names every bad or unknown field; the schema is `skills/weekly-audit-triage/references/repo-config.md`.

### Changed

- **The fixer works where the repository's ship tooling is not installed.** It runs every `verify` command of the config; when the repository's `ship_skill` records receipts and its tooling is installed it records them, and otherwise it puts each command's exit status in the pull request body.
- **The report templates and `dora_metrics.py` carry the 3.4.0 stamp.** `dart run tool/stamp_version.dart` rewrote the `Generated by` row and `SOMNIO_VERSION` for the version bump; nothing else in those files changed.

## [3.3.3] - 2026-11-23

### Fixed

- **`dora-metrics` no longer fails on a paginated GitHub listing from a Claude Code cloud routine.** `gh_paginate` followed the URL of GitHub's `rel="next"` Link header, which GitHub writes in the numeric-ID form (`/repositories/{id}/...`); the GitHub proxy of the cloud environments rejects that form with a 403, so any listing past its first page (for example a PR with more than 100 commits) stopped the run. Every page is now requested on the original `repos/{owner}/{repo}/...` URL with the next link's query string, kept as a list so repeated and blank parameters survive. GitLab, Bitbucket and Azure DevOps paginate on their own and are unaffected.

### Changed

- **The report templates and `dora_metrics.py` carry the 3.3.3 stamp.** `dart run tool/stamp_version.dart` rewrote the `Generated by` row and `SOMNIO_VERSION` for the version bump; nothing else in those files changed.

## [3.3.2] - 2026-11-02

### Fixed

- **Roo Code and Kilo Code no longer get every Somnio skill in their always-loaded rules.** Releases before 3.3.2 wrote each skill as a flat markdown file into `~/.roo/rules` and `~/.kilocode/rules`. Roo Code adds every file under `~/.roo/rules` to the system prompt of every request, `.somnio-skills.json` included, and Kilo Code adds every `.md` in `~/.kilocode/rules`: with all skills installed that was 26 files, about 2 MB (roughly 500k tokens) per agent. Both now get `<name>/SKILL.md` directories in `~/.roo/skills` and `~/.kilocode/skills` (project: `.roo/skills`, `.kilocode/skills`), which they load on demand; only each skill's name and description stays in the prompt.
- **The old rules folders are migrated and cleaned** through the `legacyInstallPath` / `legacyInstallFormat` fields used for Windsurf, Amp and Copilot in 3.2.17. `somnio skills update` moves the skills the old manifest records to the new folders and deletes the old files and manifest; `skills remove` and `uninstall --skills` clean the old folders too. The user's own rules in those folders are kept: once the old manifest is gone, `uninstall --skills` removes a file there only when it has a skill's exact name and opens with the header Somnio writes for that skill (its display name as a `# ` title, then a `> ` description), so a rule named `somnio-*.md` or a hand-written `security_audit.md` stays. Skills a release before 2.10.0 wrote there have no manifest, so nothing moves them: `setup`, `skills install` and `skills update` list them for deletion by hand.

## [3.3.1] - 2026-11-02

### Added

- **`architecture-audit` skill (`aa`).** Audits an application codebase against a written standard shipped with the skill, the Modular Application Architecture Standard (`references/architecture-standard.md`): module roles (composition root, contract, feature, shared-common, shared-domain, global service, foundation), an allowed-dependency matrix, rules R1-R10, anti-patterns AP1-AP5, metrics M1-M11 with their thresholds, a remediation order and stack notes. The audit is proportionate: it first measures the codebase's profile from handwritten lines, feature count and peak monthly contributors (Compact, Standard or Large), expects only the structure that profile calls for, and flags modularisation a codebase does not need (AP5). Drivers such as code shared by several apps or several owning teams call for physical boundaries at any size, and the operator can override the profile with a reason. Five steps (module map, dependency graph, composition, control, scoring) feed a 10-section report with a JSON export and score history; four contours of 25 points each, where checks the profile does not call for leave the denominator, rule classes are required only where the module graph can break them, a codebase whose required rules no tool enforces is capped at Partially modular, and Governed modular needs every required class enforced. Production code only: tests are not audited. Inventory, profile and graph metrics come from a fixed, standard-library Python script for Dart/Flutter, TypeScript/JavaScript and Python import graphs (other stacks take a hand-written edge list); it ships inside `references/graph-metrics-script.md`, is cut out by marker lines, checks its own digest, and has its own test suite in `skills/architecture-audit/tests/`. Runs through `somnio run aa` and in session through an orchestrator with three analysis agents.

### Changed

- **The report templates and `dora_metrics.py` carry the 3.3.1 stamp.** `dart run tool/stamp_version.dart` rewrote the `Generated by` row and `SOMNIO_VERSION` for the version bump; nothing else in those files changed.

## [3.3.0] - 2026-11-02

### Added

- **Next.js audit package: `nextjs-health-audit` (`nxh`), `nextjs-best-practices` (`nxp`) and `nextjs-security-audit` (`nxs`).** Runnable with `somnio run` and installable with `somnio skills install`; the runner checks that `package.json` depends on `next`.
  - **No vulnerable version lives in the skills.** The installed `next`, `react`, `react-dom`, `react-server-dom-*` and every dependency are resolved from the lockfile and checked at run time against OSV, the GitHub Advisory Database, the `vercel/next.js` security advisories and endoflife.date (`references/live-vulnerability-sources.md`). When no source answers, the report says "Unknown — could not verify" instead of "no vulnerabilities".
  - **`nextjs-security-audit`** scores five areas: Sensitive File & Env Protection, Secret Detection, Framework & Dependency Security, Supply Chain Integrity and Next.js App Security. It checks package-manager hardening (pnpm recommended: `packageManager` + Corepack, frozen lockfile in CI, `minimumReleaseAge`, `blockExoticSubdeps`, `allowBuilds`), `NEXT_PUBLIC_` secret exposure, authorization done only in middleware/proxy, Server Actions and Route Handlers without authorization or validation, open redirects, SSRF, image optimizer config and security headers. An npm or yarn repo gets a finding and a migration recipe; the audit never changes the repo.
  - **`nextjs-health-audit`** uses the unified health-audit report (weight family B, with Performance), installs with pnpm first, and adds a dependency-security step that feeds Tech Stack.
  - **`nextjs-best-practices`** reviews App Router architecture, Server & Client Components, Data Fetching & Caching, Server Actions & Route Handlers, Rendering Performance, Testing Quality and TypeScript Standards against the docs of the installed version (`node_modules/next/dist/docs/` or `.next-docs/`), and points to the official Next.js agent skills (`npx skills add vercel/next.js`).
- **The React and Security audits run the Next.js version on a Next.js project.** `somnio run rh`, `rp` and `sa` switch to `nxh`, `nxp` and `nxs` when `package.json` depends on `next` (`next-auth` or `@next/*` alone do not count), and say so; a health audit's security follow-up does the same. `--no-nextjs` keeps the requested audit. In a session, `react-health-audit`, `react-best-practices` and `security-audit` check `package.json` first and hand off to the Next.js skill. When the Next.js skill was never installed, the run names the `somnio skills install` command, since `somnio skills update` only refreshes installed skills.
- **`nextjs` agent-rules stack** (`somnio rules install`): App Router, Server Components, Server Actions, data fetching and caching, security, performance and testing.

### Changed

- **The report templates carry the 3.3.0 stamp.** `dart run tool/stamp_version.dart` rewrote the `Generated by` row.

## [3.2.17] - 2026-10-19

### Fixed

- **Windsurf, Amp, GitHub Copilot and Amazon Q got skills in folders they never read.** The CLI now installs into the folder each agent documents:
  - **Windsurf:** `~/.codeium/windsurf/skills/<name>/SKILL.md` (project: `.windsurf/skills/`), instead of flat files in `~/.windsurf/workflows`. They are skills rather than global workflows, which Windsurf caps at 12,000 characters.
  - **Amp:** `~/.config/amp/skills/<name>/SKILL.md`, instead of flat files in `~/.amp/skills` plus `~/.amp/somnio_rules/`. The shared `~/.config/agents/skills` and `~/.agents/skills` are left to skills.sh and the other agents that read them. Both project folders Amp reads (`.agents/skills`, `.claude/skills`) are shared too, so a project install now goes global.
  - **GitHub Copilot:** `~/.copilot/skills/<name>/SKILL.md` (project: `.github/skills/`), instead of `~/.copilot/agents/<name>.md`, which Copilot loads as custom agents and which lacked their required `description` frontmatter.
  - **Amazon Q:** global prompts go to `~/.aws/amazonq/prompts` instead of `~/.amazonq/prompts`. Project prompts stay in `.amazonq/prompts`, which the Q CLI reads.
- **The old folders are migrated and cleaned**, through the `legacyInstallPath` added for Antigravity in 3.2.15. `somnio skills update` moves the skills recorded there to the new folders, and warns about Amp skills left in a project's `.amp/skills`. `skills remove` deletes what the old folders' manifests record, in both scopes. `uninstall --skills` also deletes Somnio-named files there that predate the manifest. New `AgentConfig.projectInstallPath` and `globalOnly` describe agents whose project folder is not their global one re-anchored at the project root, or that have none.
- **`uninstall --skills` no longer sweeps the new folder of an agent that moved, by name.** No release wrote there before the manifest existed, so only manifest-recorded installs are removed from it. User-written prompts in Amazon Q's library, and user skills in `~/.gemini/config/skills` or `~/.copilot/skills` that share a Somnio name or prefix, are kept.
- **Migration, removal and agent detection skip a legacy folder that is really another agent's install.** When the old folder's real path, or its old rules folder's (`~/.amp/somnio_rules`), equals, holds or lies inside another agent's current skills or rules folder (global, or in the current project) or the agent's own global one, through a symlink either way (`~/.amp -> ~/.claude`, `~/.claude -> ~/.amp`, a project's `.amp -> ~/.config/amp`), its manifest is that install's: `skills remove --agent amp` would otherwise list and delete Claude Code's skills as Amp's. `skills update` no longer warns about such a folder in a project either. `uninstall --skills` still reads every legacy folder, since it removes every agent's Somnio skills anyway, and resolves the `rules` entries of a manifest shared that way against the rules folder of every agent that may have written them: with a project's `.amp/skills -> .aider/skills`, Aider's `.aider/somnio_rules/<skill>` was otherwise left behind. Entries no agent with a rules folder could have written are skipped rather than resolved against a skills folder. Agent detection does not count Amp as installed just because `~/.amp -> ~/.claude` holds Claude Code's skills. A legacy folder linked anywhere else, such as a dotfiles repo (`~/.amazonq -> ~/dotfiles/amazonq`), is still migrated and removed. Amazon Q's project `.amazonq/prompts`, its current folder as well as its old one, is always read.

## [3.2.16] - 2026-10-19

### Added

- **`dora-metrics` skill: Azure DevOps provider and a `merge` deploy marker.** Repos on Azure DevOps are declared as `provider: "azure"` with the `organization/project/repository` identifier and authenticate with `AZURE_DEVOPS_PAT` (or a logged-in `az` CLI); completed pull requests into `prod_branch` and their commits feed Deployment Frequency and Lead Time like on the other providers, and tags (annotated or lightweight) work as markers. Azure DevOps has no Releases API, so its repos default to `deploy_source: "tag"` and reject `"release"`, and like Bitbucket it is cloud-only (`api_base` is rejected). A 203 sign-in page is read as a 401 and a UTF-8 BOM in a response is tolerated. A new `deploy_source: "merge"` — valid on every provider — counts each PR/MR merged into `prod_branch` inside the window as one deploy, dated by its merge, with lead time from the PR's first commit to that merge: the marker for integration branches that deploy themselves on every merge and publish neither releases nor tags (the report says it measures integration/CD cadence, not production releases). A zero in that mode is reported as the new `no_merged_prs_in_window` note. Both plug into the existing provider dispatch (`_provider_api`), next to the GitHub, GitLab and Bitbucket implementations.

### Changed

- **The report templates and `dora_metrics.py` carry the 3.2.16 stamp.** `dart run tool/stamp_version.dart` rewrote the `Generated by` row and `SOMNIO_VERSION` for the version bump; nothing else in those files changed.

## [3.2.15] - 2026-10-19

### Changed

- **Antigravity gets skills instead of workflows.** Antigravity IDE workflows stop working on 2026-10-19, so the CLI no longer writes `~/.gemini/antigravity/global_workflows/somnio_<name>.md` plus `~/.gemini/antigravity/somnio_rules/`. Antigravity now uses the `skillDir` format, like Claude Code: one `<name>/` directory per skill with `SKILL.md`, `references/`, `assets/` and `agents/`, in its global skills folder `~/.gemini/config/skills`. Its references are plain markdown, so the YAML `.yaml` rule extension and the "prompt field" read instruction are gone.

### Fixed

- **Upgrading moves the old Antigravity workflows out.** New `AgentConfig.legacyInstallPath` records an install directory an agent moved away from. `skills update` also reads the manifest there (`~/.gemini/antigravity/.somnio-skills.json`) and reinstalls those skills into `~/.gemini/config/skills`; every reinstall (`setup`, `skills install`, `skills update`) then deletes the workflow and rule files that manifest recorded for the skill, drops its entry, and removes `somnio_rules/` once only empty directories are left in it. Other workflows in `global_workflows/`, and the folder itself, are never touched; workflows installed before the manifest existed are left for `uninstall --skills`. `skills remove` and `uninstall --skills` also clear what the legacy manifest records, in both scopes, and `uninstall --skills` still removes unrecorded `somnio_` workflows and `somnio_rules/`. Agent detection still recognises Antigravity by a populated `~/.gemini/antigravity`.

## [3.2.14] - 2026-10-19

### Fixed

- **Claude Code installs ignored `CLAUDE_CONFIG_DIR`.** With `CLAUDE_CONFIG_DIR` set, Claude Code reads its settings and user skills from that directory only, but the CLI always wrote to `~/.claude`, so the installed skills and the work-log hook never loaded and `somnio attribution` changed a settings file Claude Code did not read. Skills now install to `$CLAUDE_CONFIG_DIR/skills` (default `~/.claude/skills`), and update, remove, uninstall, status, agent detection and `somnio run` follow it, as they already do for `CODEX_HOME`; the project scope still uses `.claude/skills`. `somnio hooks` writes the script to `$CLAUDE_CONFIG_DIR/hooks/` and registers it in `$CLAUDE_CONFIG_DIR/settings.json` by its absolute path, and `somnio attribution` (and the prompt in `somnio setup`) reads and writes `$CLAUDE_CONFIG_DIR/settings.json`. Skills an earlier release put in `~/.claude/skills` stay there, so run `somnio skills install` (or `somnio setup`) once with the variable set. Unlike with `CODEX_HOME`, remove, update and uninstall do not touch `~/.claude` while the variable is set, because it is often another Claude Code account, not even when run from the home directory, where the project scope is that folder. Run them without the variable to clean it.

## [3.2.13] - 2026-10-16

### Added

- **Every audit can upload its report to the project's Google Drive folder.** `somnio run <audit> --upload` uploads the report through the Google Drive MCP after the format enforcement, following the sharing rules: the `.md` exactly as written, same file name, flat in the project folder, never converted to Google Docs. The folder comes from `--drive-folder` (link or ID), the folder saved for the project in `~/.somnio-reports-prefs.json`, or a prompt, and is resolved before any step runs. Only the upload step may call the Drive MCP tools, and the CLI checks its result against the local report (name, `text/markdown` type, folder and exact byte size); a file with the same name is only replaced after you confirm. `--upload` needs Claude Code with the Google Drive connector, and a failed upload makes `somnio run` exit non-zero.
- **The audit skills offer the same upload in session.** All 18 audit skills ship `references/drive-upload.md` and a "Drive Upload (optional)" section, so `/flutter-health-audit upload` or "and upload it to Drive" uploads the report from the main session once the audit finishes. The instructions live once in `shared/references/drive-upload.md`, and a test fails when a skill's copy drifts.

## [3.2.12] - 2026-10-16

### Fixed

- **Codex and six other agents never loaded the installed skills.** Codex, Gemini CLI, Augment Code, OpenCode, Cline, CodeBuddy and Qwen CLI only load skills as `<name>/SKILL.md` directories with `name`/`description` frontmatter, but the CLI wrote flat `<name>.md` files with no frontmatter into their skill folders, plus the references under a separate `somnio_rules/` directory. They now use the `skillDir` format, like Claude Code: one `<name>/` directory per skill with `SKILL.md`, `references/`, `assets/` and `agents/`. The Codex install honours `CODEX_HOME` (`$CODEX_HOME/skills`, default `~/.codex/skills`), and so do update, remove, uninstall, status and agent detection. `somnio run` now reads the references from the skill directory for these agents, so run `somnio skills update` once after upgrading.
- **Upgrading replaces the old layout.** When a reinstall (`somnio setup`, `skills install`, `skills update`) no longer writes a path the manifest recorded for a skill, that path is deleted, so the flat `.md` file and `somnio_rules/<skill>/` go, and the emptied `somnio_rules/` is removed. Only recorded paths strictly inside their root are deleted, never through a symlinked directory and never one overlapping a path the reinstall just wrote. Installs made before the manifest existed are not pruned this way. `skills remove` resolves old `rules` entries against `somnio_rules/` and removes it once empty. `uninstall --skills` also removes unrecorded flat files and the whole `somnio_rules/`. With `CODEX_HOME` pointing elsewhere, remove and uninstall also clean the old `~/.codex/skills` install.
- **A manifest path outside its install root is ignored.** `.somnio-skills.json` entries that are empty, absolute, or contain `.`/`..` segments are dropped when the manifest is read, and install, update, remove and uninstall skip any recorded path that passes through a symlinked directory, so a hand-edited or committed manifest cannot make them delete anything outside the agent's folders.

## [3.2.11] - 2026-10-16

### Fixed

- **`soc2-audit` and `iso27001-audit` had a `description` over the Agent Skills limit.** The Agent Skills specification caps a `SKILL.md` frontmatter `description` at 1024 characters. Codex rejects a longer one, as do claude.ai uploads and the Skills API; Claude Code only truncates its skill listing (at 1,536 characters). `soc2-audit` was 1197 characters and `iso27001-audit` 1027, so installs that copy `SKILL.md` as it is (skills.sh, and the `plugins/development/skills` symlink to `skills/`) shipped descriptions those agents refuse. Both are now shorter (1012 and 929) and keep their "Use when" and "Triggers on" clauses. A new test, `skill_frontmatter_test.dart`, loads each `skills/*/SKILL.md` through `ContentLoader.loadPlanFrontmatter` and fails `dart test` unless `name` is 1-64 lowercase letters, digits and single hyphens (no leading or trailing hyphen) and matches its directory, `description` is present and at most 1024 characters, and `compatibility`, when set, is 1-500 characters.

### Changed

- **The report templates and `dora_metrics.py` carry the 3.2.11 stamp.** `dart run tool/stamp_version.dart` rewrote the `Generated by` row and `SOMNIO_VERSION` for the version bump; nothing else in those files changed.

## [3.2.10] - 2026-10-16

### Added

- **`somnio attribution off|on|status`.** Claude Code adds a `Co-Authored-By` trailer to commits and a "🤖 Generated with Claude Code" footer to pull requests by default. `somnio attribution off` sets `"attribution": {"commit": "", "pr": ""}` in `~/.claude/settings.json`, keeping every other key; `on` removes the key to restore the default, and `status` reports the current state. A settings file that is not valid JSON is reported and left untouched.
- **`somnio setup` offers to turn off Claude Code attribution.** When Claude Code is a detected agent and its attribution is not already off, setup asks after installing skills. `--force` and non-interactive runs never change it and print the command instead.

## [3.2.9] - 2026-10-16

### Added

- **`git-pr-format` skill.** Generates pull request titles (Conventional Commits) and descriptions, filling in the repository's PR template when there is one. It never adds AI attribution: no "🤖 Generated with Claude Code" footer, no `Co-Authored-By` lines, and it removes them when updating an existing PR. `/ship` now follows it when it creates or updates the PR.

## [3.2.8] - 2026-10-09

### Added

- **`somnio skills update` lists the skills it updated.** After the per-location lines it prints `Updated skills (N):` with the unique skill names refreshed across all locations, sorted, and a `Failed skills:` list naming each failure with its agent and scope. `--verbose` also lists each location's skills under its `Location:` line.

### Fixed

- **Installing skills from a local checkout no longer fails on Python bytecode caches.** After running the dora-metrics tests, `scripts/__pycache__/*.pyc` exists, and the installer read those binary files as UTF-8 text and failed. Skill installs and updates now skip `__pycache__/`, `*.pyc` and `*.pyo`.
- **Installing skills no longer fails on a stray macOS `.DS_Store`.** A binary `.DS_Store` inside a bundled skill folder broke installs the same way; the same filter now skips it.

## [3.2.7] - 2026-10-09

### Added

- **`somnio update` reports the version it installed.** The success line now reads `CLI updated to vX.Y.Z`, taken from the `Activated somnio X.Y.Z` line that `dart pub global activate` prints, since the running binary still holds the old version. It falls back to `CLI updated` when that line is missing.

### Removed

- **The CLI banner no longer shows a random quote, and the `somnio quote` command is gone.** The banner now prints only the logo and the version line.

## [3.2.6] - 2026-10-09

### Added

- **`somnio run` refuses to start when the installed skills are stale.** It loads the plan from the CLI's own checkout but reads references and the template from the agent's install, so an upgraded binary could run old skill files and stamp the report with the new version. Before pre-flight it now reads the `Generated by` stamp from the installed template and aborts when it differs from the CLI version, or when the template has no stamp, a placeholder or is missing, with a message that points to `somnio skills update`. `somnio status` shows the CLI version and each installed skill's template stamp, marking mismatches. The `verifyInstallation` hint now says `somnio skills update` instead of `somnio update`.
- **DORA reports carry the same `## Report Metadata` table as the audits.** Every saved per-repo file, the no-repositories file and the stdout summary end with `Generated by`, `Skill`, `Date` and `Measurement window`; the JSON gains `skill` and `generator_version` next to `generated_at`. The chat reply ends with the same fixed table. Metric bullets and repo headings are byte-identical to before.

### Changed

- **The docs make the Somnio CLI the only recommended install path and explain how to share reports.** skills.sh is no longer offered as an install channel; the docs only cover removing a legacy skills.sh install. A new "Sharing reports" section in `docs/cli.md` says to upload the `.md` unchanged with its file name, one file per repo and report type, flat, never converted or with its Report Metadata edited. "Google Docs-ready" is now "shareable Markdown" everywhere, the DORA docs recommend `--out-dir reports`, and the stale security-audit JSON export claim is gone.

### Fixed

- **`dora-metrics` now really measures GitLab and Bitbucket repos.** 3.2.3 documented and tested multi-provider support, but `scripts/dora_metrics.py` was never updated, so only GitHub worked and 65 of 169 tests failed. The script now ships the GitLab REST v4 and Bitbucket Cloud 2.0 code behind a single provider dispatch: one run can mix providers, a provider without credentials stubs only its own repos, preflight classifies 401/404/429/unexpected statuses per provider, and a PR/MR whose commits cannot be read (deleted fork or source branch) is excluded on its own instead of blocking the repo. Unexpected statuses are reported as `api_error` on every provider (GitHub used `github_api_error`).
- **The dora-metrics docs no longer contradict the script.** The README said all data came from the GitHub API; it now covers GitHub, GitLab and Bitbucket Cloud, with each provider's credentials, config fields and flags as the script reads them. GitLab tags are documented as dated by their own `created_at` when present (the commit date otherwise), the claim that Bitbucket sends `Retry-After` on a 429 is gone, and the known precision gaps now cover Bitbucket PRs whose source branch or fork was deleted, which are excluded from Lead Time.
- **Every report states the real CLI version.** Only `somnio run` wrote a real version; every other channel walked up to a `plugin.json`, found the unrelated `somnio-development` plugin or nothing, and wrote `vunknown`. Each report template now carries the literal `| Generated by | Somnio CLI vX.Y.Z |` row, which every channel copies verbatim, and SKILL.md files and report-writer agents tell the model to keep it. The four plain-text footers that rendered as a heading are now the template's table. `cli/tool/stamp_version.dart` rewrites the stamp (and `SOMNIO_VERSION` in `dora_metrics.py`) at release time, and a test keeps them equal to `packageVersion`.
- **`tool/stamp_version.dart` no longer skips a template that lost its stamp.** It used to print "nothing to change" when a report-writing template had no `| Generated by |` row. It now lists each such template on stderr and exits 2, so a release cannot ship one unstamped.
- **The audit skills' own prose no longer contradicts their report templates.** The security generator, enforcer and SKILL.md now describe §1 as the template's `| Area | Score |` table, with the weights and formula moved unchanged to a `## Appendix: Scoring Methodology` before Report Metadata, a defined `**Trend:**` slot and a no-extra-columns rule. Health scorecard examples are the template's table instead of bullets, and every bold rule says to bold the label only, never the score. New drift tests fail when a generator, enforcer, agent or SKILL.md reintroduces those variants.
- **Two audits run in the same project no longer overwrite each other's score history.** `security-audit`, `soc2-audit` and `harness-audit` all kept their trend state in `reports/.history/last_scores.json`, so the second audit computed its trend against the first one's scores, and the `iso27001-audit` SKILL.md named that shared file while its references used their own. Each audit now uses its own file (`last_security_scores.json`, `last_soc2_scores.json`, `last_harness_scores.json`, `last_iso27001_scores.json`). The legacy shared file is ignored, so the first run after upgrading reports "first run". A drift test forbids the shared name.

## [3.2.5] - 2026-10-08

### Fixed

- **Multi-line `>` summaries in skill references were cut to their first line on install.** `ContentLoader` kept only the first line of a reference's blockquote description and silently dropped the rest, so the installed `references/*.md` (Claude Code skill folders, CLI-execution rules) and the rule sections embedded by the Cursor and Markdown formats lost part of the summary. It hit the three `harness-audit` references (`harness-inventory`, `harness-scoring`, `report-generator`). The whole blockquote is now read, keeping its line breaks and bare `>` paragraph breaks, and the new `ClaudeTransformer.blockquote` re-emits every line with `> `, so the installed quote matches the source. Single-line summaries are unchanged.

## [3.2.4] - 2026-10-08

### Changed

- **`somnio skills remove` also removes the Somnio skills installed by skills.sh.** It used to delete only what `.somnio-skills.json` records, so the copies `npx skills add -g` left in `~/.agents/skills` and their agent links survived it. When the global scope is cleared for all agents (`--global` or "both", no `--agent`), it now runs the same `SkillsShCleaner` as the install commands: the skills.sh plan is listed next to the manifest-tracked skills, one confirmation covers both (`--force` skips it), and the cleanup runs before the manifest removal. Only lock entries attributed to `somnio-software/somnio-ai-tools` go, with their links, canonical copies and the agent folders they empty; third-party skills are untouched. `--verbose` lists every link path in the plan and every removed path. With `--agent` or `--project` the skills.sh copies are kept, since they are global and shared by all agents, and the command says how many were kept. Agent rules and the CLI itself are still only removed by `somnio uninstall --skills`.

## [3.2.3] - 2026-10-06

### Changed

- **`dora-metrics` skill now supports GitHub, GitLab, and Bitbucket Cloud.** The skill previously measured Deployment Frequency and Lead Time for repos on GitHub only. It now works with GitLab and Bitbucket Cloud as well, with full feature parity: auth resolution (env var + CLI fallback for GitHub/GitLab, env var/basic-auth for Bitbucket), releases/tags as deploy markers, merged PR/MR lookup, first-commit lead time, and per-provider troubleshooting guidance. A single project can mix providers across repos — each is measured with its own credential and reported independently. Bitbucket Cloud has no Releases API, so its repos default to (and are enforced to use) tag-based deploy markers. A repo whose provider has no resolvable credential is reported as `measured: false` without blocking repos on a provider that does have one.

## [3.2.2] - 2026-10-05

### Fixed

- **`somnio setup` still installed into agents that skills.sh had only linked into.** After `npx skills add somnio-software/somnio-ai-tools -g --all`, folders such as `~/.augment/skills`, `~/.codebuddy/skills` and `~/.qwen/skills` hold only skills.sh symlinks. Setup detects agents before the skills.sh cleanup runs, so those links made the agents look installed. The cleanup then emptied the folders and the install recreated them with 25 skills each. `AgentDetector.hasContent` now ignores symlinks that resolve into skills.sh's canonical `~/.agents/skills` (resolved the same way as the cleanup: relative or absolute targets, symlinked agent folders, symlinked `~/.agents/skills`), as well as `.DS_Store`. A folder holding only those counts as empty. This applies to every caller of the detector. The binary on `PATH`, detection paths and an install folder with real content still count. `AgentDetector` takes an optional home directory and binary lookup, for tests. The link check is a new shared `isSkillsShLink` in `skills_sh_cleaner.dart`.

## [3.2.1] - 2026-10-05

### Fixed

- **Refreshing a workflow skill wrote through a skills.sh symlink into the shared copy.** When `~/.claude/skills/<workflow-skill>` was a symlink to `~/.agents/skills/<workflow-skill>` (skills.sh replaced a Somnio install) and the cleanup was declined, `somnio skills update` wrote Somnio's transformed `SKILL.md` into skills.sh's shared copy. Workflow skills in the `skillDir` format are now pruned before writing, like audit bundles: a symlinked skill folder is unlinked (never followed or deleted through) and replaced by a real directory, and files a previous install left behind are dropped. Every installer write is also guarded: a symlink at the file itself is unlinked and replaced, and a symlinked directory between the install root and the file makes that skill's install fail instead of writing through it.
- **Empty agent skill folders made agents look installed.** skills.sh creates `<agent>/skills` folders for some 30 agents; after the cleanup they were left empty, and agent detection counted an existing install folder as an installed agent, so `somnio setup` installed into agents the user doesn't use. The cleanup now removes each agent skill folder it emptied (non-recursively; never parents, non-empty folders or `~/.agents/skills`), lists them in the plan and `--dry-run` ("N empty agent skill folders will be removed") and in `--verbose` output. Agent detection no longer treats an empty install folder (or one holding only `.DS_Store`) as an installed agent; the binary, detection paths and a populated install folder still count.
- **`somnio skills update` run from the home directory refreshed everything twice**, because the project scope (`./.claude/skills`) resolved to the global folder. Locations are now de-duplicated by real path in `skills update` and `skills remove`.
- **`somnio uninstall --skills` deleted anything named like a Somnio skill**, regardless of who installed it. Where a `.somnio-skills.json` manifest exists, the name-based sweep is skipped and only what the manifest records is removed. Without a manifest (pre-manifest installs), a matching entry is removed only when it looks like a Somnio install: a folder whose `SKILL.md` frontmatter `name` is the skill name, a symlink resolving inside the location (only the link is removed), or a plain file. Anything else is kept with a warning.

### Changed

- The cleanup explanation now reads "skills.sh copies of Somnio skills are not managed by the somnio CLI and go stale" instead of claiming `somnio skills update` never refreshes them.
- `somnio skills update --dry-run` also lists what a real run would refresh: agent, scope, location and skill names.
- `somnio uninstall --verbose` prints removed paths and warnings after the progress spinner stops, instead of interleaving with it.
- `somnio setup` and `somnio uninstall` accept `-y` / `--yes` as well as `--force`.

## [3.2.0] - 2026-10-05

### Changed

- **`somnio setup` no longer uses skills.sh.** It used to run `npx skills add somnio-software/somnio-ai-tools -g --all`, whose installs are not recorded in Somnio's `.somnio-skills.json` manifest, so `somnio skills update` never refreshed them: they went stale and duplicated the Somnio-managed copies. `setup` now always installs with the built-in, manifest-tracked installer to every detected agent. It detects agents and resolves the skill content first (`CommandHelpers.detectInstallTargets` + `installAllSkills` replace `installToDetectedAgents`), so with no agents or a content error it stops before touching anything. The step label reads "Step 1/1" with `--skip-cli`. skills.sh remains a valid channel for people who don't use the CLI.
- **`somnio uninstall --skills` no longer deletes `~/.agents/skills/<name>` by name.** It removes Somnio skills installed by skills.sh through the new cleaner instead, so only entries the skills.sh lock attributes to this repo go, together with their agent links and lock entries; directories the lock does not own are kept.

### Added

- **Cleanup of Somnio skills installed by skills.sh.** `somnio setup`, `somnio install`, `somnio skills install` and `somnio skills update` remove them once, after they know the install can go ahead and before installing. A new `SkillsShCleaner` (`cli/lib/src/installers/skills_sh_cleaner.dart`) reads skills.sh's global lock (`~/.agents/.skill-lock.json`, or `$XDG_STATE_HOME/skills/.skill-lock.json`), takes every entry whose source is `somnio-software/somnio-ai-tools` (including skills that are no longer shipped), and removes the agent-folder symlinks that resolve to the skill's canonical `~/.agents/skills/<name>` copy (dangling ones too), then the canonical copy, then the lock entry, preserving the rest of the lock in skills.sh's own format. Safety rules:
  - Third-party skills, real directories in agent folders, and symlinks pointing elsewhere are never touched. Only links themselves are removed; they are never followed.
  - A Somnio entry whose sanitised folder name is shared with a third-party lock entry, or whose canonical `SKILL.md` declares a different `name`, is skipped with a warning and its lock entry kept. Somnio keys that sanitise to the same folder (`Foo` / `foo`) are handled as one item.
  - Symlinked agent folders (e.g. `~/.claude` → `~/dotfiles/claude`) are matched at their real path too. If `~/.agents/skills` is itself a symlink, the canonical copy is removed at its real location. A symlinked lock is rewritten at its target and the symlink kept.
  - `apply(plan)` executes exactly the confirmed plan and re-checks every item first; anything that changed in between is skipped with a warning. A canonical path that is not a directory keeps its lock entry.
  - An unreadable or unrecognised lock aborts the cleanup without changing anything.
  - Only the global scope is cleaned, because project-level skills.sh files may be committed to git.

  The commands list the skills, canonical copies and link counts, flag every skill the command will not reinstall ("will be removed and NOT reinstalled", also printed with `--yes` and in `--dry-run`), and ask whether to remove them globally from all agents. The prompt defaults to no when some skill would not be reinstalled (for example `skills update` with no Somnio-managed install for it). Without a terminal the cleanup is skipped with a warning and the install continues.
- **`--yes` / `-y` and `--dry-run` on `somnio skills install` and `somnio skills update`, and `--yes` / `-y` on `somnio install`.** `--yes` skips the cleanup prompt (`setup` uses its existing `--force`). `--dry-run` prints the cleanup plan (per skill: canonical copy and number of links; with `--verbose`, every link path) and exits without removing or installing anything. `skills install` also gains `--verbose` / `-v` for that listing.

### Deprecated

- **`somnio setup --legacy`** is now hidden and has no effect beyond a deprecation warning, since the built-in installer is the only one. The `npx` detection and skills.sh fallback code in `setup_command.dart` was removed.

## [3.1.1] - 2026-10-02

### Fixed

- **`security-audit` source scans no longer report "0 findings" for files they never scanned.** The SAST and secret scans in `references/sast.md`, `references/secret-patterns.md` and the agents that restate them grepped fixed directories only (`src/ lib/ apps/` for TS/JS, `src/ app/` for Python, `lib/ packages/` for Dart, and `lib/` plus the root `pubspec.yaml` for Firebase App Check), so repos with any other layout — a Next.js app router, a Flutter monorepo with `apps/*/lib` and no root `pubspec.yaml` — were silently skipped. `references/tool-installer.md` (step 1 / Wave 0) now builds the source scope once from `git ls-files` per detected language (falling back to `find` outside git), excluding dependencies, build outputs, generated code and tests, and writes `reports/.artifacts/security-audit/scope/` with a `scan.sh` helper. Every scan block sources it and ends with `[label] N match(es) across M files` or `not applicable: 0 files in scope`, both artifacts open with a **Scope** line (including `UNSCANNED` tracked code), and App Check detection reads every tracked `pubspec.yaml`. The scan patterns themselves are unchanged.
- **JS secret scans no longer drop every `sk_test_` hit.** They piped through `grep -v "test|spec"`, which filters on the whole match line; tests are now excluded by path instead.
- **The committed `dotnet` agent-rules adapters are regenerated with the current generator.** The Claude, Codex, Copilot and Windsurf adapters under `agent-rules/adapters/*/dotnet/` predated the lazy-load change, so the Claude rules carried the prose `### description` / `> Applies to:` header instead of the `paths:` frontmatter, and none of the four had gone through `condense()` (the `#### Bad` examples and `## Purpose` sections were still in). `somnio rules install` regenerates adapters before installing, so installed rules were already correct, but every install rewrote these 13 tracked files and left the checkout dirty. Re-running `python3 scripts/generate.py` makes the committed files match what it produces.

## [3.1.0] - 2026-10-02

### Added

- **.NET Health Audit Skill**: New `dotnet-health-audit` skill (`somnio-dh` / `dh`) that performs a comprehensive .NET / ASP.NET Core Project Health Audit across 17 steps. Analyzes tech stack (SDK/TargetFramework currency, official Microsoft support-lifecycle status computed from release-cadence rules rather than a hardcoded date table, NuGet dependency vulnerabilities/outdated packages via `dotnet list package --vulnerable/--outdated`), architecture (Vertical Slice/Onion/Clean Architecture/N-Layer/Flat pattern detection, SOLID principle compliance, and real cyclomatic complexity measured via a forced-on Roslyn analyzer build that modifies no files), API design, data layer, testing, code quality, CI/CD, documentation, and AI harness & adoption. Produces its report in the unified health-audit format shared with the other six `*-health-audit` skills (15 numbered sections plus the Scoring Methodology appendix and Report Metadata table, weight family A), saved to `reports/<YYYY-MM-DD>-<project>-dotnet-health-audit.md`. Support lifecycle and dependency security are reported inside Tech Stack, and SOLID and cyclomatic complexity inside Architecture, rather than as extra sections.
- **.NET Best Practices Skill**: New `dotnet-best-practices` skill (`somnio-dp` / `dp`) that runs a micro-level .NET / ASP.NET Core code quality audit across 7 steps, including a dedicated SOLID Compliance dimension. Validates code against `agent-rules/rules/dotnet/*.md` standards for testing, architecture compliance, SOLID principles, code standards, DTO validation, and error handling. Produces a detailed violations report with a prioritized action plan in the unified best-practices format shared with the other six `*-best-practices` skills (`/100` scale, Scoring Methodology appendix, Report Metadata table), saved to `reports/<YYYY-MM-DD>-<project>-dotnet-best-practices.md`.
- **.NET agent rules stack**: Added a new `dotnet` stack with 10 canonical rule files (`controller-patterns`, `dto-validation`, `error-handling`, `module-structure`, `repository-patterns`, `service-patterns`, `testing-unit`, `testing-integration`, `csharp`, `solid-principles`) to `AgentRuleRegistry.stacks`, enabling `somnio rules install --stacks dotnet` alongside the existing stacks.

### Fixed

- **Windows npm-shim argument corruption**: `somnio run` invoked AI CLIs installed via npm (e.g. `claude`) through their Windows `.cmd`/`.ps1` shim, whose batch-style argument forwarding is line-oriented and silently truncated/corrupted multi-line prompts. `StepExecutor` now resolves the real bundled executable behind the shim (`node_modules/<npmPackage>/bin/<binary>.exe`, via a new `PlatformUtils.resolveWindowsNpmExecutable`) and invokes it directly, falling back to the previous behavior only when the real executable can't be located. This affects every skill run via `somnio run` on Windows, not just the new .NET skills.
- **`somnio rules install` Python resolution**: `_generateAdapters` now tries `python3`, `python`, and `py` in order instead of only `python3`, which fails on Windows machines where `python3` is a broken "App execution alias" Store stub even though a working Python install exists under a different launcher name.
- **The real-git `repo_name_test` cases no longer touch the repository that runs them.** They inherited `GIT_DIR` and the other `GIT_*` variables a git hook exports, so under the `pre-push` hook their `git init` and `git remote add` ran against the pushing repository instead of the temp directory, set `core.bare = true` on it and left the main checkout unusable (`fatal: this operation must be run in a work tree`) until it was reset by hand with `git config core.bare false`. The tests now drop every `GIT_*` variable through a new `processGitRunner({environment})` in `cli/lib/src/utils/repo_name.dart`, which `resolveRepoName` also uses by default, so the real process path stays covered.

### Changed

- **Two hardcoded registry-derived test expectations updated**: `agent_rule_registry_test.dart`'s canonical stack list now includes `dotnet`, and `skill_registry_test.dart`'s technology-list assertion (already loosened to `containsAll` in 2.13.0) now also covers the new `.NET` entry.
- **The report-format drift tests now cover the .NET skills**: `report_template_drift_test.dart` checks `dotnet-health-audit` as a seventh health audit in weight family A, and `best_practices_template_drift_test.dart` checks `dotnet-best-practices` as a seventh best-practices skill with its own section list and weights. `plan_parser_integration_test.dart` also gains step-count expectations for both skills, and `dotnet-health-audit` joins the skills whose `harness-analysis` step must resolve `model: mid`. `docs/report-template-canonical.md` and `docs/best-practices-template-canonical.md` list the .NET values.

## [3.0.1] - 2026-10-02

### Changed

- **The project segment of every report file name is now the git repository name.** It used to be the current directory name, so the same repo produced different file names depending on what the checkout folder was called, whether the audit ran from a linked worktree (named after the branch), or from a monorepo subdirectory (`packages/api` → `api`). It is now read from the `origin` remote URL (`git@github.com:somnio/hoopis-backend.git` → `hoopis-backend`). Without an `origin` remote it falls back to the main checkout's directory, via `git rev-parse --git-common-dir`, so worktrees and subdirectories still resolve to the repo; outside a git repo it is the current directory name, as before. `--project-name` still overrides it. Applies to `somnio run` (new `resolveRepoName` in `cli/lib/src/utils/repo_name.dart`) and to the shell snippet every audit skill and `/quick-check` use when they run outside the CLI, so both paths produce the same name. The `<YYYY-MM-DD>-<project>-<audit>.md` shape is unchanged.

## [3.0.0] - 2026-09-21

This is a major release because the shape of what several skills produce changed.
Nothing about the CLI's commands or flags changed — if you only run audits and read
the Markdown report, upgrading needs no action. Each item is detailed in its section
below.

### Breaking changes

- **`flutter-best-practices` overall score moved from `/10` to `/100`.** Anything
  parsing or thresholding that number must be updated.
- **`dora-metrics` no longer writes a `.json` into `--out-dir`.** The JSON is still
  printed to stdout, which remains the supported interface; only the saved file is
  gone.
- **`security-audit` no longer writes the dated
  `<YYYY-MM-DD>-<project>-security-audit.json` export.** `reports/.history/last_scores.json`
  is unaffected — it is trend state, not a report.
- **The six `*-best-practices` and six `*-health-audit` skills share one report
  skeleton now.** Section names, order and numbering changed; anything matching on
  the old headings will miss.

### Removed

- **`dora-metrics` no longer saves a `.json` alongside its `.md`.** `--out-dir` now writes one Markdown file per repo. The JSON is still printed to stdout — that is the documented interface to the `report-writer` subagent and how `tests/e2e/run_e2e.py` parses a run, so it was deliberately kept. `tests/test_dora_metrics.py` gained an assertion that no `.json` is ever written to `--out-dir`, so a future reintroduction fails the build instead of passing silently.
- **`security-audit` no longer writes the dated `<YYYY-MM-DD>-<project>-security-audit.json` export.** The `JSON EXPORT (mandatory)` blocks were removed from `references/report-generator.md` and `references/report-format-enforcer.md`, along with the matching instructions in `agents/report-writer.md` and `SKILL.md`. `reports/.history/last_scores.json` is **not** a report — it is trend state read back on the next run to render a score delta — and it was preserved, with every read and write of it intact. Its schema is now spelled out inline at both write sites, because the previous wording ("the same score and findings data") leaned on the export schema block this change deletes.
- **Deleted the six orphaned `assets/report-template.txt` files** from `angular-health-audit`, `angularjs-health-audit`, `flutter-health-audit`, `nestjs-health-audit`, `python-health-audit`, and `react-health-audit`. Nothing referenced them — each skill's registered template is `report-template.md`. The files were remnants of an earlier report generation pipeline.
- **Deleted the nine remaining orphaned `assets/report-template.txt` files** from the five `*-best-practices` skills, `harness-audit`, `iso27001-audit` and `soc2-audit`. Same orphan pattern: every `templatePath` in `skill_registry.dart` points at the `.md`, nothing in the repo referenced the `.txt`, and several had gone visibly stale against their `.md` counterpart. No skill ships a `report-template.txt` any more.

### Fixed

- **Claude rule adapters are now lazy-loaded instead of always-loaded.** `generate_claude` used to render a rule's `description`/`globs` as prose (a `### heading` plus a `> Applies to:` note). Claude Code cannot act on that, so every installed rule sat in context from session start — for the `dart` stack alone that was ~56 KB per session. The Claude adapter now emits real YAML frontmatter with a `paths:` array, which Claude Code loads only when a matching file is read. The single-file adapters (windsurf, copilot, codex) still use the prose form via `_rule_header`, because per-rule frontmatter is meaningless once rules are concatenated into one document.
- **The generated frontmatter is quoted, matching the documented format.** 34 of the 58 source rules have frontmatter that is not valid YAML: a glob like `**/*.py` starts with `*`, which YAML reads as an *alias*, and several descriptions contain `: `, which reads as a nested mapping. `parse_frontmatter` is a naive line splitter and never noticed, but the emitted `paths:` is parsed for real — unquoted, those rules would silently never load. Every entry is now a quoted string, which is the form the Claude Code docs use throughout (https://code.claude.com/docs/en/memory, "Path-specific rules"). YAML-list support for `paths:` landed in Claude Code v2.1.84; the older single-line quoted form that anthropics/claude-code#17204 reported as broken is a different shape and predates it.
- **The Claude `CLAUDE.md` fragment is a rule map, not a list of `@import`s.** An `@path` line inlines the whole rule body into every session, which would have cancelled out the `paths:` frontmatter above. The fragment now lists each rule with a one-line summary and says where it loads from.

### Added

- **New `dart` agent-rules stack — pure-Dart coding standards derived from Effective Dart.** `agent-rules/rules/dart/` ships five rules that mirror the four official Effective Dart guides one-to-one — `style.md`, `documentation.md`, `usage.md`, `design.md` — plus a `testing.md` for `package:test`. Every section keeps Effective Dart's own directive vocabulary (DO / DON'T / PREFER / AVOID / CONSIDER) and rule headings verbatim, so a rule can be traced back to https://dart.dev/effective-dart without guesswork. Scope is pure Dart — CLIs, servers, shared packages — with no Flutter dependency: widgets, Material and BLoC stay in the `flutter` stack, and `dart/testing.md` targets `package:test` rather than `flutter_test`. `'dart'` was added to `AgentRuleRegistry.stacks`, so `somnio rules install` offers it for all six adapters (Claude, Cursor, Windsurf, Copilot, Codex, Antigravity).

- **`dora-metrics` now renders a mandatory "How to improve these metrics" section.** A new `references/practice-guidance.md` holds a catalog of engineering practices — 8 anchored entries across two dimensions, lead time and deployment frequency — parsed by a new `scripts/practice_guidance.py`, mirroring the existing `troubleshooting.md` / `troubleshooting.py` pattern so editing the markdown changes every future report. The catalog is deliberately **invariant**: the same entries render on every run, unfiltered and unreordered, regardless of what was measured — that is what keeps it a reference appendix rather than a verdict on a team's numbers. The guardrail in `agents/report-writer.md` was rewritten in the same change to permit exactly that while still forbidding interpretation, ranking and comparison (Goodhart's Law), and it hands the model one mechanical test: does the inclusion or the wording of this text depend on what this run measured? New tests assert that the markdown anchors and `PRACTICE_GUIDANCE_CODES` cannot drift apart, and that the catalog does not vary with the measured values.
- **`soc2-audit` gained a closing `Appendix: Scoring Methodology`.** The weighted formula, the rounding rule and the readiness bands now live in an unnumbered closing block, matching what the six health audits do. No weight value changed — only where the reader finds them.
- **`harness-audit` gained an `Appendix: Evidence Index`**, now section 7, with Report Metadata moving to section 8. It was the only one of the four audits without one, and it is the audit whose findings are hardest to check without it — every point it awards or withholds is a claim about a file. One group per harness piece (CLAUDE.md, rules, permissions, commands/skills, hooks, agents, the autotest-to-PR lifecycle), each carrying evidence or an explicit "Not found", never blank.
- **`Appendix: Scoring Methodology` in every health-audit report.** A closing, unnumbered block that renders the weighted formula used to compute the overall score, its rounding rule and the scoring bands. The weights were previously invisible to report readers, who could not reconcile the section scores against the single overall number. Weights appear only here — never as a column in the At-a-Glance Scorecard — and each skill renders its own family (the six split into two formulas depending on whether the stack has a Performance section). `references/report-generator.md` remains the single source of truth for the numbers.
- **`docs/report-template-canonical.md`**: New canonical report template skeleton documenting the unified 15-section structure for all six health audits, with metadata, scoring notes, and section layout.
- **Template drift check (`cli/test/src/content/report_template_drift_test.dart`)**: the six health-audit templates are hand-maintained and near-identical, so they drift. This test reads all six and fails on divergence — section numbering and order, the trailing unnumbered blocks, the coverage fields, the `Harness Coverage` rename, the byte-identical scoring legend, no `Weight` column in the scorecard, and per-skill weights that match their family and sum to 1.00. Failures name the offending skill and what diverged.
- **`docs/examples/`**: two fully filled-in example reports, one per weight family, audited against the format enforcer. Both cover fictional projects that do not exist and say so in an opening admonition; every score and path in them is invented.
- **`flutter-best-practices` now computes a documented overall score.** `references/best-practices-generator.md` previously carried no scoring instruction at all — the overall score was whatever the model produced, not reproducible between two runs on the same codebase. It now specifies a weighted average: Testing Quality 30% / Architecture Compliance 40% / Code Standards 30%.
- **The Scoring Methodology appendix is now specified everywhere a produced report is shaped from — though it is still not guaranteed to appear.** Adding the block to the six `assets/report-template.md` files was not enough: `references/best-practices-generator.md` is the operative instruction for the `somnio run` path, and its `REPORT SECTIONS` list enumerated the numbered sections and stopped at Evidence Index — so a real run produced no appendix at all. Caught by running `somnio run pp` end to end against this repository, which is the only check that exercises a produced report (nothing in Dart parses one). All six generators now also specify the unnumbered `Appendix: Scoring Methodology` and `Report Metadata` blocks, require the numbered sections in template order (the observed run had reordered them by severity), and every `agents/report-writer.md` and `SKILL.md` now describes Report Metadata as the `| Field | Value |` table the templates render rather than the plain-text `---` list they had been instructing. **This is an improvement in the instructions, not a guarantee.** Two full end-to-end runs against this repository, with identical files, produced different results: one closed with the appendix and the metadata table, the other omitted both and put the weights in an extra table under the scorecard. Per C7 nothing in Dart parses a produced report, so the generator and the format-enforcer pass are prose instructions to a model and the output varies between runs. Treat a missing appendix in a real report as a known limitation, not as proof the skill is misconfigured.

- **`somnio add` now scaffolds a conforming best-practices report template.** `_bestPracticesReportTemplate` in `cli/lib/src/utils/scaffold_generator.dart` still emitted the pre-unification shape — plain-text headings, no scores, no scoring legend, no Score Breakdown, no Evidence Index, no appendix, and a `Prioritized Action Plan` heading — so a freshly scaffolded skill was born violating the format the other six now share. The health-audit scaffold was synced in `6ae1616`; this is the same fix for the other family. `scaffold_generator_test.dart` now asserts the scaffolded template's skeleton, `/100` scale, byte-exact legend and appendix weights summing to 100, because `best_practices_template_drift_test.dart` lists the six known skills by name and would never see a seventh.
- **Scaffolded plan TODOs now name reference files with hyphens.** Both `_bestPracticesPlanTemplate` and `_healthAuditPlanTemplate` told the author to create `best_practices_generator.md` / `${tech}_report_generator.md`. The runner takes the rule name verbatim from `references/<rule-name>.md` (`plan_parser.dart`), and `rule_names.dart` string-matches `best-practices-generator` / `report-generator` exactly — so following those TODOs produced a skill whose report generation never dispatched, with no error. The TODOs now use the real hyphenated names (and drop the `${tech}_` prefix no shipped skill uses) and say why the filename is load-bearing.

- **`docs/best-practices-template-canonical.md`**: new canonical skeleton for the six `*-best-practices` templates — the counterpart of `report-template-canonical.md` for the other family. Documents the shared shape (Executive Summary → Score Breakdown → one numbered section per analysis step → Prioritized Recommendations → Evidence Index → the two unnumbered trailing blocks), each skill's own weights, and the constraints that make the two families non-interchangeable. Nothing reads it at runtime; it is the written reference a skill author copies from. `docs/contributing.md` now points at it.
- **Best-practices template drift check (`cli/test/src/content/best_practices_template_drift_test.dart`)**: the six best-practices templates are hand-maintained and near-identical, and one of them had already drifted badly. This test reads all six and fails on divergence — per-skill section numbering with no gaps, the shared leading and trailing section names, the `| Section | Score | Label |` scorecard with no Weight column, the byte-identical scoring legend, the `/100` scale, the two unnumbered trailing blocks, and each skill's appendix weights matched **per label** against that skill's own declared weights. Failures name the offending skill and what diverged. The per-label comparison is deliberate: a sorted-multiset check cannot see two weights transposed between two sections of the same skill, which for Flutter would silently invert the decision to weight Architecture Compliance above Testing Quality. Three further invariants hold each `references/best-practices-generator.md` to its own template — the generator's `REPORT SECTIONS` list must match the template's numbered sections in count, name and order, it must specify both unnumbered closing blocks, and its `COMPUTE OVERALL SCORE` weights must equal the appendix's per label. Those exist because the template alone does not decide what a produced report contains, and guarding only the template is what let the missing appendix ship.
- **`Appendix: Scoring Methodology` in every `*-best-practices` report.** All six templates (`flutter`, `react`, `angular`, `angularjs`, `python`, `nestjs`) gained a closing, unnumbered block rendering that skill's own weighted formula, rounding rule and scoring bands — each skill keeps its own weights, none were cross-applied. Weights appear only in that appendix and in each skill's `references/best-practices-generator.md`, never as a column in the `## 2. Score Breakdown` table; each format enforcer now rejects a scorecard that shows one.

### Changed

- **The shared report prompt no longer hardcodes one skill's report format for all sixteen.** `cli/lib/src/runner/step_executor.dart` builds the prompts for the report-generator step and the format-enforcer pass, and those prompts are shared by every skill that has a `report-generator.md` or `best-practices-generator.md` — the six `*-best-practices`, the six `*-health-audit`, plus `harness-audit`, `iso27001-audit`, `security-audit` and `soc2-audit`. It asserted four format facts that belong to individual skills and contradicted the others' templates: `security-audit`'s four-band scale (`85-100=Strong … 0-49=Critical`) was applied to all sixteen, though twelve use three bands and `harness-audit` uses named maturity bands; a fixed per-section field list described the health-audit shape and was wrong for the six best-practices skills, whose sections carry `Violations` rather than `Evidence`/`Risks`; a plain-text `---` metadata footer the report "MUST end with" contradicted every template's `| Field | Value |` table and left no place for the unnumbered `Appendix: Scoring Methodology` that thirteen of the sixteen render between the Evidence Index and Report Metadata; and an instruction to sort the scored sections by score ascending scrambled the twelve whose template fixes the section order. Section ordering now defers to each skill's own template and rule file and asserts neither policy, because `security-audit`, `iso27001-audit` and `soc2-audit` genuinely do require their scored sections sorted by score ascending while the other thirteen require a fixed order. The prompts now carry the process — read the rule file and template, read the artifacts, compute the scores, write the file — and leave every format decision to the files they already instruct the model to read. Only prompt text changed; control flow, retries, timeouts and success conditions are untouched. New tests in `step_executor_test.dart` assert the prompts state no band scale, no section ordering policy, no per-section field list and no metadata shape, matched as case-insensitive patterns so a reworded reintroduction fails too.

- **Breaking: `flutter-best-practices` reports moved from a `/10` overall score to `/100`.** `assets/report-template.md`'s `**Overall Score:** [Score]/10` and its `Strong (9–10) · Fair (7–8) · Weak (0–6)` legend are gone; every section and the weighted overall now render on the family's shared `/100` scale with `Strong (85–100) · Fair (70–84) · Weak (0–69)`. **This breaks comparability with every previously generated Flutter best-practices report** — the numbers are on a different scale, so an old report and a new one cannot be read side by side. That is the intended outcome, not a regression: it brings `flutter-best-practices` onto the same scale as the other five `*-best-practices` skills and gives the score more usable resolution than 11 discrete values.
- **`flutter-best-practices` reports moved onto the shared `*-best-practices` skeleton.** `assets/report-template.md`'s `## Section N.` headings became numbered sections, a new `## 2. Score Breakdown` table lists each section score alongside the weighted overall, a new `## 7. Evidence Index` lists the test, architecture and model files the analysis actually covered, and `Prioritized Action Plan` was renamed `Prioritized Recommendations` — matching what `react`, `angular`, `angularjs`, `python` and `nestjs` already had. `flutter-best-practices` still ships exactly three analysis references (`testing-quality.md`, `architecture-compliance.md`, `code-standards.md`); no scored section was added without an analyzer behind it, and no `references/` file was added, removed or renamed in any of the six skills.
- **The `Weight` column was removed from `soc2-audit`'s readiness scorecard.** Weights now appear only in the closing methodology appendix, never in the reader's scorecard, and the format enforcer rejects a scorecard that shows them. `soc2-audit` was the last skill still carrying that column — the same anti-pattern the health-audit unification removed. `references/scoring.md` remains the single source of truth for the numbers.
- **All four audits renamed their trailing `Scan Metadata` section to `Report Metadata`** (`harness-audit`, `iso27001-audit`, `security-audit`, `soc2-audit`), aligning with the six health audits. "Scan" was also inaccurate for `iso27001-audit` and `soc2-audit`, which are readiness assessments rather than scans.
- **Two stale docs were corrected.** `docs/cli.md` listed a `security-audit.json` among its example report outputs, one line below a heading stating that every audit writes one report. `docs/skills.md` promised "one pair of files per repo" for `dora-metrics`, and `skills/dora-metrics/README.md` framed the stdout JSON as conditional on `--out-dir`.
- **`*-health-audit` skills unified report format.** The six health audit skills (`angular-health-audit`, `angularjs-health-audit`, `flutter-health-audit`, `nestjs-health-audit`, `python-health-audit`, `react-health-audit`) now produce reports with identical structure and styling. Test coverage is now reported in every audit — a summary line under the At-a-Glance Scorecard and full `Code Coverage` / `Coverage Breakdown` fields in the Testing section, which previously only Flutter implemented. The duplicated "Quality Index" section was removed; reports are now 15 sections instead of 16. Report headers are now unified across all six, displaying project metadata and exclusions consistently. The AI Harness section's `Coverage` subheading was renamed to `Harness Coverage` for clarity. The common skeleton is documented in a new `docs/report-template-canonical.md`. Nothing consumes it at runtime — the six templates stay hand-maintained; it is the written reference a skill author copies from.

### Fixed

- **`somnio add <framework>` scaffolded a stale report template.** `ScaffoldGenerator._reportTemplate` still emitted a structure that matched no shipped skill — a `Security` scorecard row that exists in none of them, no coverage fields, no appendix — so every newly scaffolded skill started out diverged. It now emits the canonical 15-section skeleton, and its test asserts the structure instead of only checking that the words "At-a-Glance Scorecard" appear somewhere.
- **The report-generation prompt hardcoded a section count that was wrong for almost every skill.** `StepExecutor`'s prompt said "Compute each of the 5 section scores" and "Sort the 5 scored sections", but it is built for every runnable bundle — the health audits have 9 scored sections, `soc2-audit` 10 control families, `iso27001-audit` 11 categories. No single literal is right, so the count is gone and the prompt defers to the rule file and template, which is what actually governs.
- **Two `references/report-generator.md` files contradicted the unified format.** `react` still specified a bare `Coverage:` heading for AI Harness & Adoption where the other five already said `Harness Coverage:`, and `flutter`'s multi-app rule still sent per-app coverage to Additional Metrics, contradicting the rule that coverage appears in exactly two places. Both found by filling the template in end-to-end.
- **`report-generator.md` told the report writer to emit plain text while every other file demanded Markdown.** Its `FORMATTING RULES` block listed `USE MARKDOWN SYNTAX: Use # headers, **bold**` and then, on the next three lines, `NO BOLD MARKERS`, `NO CODE FENCES` and `NO TABLES: Use bullet points instead` — and closed with `Format: Markdown-formatted report (use proper Markdown syntax, syntax, no # headings, no bold markers, no fenced code blocks)`, contradicting itself inside one sentence, typo included. The shipped templates, `report-format-enforcer.md` (`USE BOLD` / `USE TABLES` / `USE CODE BLOCKS`) and each `SKILL.md` ("Google Docs-ready **Markdown** report") all mean Markdown, so the plain-text rules were vestigial: an agent following them literally would produce a report the enforcer then rejects. Fixed in all seven affected skills — the six health audits and `security-audit`.

## [2.13.0] - 2026-09-10

### Removed

- **The Gemini AI Security Analysis step is gone from `security-audit`.** Step 9 invoked `gemini prompt "/security:analyze"` through the Gemini CLI `gemini-cli-security` extension, and left three files behind in the audited project's root (`security_analysis_prompt.txt`, `gemini_security_findings.txt`, `gemini_security_report.txt`) that the skill then tried to `rm -f`. In practice the step produced no findings: of four leftover reports recovered from real audits, three ended in `[API Error: You have exhausted your daily quota on this model.]` and the fourth had stalled on an unanswered interactive prompt. Because the step redirected `2>&1` into its artifact, that quota error was fed straight into the report section it was supposed to fill. `security-audit` therefore now runs **9 steps instead of 10** and produces a **12-section report instead of 13** (the unscored "Gemini AI Analysis" section is dropped; sections 11-13 shift to 10-12). Scoring is unaffected — the five scored sections were always 3-7. The subagent path drops from five waves to four, step 1 no longer probes for the Gemini CLI or installs its security extension, and `reports/.artifacts/security-audit/step_09_security_gemini_analysis.md` is no longer written. Removes `references/gemini-analysis.md` and `agents/gemini-analyzer.md`.

  This does **not** affect Gemini as an *agent*: `somnio run <audit> --agent gemini` still works exactly as before. That is a separate feature — an AI CLI you run audits *with*, rather than a step *inside* an audit.
- **Deleted the orphaned `skills/security-audit/assets/report-template.txt`.** Nothing referenced it (the registered template is `report-template.md`) and it still described the old 13-section structure.
- **Dropped the three dead `.gitignore` entries** for the Gemini side-effect files, now that nothing generates them.

### Fixed

- **`mkdir -p` no longer creates the wrong artifacts directory in four skills.** 2.12.0 moved artifacts to `reports/.artifacts/<skill-name>/` but left 47 bare `mkdir -p reports/.artifacts` commands in `harness-audit`, `iso27001-audit`, `security-audit` and `soc2-audit` — the four skills that previously wrote to the `.artifacts/` root. Writing an artifact into the uncreated sub-directory would fail on the in-session subagent path (`somnio run` was unaffected, since the runner creates the directory itself).

## [2.12.0] - 2026-09-10

### Changed

- **Every audit report is now named `<YYYY-MM-DD>-<project>-<audit>.md`.** Reports had no date and no project name (`reports/flutter_audit.md`, `reports/security_audit.md`), which meant two things: re-running an audit silently overwrote the previous report, and reports from different projects collected into one shared folder were indistinguishable and collided. The name now carries the run date first (so a directory listing sorts chronologically) and the project name second — e.g. `reports/2026-09-14-hoopis-backend-nestjs-health-audit.md`. Applies to all `*-health-audit`, `*-best-practices`, `harness-audit`, `security-audit`, `soc2-audit` and `iso27001-audit` skills, plus the `/quick-check` command. `harness-audit`, `security-audit`, `soc2-audit` and `iso27001-audit` also write a `.json` export with the same base name; `reports/.history/last_scores.json` is trend state rather than a report, so it keeps its fixed, undated name.
- **`somnio run` accepts `--project-name`.** The project segment defaults to the current directory name, slugified to kebab-case. Pass `--project-name` when the checkout directory is not named after the project (`backend/`, `tmp/`, a second clone).
- **`dora-metrics` saves one pair of files per repo.** It previously wrote a single aggregated `YYYY-MM-DD_dora.{json,md}` per run. A repo is the unit this skill measures — deliberately never combined with its siblings — so it is now also the unit it saves: `<YYYY-MM-DD>-<repo>-dora-metrics.{json,md}`, each file holding only that repo's numbers plus the run-level context. The repo name alone is the slug (`example-org/example-frontend` → `example-frontend`), falling back to the org-qualified form only when two repos in one run share a name. `--project` is unchanged and still selects *what* to measure; the file name comes from the repo.

### Fixed

- **The artifacts directory now matches what the skills document.** `somnio run` keyed it off `bundle.id` (`reports/.artifacts/react_health/`) while nine of the sixteen audit skills documented the kebab-case `reports/.artifacts/react-health-audit/`, and `harness-audit`/`iso27001-audit` documented no sub-directory at all. Every skill and the runner now agree on `reports/.artifacts/<skill-name>/`. Artifact *file* names (`step_NN_<rule>.md`) are unchanged — those come from each SKILL.md's "Rule Execution Order".
- **`*-best-practices` skills reported a report path the runner never wrote.** The CLI produced `reports/flutter_best_practices.md` while the skill docs and their report-writer agents said `reports/flutter_best_practices_report.md` (and the Angular/AngularJS/React/NestJS ones said `reports/<tech>-best-practices-report.md`). Deriving the name from the skill name removes the divergence.
- **`docs/contributing.md` pointed new skills at `assets/report-template.txt`.** Every shipped skill uses `assets/report-template.md`; the contributing guide and its `templatePath` example now match.

## [2.11.2] - 2026-09-03

### Fixed

- **`security-audit` no longer penalizes internal monorepo `path:` dependencies in the supply-chain score.** Workspace packages that resolve inside the repo were treated like unpinned external path/git deps, so multi-package Flutter/Dart monorepos took an undeserved supply-chain hit. Path deps are now classified as internal (inside the repo root) or external; only external path deps and `git:` deps count toward that penalty.
- **`flutter-health-audit` writes coverage reports to absolute repo-root paths.** Relative `--coverage-path` values were resolved from the package directory after `cd`, so monorepo package runs wrote `lcov.info` under nested paths (`packages/<name>/coverage/packages/<name>/lcov.info`) and aggregation missed them. Every `--coverage-path` is now built from an absolute repo root captured before any `cd`.

## [2.11.1] - 2026-08-11

### Fixed

- **`flutter-health-audit` no longer counts generated `.g.dart` files toward the coverage percentage.** Coverage was calculated from raw `lcov.info` `DA:` line counts across the app and every package, which included `build_runner`-generated files (`json_serializable`, `freezed`, `injectable`, etc.). Those files are boilerplate, not hand-written logic, and their trivial coverage status skewed the percentage away from actual test effort — feeding an invalid number into the overall project health score. Every `lcov.info` is now filtered to strip `.g.dart` records immediately after generation, before any line counts are taken for analysis or aggregation.
- **`somnio run` Flutter pre-flight now excludes `.g.dart` files from coverage.** The health-audit *skill* already stripped generated files, but `somnio run` never executes that step — it substitutes a deterministic CLI pre-flight that parsed raw `lcov.info`. Packages with large generated models (Hive / json_serializable) were therefore reported well below CI (e.g. 68% vs 94%). `_parseLcovInfo` now skips `SF:` records whose path ends in `.g.dart`, matching `lcov --remove '**/*.g.dart'` in Bitbucket Pipelines.

## [2.11.0] - 2026-08-05

### Added

- **`dora-metrics` diagnoses the setup it measures, and puts the fix steps in the report.** The skill could always say a repo deployed 0 times; it could not say whether that meant "no deploys" or "this repo is not instrumented the way `config/projects.json` claims". It now checks, per repo: whether the credential can see the repo at all, whether the configured `prod_branch` exists, whether the repo has any deploy markers, whether their names match `tag_pattern` (listing the real names it found as evidence), whether `deploy_source` points at the kind of marker the repo actually uses, and whether matching Releases were all left as drafts. Each finding carries the concrete remediation — which field of `config/projects.json` to change, which command to run — in the chat reply **and** in the saved `.md`, which previously listed the symptom with no way to act on it. Costs 2 extra REST calls per repo (`/repos`, `/branches/{branch}`), plus 2 more only when a repo produced no marker and the script needs evidence to explain why; these are REST, not the rate-limited Search API.
- **Structured `issues` in the JSON output.** Every problem is now `{code, impact, message, evidence, guidance}`. `impact` describes whether the *measurement* succeeded — `blocked` (nothing measurable at that level), `partial` (measured, with a declared gap), `none` (a factual note, nothing to fix) — never whether a number is good or bad. Repos that could not be measured come back with `measured: false` and no metric fields instead of a bare `{"repo", "error"}` string; the run continues with the project's other repos. Root-level `issues` carry problems not tied to a repo. `warnings` survives as a derived list of the same message strings, so existing consumers keep working.
- **`scripts/troubleshooting.py`**: parses `references/troubleshooting.md` by `<!-- code: X -->` anchor into `{code: {what, how_to_check, where_to_fix}}`. That markdown file stays the single source of truth for the prose — the script reads it and embeds the steps in its output, so editing it changes every future report. A unit test fails if `ISSUE_CODES` and the file's anchors drift apart, and a code with no entry renders an explicit "no guidance" line rather than inventing steps.

### Changed

- **`dora-metrics` no longer aborts when there is no GitHub credential.** It used to exit before producing anything, leaving the two fix options on stderr. It now generates the report carrying that problem and its steps, saves the `.json`/`.md` when `--out-dir` is passed, and exits 1. Exit code is 1 whenever any issue is `blocked` and 0 otherwise — a partially measured repo does not fail the run. Usage errors (an unknown `--project`, `--branch` without `--project`, an invalid `deploy_source`) keep their old behaviour: message on stderr, no report.
- **The `report-writer` subagent no longer looks guidance up.** It used to match a warning's text against `references/troubleshooting.md` at render time, which left it free to improvise remediation and meant the chat reply and the saved file could disagree. The script now does the lookup before serializing, and the agent renders `issues[].guidance` verbatim from the JSON — the two outputs are the same by construction.
- **`references/troubleshooting.md` restructured** into one anchored entry per problem code with `### What` / `### How to check` / `### Where to fix` subsections, so it is machine-readable. Entries for the new access and configuration problems were added; the existing warning entries kept their prose.

## [2.10.0] - 2026-07-31

### Added

- **`somnio skills` command group**: skills now have their own lifecycle, independent of the CLI binary.
  - `somnio skills install` — pick which skills to install and WHERE: globally (the agent's config dir, e.g. `~/.claude/skills`) or per project (`<project>/.claude/skills`). Flags: `--agent`, `--all-agents`, `--skills`, `--all-skills`, `--global`, `--project`.
  - `somnio skills update` — refreshes only the skills that are actually installed, overwriting them with the latest version. Checks BOTH global and project locations for every agent and updates whichever exist.
  - `somnio skills remove` (alias `uninstall`) — clears a whole scope: asks global, project or both, then removes every skill the CLI installed there. There is no per-skill selection, and skills the CLI did not install are never touched. Flags: `--agent`, `--global`, `--project`, `--force`.
- **Install manifest** (`.somnio-skills.json`): each agent install directory now records the exact paths somnio wrote, per skill. This is what lets `skills update` and `skills remove` act only on CLI-installed content instead of guessing by name — hand-authored skills sharing a name are never touched.
- **Per-project skill installs**: `AgentConfig` gained `supportsProjectScope`, `resolvedScopedInstallPath` and `resolvedScopedExecutionRulesPath`, re-anchoring the `{home}` placeholder at the project root.

### Changed

- **`somnio update` now updates only the CLI.** It no longer wipes and reinstalls every skill on every agent. Use `somnio skills update` for that. The `--legacy`, `--all-skills` and `--post-update` flags are gone.
- **`somnio uninstall` now removes the CLI itself** (`dart pub global deactivate somnio`), asking first whether to also delete the installed skills and rules. The question comes first because once the binary is gone there is no `somnio skills remove` left to run; answering no keeps the skills in place. New `--skills` / `--no-skills` flags answer it up front. When skills are removed it now also clears project-scoped installs and the `.somnio-skills.json` manifests, which the old home-only sweep left behind.

## [2.9.0] - 2026-07-31

### Added

- **AngularJS Health Audit** (`ajh` / `somnio-ajh`): new CLI audit bundle for legacy AngularJS 1.x (controllers/directives/services, `$http`/interceptors/`$rootScope`, digest-cycle hygiene, minification-safe DI, Karma/Jasmine/angular-mocks, Grunt/gulp), including an AI Harness & Adoption analysis step and framework/Bower EOL migration-risk analysis. Mirrors the `react-health-audit` structure. Registered in `skill_registry.dart`.
- **Angular (2+) Health Audit** (`ah` / `somnio-ah`): 13-step health audit for modern Angular (Angular CLI, TypeScript) — module/component architecture, state & data flow (services/RxJS/signals/NgRx), change detection, build & bundle pipeline with Angular CLI budgets, Karma/Jasmine or Jest testing, TS-strict + angular-eslint code quality, CI/CD, documentation — including the AI Harness & Adoption step. Mirrors `react-health-audit`; runnable via `somnio run ah`.
- **AngularJS Best Practices Check** (`ajp` / `somnio-ajp`): micro-level code-quality audit for AngularJS 1.x — module/controller/directive architecture, `$scope` and binding patterns, services/`$http` data flow, digest-cycle performance, minification-safe DI, Karma/Jasmine testing. Mirrors `react-best-practices`; the best-practices companion to the AngularJS health audit. Runnable via `somnio run ajp`.
- **Angular (2+) Best Practices Check** (`ap` / `somnio-ap`): micro-level code-quality audit for modern Angular — component/module architecture, RxJS and state management, change-detection performance, TypeScript strictness and template type-checking, testing. Mirrors `react-best-practices`; the best-practices companion to the Angular health audit. Runnable via `somnio run ap`.
- **Harness Audit** (`ha` / `somnio-ha`): framework-agnostic AI Harness Audit that scores how complete a project's AI coding harness is (CLAUDE.md, `.claude/rules`, `settings.json` permissions/hooks, commands/skills, agents, autotest→PR lifecycle) against a weighted rubric, returning a score /100, a band reading (no harness / basic / solid / paved path) and top next steps. 3-step Rule Execution Order mirroring `security-audit`; runnable via `somnio run ha`.
- **SOC 2 Readiness Audit** (`s2` / `somnio-s2`): framework-agnostic, whole-project SOC 2 readiness audit. Inspects the repo/app for evidence of the AICPA Trust Services Criteria (Common Criteria security plus Availability, Confidentiality, Processing Integrity, Privacy) across an 11-category control taxonomy (A–K) with an ownership-lane model — platform-auditable (scored heavily) vs organizational-policy (artifact presence) vs client CUEC (listed, not penalized). Each control gets a status (met/partial/gap/organizational) with an evidence path and TSC ref; output is a per-criterion scorecard, a gap register with remediation and priority, and an overall readiness score + band. Read-only; secrets redacted. Runnable via `somnio run s2`.
- **ISO 27001:2022 Readiness Audit** (`iso` / `somnio-iso`): framework-agnostic, whole-project ISO/IEC 27001:2022 readiness audit. Inspects the repo/app for evidence of an ISMS and Annex A controls (organizational, people, physical, technological) across the same 11-category taxonomy, and checks ISMS clauses 4–10. Each control gets a status, ownership lane and Annex A ref; output is a per-theme scorecard, a gap register, a Statement-of-Applicability starter, and an overall readiness score + band. Read-only; secrets redacted. Runnable via `somnio run iso`.

### Fixed

- **Interactive skill picker duplicated its first entries once the list outgrew the terminal**: `somnio install` / `somnio update` printed the top of the skill list again on every keypress — `◉ Flutter Project Health Audit / ◉ Angular Project Health Audit / ◉ Flutter Best Practices Check / ◉ SOC 2 Readiness Audit` repeated dozens of times before the rest of the menu. `interact_cli`'s `Select` / `MultiSelect` paint every option on each redraw and erase the previous frame with relative cursor moves (`cursorUp` + `eraseLine`), and a terminal cannot move the cursor above the top of its window: with 23 skills in a 20-row window the first four lines scrolled out of reach of the wipe, so each redraw left another copy behind (reproduced in a PTY at 20 rows — four copies after three arrow presses, one per frame). Both pickers now render through a new `ScrollingPicker` that scrolls a viewport sized from `stdout.terminalLines`, so a frame is always shorter than the window and therefore always fully erasable; the frame keeps a constant height and shows `↑ N more` / `↓ N more` plus a `selected/total` counter, and `a` toggles every option. The viewport math lives in `scroll_window.dart` and is unit-tested (window sizing at every terminal height, minimal scrolling, cursor always visible). Confirmed styles, keys and the confirmed-value line are unchanged; verified at 14, 20 and 60 rows with each label now painted exactly once. Adds a direct `dart_console` dependency (already present transitively via `interact_cli`).
- **`ClaudeTransformer` mangled Angular control-flow syntax into a dangling reference path**: the `` `@word` `` → "Read and follow the instructions in `references/word.md`" rewrite (legacy rule-reference support) fired unconditionally, without checking that the bundle ships such a reference. Angular's built-in control-flow blocks collide with that form, so `angular-best-practices`' line ``- `trackBy` on `*ngFor` (or `@for` track) for list rendering`` installed into `~/.claude/skills/` as ``(or Read and follow the instructions in `references/for.md` track)`` — an instruction pointing at a file that does not exist, inside a sentence that no longer parses. The rewrite is now gated on the bundle actually containing `references/<name>.md`, so `@for`, `@if`, `@defer` and framework decorators survive verbatim while real `@rule_name` references keep resolving. Claude-format installs only; the other transformers never applied the rewrite.
- **`iso27001-audit` and `harness-audit` shipped without a format enforcer**: the runner always queues a format-enforcement step after the report generator (`formatEnforcerRuleFor`), but neither bundle had `references/report-format-enforcer.md`, so `StepExecutor.executeFormatEnforcer` skipped it — their reports were exported with no structural validation while every other audit got one. Both now ship an enforcer grounded in their own report contract (ISO: 20 sections, 11 category scores, Status + Owner/lane per control, SoA starter and ISMS clause coverage as first-class, band ranges, secret redaction; Harness: 7 sections, per-piece table summing to the total, band-vs-total consistency, exactly three evidence-bound next steps), wired into both execution paths — the SKILL.md post-generation step, the Antigravity workflow, and the in-session `report-writer` agent.

## [2.8.2] - 2026-07-22

### Added

- **`somnio commands install`**: New CLI subcommand to list and install root-level commands at folder scope (current working directory) into `.claude/commands/` and `.cursor/commands/` for Claude Code and Cursor. Mirrors the existing `somnio rules install` workflow. Backed by a new `CommandBundle` model, `CommandRegistry`, and `CommandInstaller`.

### Changed

- **`ship` command moved to installable command**: The `ship` skill is now an installable command (via `somnio commands install`) instead of an auto-triggering skill. No longer auto-activates on skill trigger detection.

## [2.8.1] - 2026-07-17

### Changed

- **AI Harness & Adoption rubric — versioning is now its own dimension, not an existence gate**: In all four health-audit skills (`flutter`, `react`, `nestjs`, `python`), a harness that was present on disk but excluded by `.gitignore` scored ~14/100 — indistinguishable from a repo with no harness at all — because `git ls-files` returned empty and zeroed the *existence* half of seven dimensions before any quality could be scored. The rubric now judges existence **on disk**: dimensions 1-9 are scored on what the files actually contain, whether or not they are committed. Whether the harness is versioned is scored once, in the new **dimension 10 — Harness versioning (12 pts)**, graduated 12 (fully tracked) / 8 (tracked but a `.gitignore` pattern will silently swallow every new harness file — the grandfathered trap) / 5 (partial) / 0 (nothing tracked). When dimension 10 scores 0, Section 6 caps the section at 60 ("harness básico"), so an uncommitted harness can never read as "sólido" but is no longer collapsed to the same score as no harness — and the one-line fix (`git add` / remove the `.gitignore` line) surfaces as the highest-leverage action. The remaining dimensions were rebalanced to keep the total at 100. Evidence gathering adds one `git check-ignore -v --no-index` call (the `--no-index` flag is load-bearing — without it git stays silent on already-tracked paths, hiding the grandfathered case), staying within the ≤8-call budget. Applied identically across the shared rubric, the `harness-analyzer` subagents, the `SKILL.md` step descriptions, and the report generators/enforcers/templates.

### Fixed

- **`nestjs-health-audit` rubric drift**: `references/harness-analysis.md` had diverged from the other three stacks outside its designated stack-specific section (the in-session dispatch instruction), violating the file's own byte-identical invariant. Realigned with flutter/react/python.

## [2.8.0] - 2026-07-17

### Added

- **DORA Metrics Skill**: New `dora-metrics` skill that fetches Deployment Frequency and Lead Time for Changes per project and per repo from the GitHub API (never local git), so lead time stays accurate across merge strategies including squash merges. Reads a project-to-repos mapping from `config/projects.json`, asks for missing projects instead of guessing, and reports both metrics with process-gap warnings. Read-only: never ranks, scores, or compares projects or people. Ships with a lightweight Report Writer subagent (`model: sonnet`, parametrizable to `haiku`/`opus` on explicit request) that formats the script's JSON output via a template without interpreting it, and a `references/troubleshooting.md` guide mapping each data/measurement warning to a WHAT/HOW/WHERE-TO-FIX diagnosis, scoped strictly to setup problems, never team performance. Registered in the CLI skill registry.
- **`WorkflowSkill.assetDirectories`**: Workflow skills can now declare extra directories (e.g. `scripts/`, `config/`, `agents/`, `assets/`) copied verbatim alongside their `SKILL.md` for Claude Code `skillDir` installs, so skills backed by real executable code — not just markdown instructions — install correctly via `somnio add`/`somnio install`. Used by the new `dora-metrics` skill.

## [2.7.1] - 2026-07-16

### Added

- **`somnio run --step-timeout` flag**: New CLI flag to configure the per-step timeout in minutes (e.g., `somnio run fh --step-timeout 45`). Accepts positive whole numbers; default is 30 minutes. Non-numeric, zero, negative, or decimal values are rejected with a usage error.
- **`somnio workflow run --step-timeout` flag**: Same timeout configuration for custom workflows (e.g., `somnio workflow run my-workflow --step-timeout 60`).
- **Workflow token/cost summary**: `somnio workflow run` now prints a token consumption and cost summary box at the end of the run, matching the summary shown in `somnio run` audits.
- **Markdown agent rule installs**: Eight markdown-format agents (Codex, Augment Code, Amp, Aider, Cline, OpenCode, CodeBuddy, Qwen) now have their execution rules installed automatically via the default `somnio setup` and `somnio update` paths, not just through interactive `somnio install`.
- **Rules uninstall fallback**: When uninstalling rules from a stack whose install manifest is missing (from installs predating this version), Somnio now falls back to deleting only the known adapter files derived from the upstream repo. If the repo cannot be located, the files are left in place and a warning is logged instead of being removed silently.
- **`flutter-health-audit` state management analysis step**: The audit scored a mandatory `State Management` section and an `Architecture` section with no step producing evidence for either. A new `references/state-management-analysis.md` rubric and `state-management-analyzer` subagent (`model: mid`) now detect the state management library and pattern, and `references/repository-inventory.md` gained folder-organization and architecture analysis. Wired into both execution paths — the CLI `Rule Execution Order` (now 13 rules) and the in-session orchestrator wave dispatch.
- **`allowed-tools` block sequences are honoured**: `ContentLoader.loadPlanFrontmatter` kept only string-valued frontmatter keys, so a skill authoring `allowed-tools` as a YAML block sequence (`skills/ship/SKILL.md`) had it dropped and silently fell back to the installer's generic default — costing `ship` the `AskUserQuestion` tool its own plan calls four times. List values are now normalised to the comma-separated form.

### Fixed

- **Exit codes on install failures**: `somnio setup` and `somnio update` now exit with code 1 (ExitCode.software) when any bundle or workflow-skill install fails, instead of always exiting with code 0 on success. Fixes CI/automation detection of silent failures.
- **`somnio run <tech>-best-practices` never wrote its report**: the runner dispatched the terminal step to `executeReportGenerator` only when the rule name matched `report-generator` exactly, but all four `_plan` bundles name it `best-practices-generator`. The step fell through to the generic branch, which never reads the template or writes `reportPath`, while `_cleanPreviousRun` had already deleted the previous report — so the run destroyed a good report, wrote no replacement and exited 0 reporting success. This is the same defect 2.7.0 fixed for the health audits, shipped a second time through a different rule name; dispatch now goes through `isReportGeneratorRule` / `formatEnforcerRuleFor` in `rule_names.dart`, with an integration test asserting the real parser output for every runnable bundle.
- **Audit step counters and time attribution**: the format-enforcer result was appended to the same list the counters read, printing impossible totals like `11/10 steps`, and failed or timed-out AI steps were billed as pre-flight time in the usage summary. Counters now read a dedicated step list, and every result is classified into exactly one bucket.
- **`somnio add` generated invalid or corrupted Dart**: the registry escaper handled apostrophes only, so a description containing `$` was emitted raw into a single-quoted Dart literal and interpolated. The `dart format` gate is syntax-only and passes such a file, so a compile-broken `skill_registry.dart` was written and reported as success. Backslashes, `$` and apostrophes are now escaped (backslash first) across every generated field, and `hasConflicts` escapes before comparing so detection cannot drift from generation.
- **`somnio add` wrote Windows path separators into the registry**: auto-detected paths were emitted with the host's separator, so a Windows run injected backslash paths into checked-in source consumed on every platform. Paths are now normalised to POSIX at detection.
- **`somnio add` registered duplicate ids**: two skill directories classifying to the same bundle type produced identical ids and names, and the second install silently overwrote the first. Ambiguous detections are now rejected with a usage error, and duplicates are detected within a batch as well as against the existing registry.
- **Workflow resume was skipped when the failed step was the first one**: the resume prompt was gated on the index of the first pending step, but under wave parallelism "step 1 failed while steps 2..N succeeded" is the normal failure shape and yields index 0 — read as "no previous run". Saved progress was discarded and every completed step re-executed, overwriting good outputs. Resume is now an explicit flag gated on completed work, and the runner reconciles progress by file name rather than by index.
- **A stale output file marked a workflow step that produced nothing as successful**: the executor proves a step ran by checking its output file exists, but never cleared it first, so a file left by an earlier run satisfied the check and fed stale content to every downstream `{step_N_output}` consumer. The output is now removed before the AI is spawned.
- **An unrecognized `needs` value was silently dropped**: anything outside the recognised forms collapsed to no dependency, so a step meant to run after others joined wave 1 and ran concurrently with them. Invalid values now fail the workflow with the offending step and value named.
- **A bad dependency graph exited 64 with CLI usage text**: `WavePlanner`'s `FormatException` escaped to the arg parser's handler, so a cyclic or out-of-range graph printed usage as if the command had been typed wrong. It is now caught and reported as a workflow error (exit 70), before progress is saved.
- **A workflow with zero steps reported success**: `somnio workflow plan` and `run` now fail fast instead of printing "Workflow completed!" and exiting 0.
- **An unparseable workflow config was reported as "No config file"**: a malformed config was indistinguishable from a missing one, misattributing the cause of a defaulted model mapping. The two cases are now distinct and a parse failure is an error.
- **AntigravityTransformer never installed a bundle's `agents/` directory**: six workflows' first instruction is to read `<skill>/agents/orchestrator.md`, but the transformer emitted only `references/`, the template and the plan — so every orchestrator entry point dangled. Agent files are now emitted and their paths rewritten to the installed location, in both the prefixed and bare (`agents/x.md`) forms the shipped workflows use.
- **AntigravityTransformer left the report template path unrewritten**: `assets/report-template.md` stayed relative in workflow content while `references/` paths were rewritten, so the generator step pointed at a path that does not exist under the install root.
- **Installers discarded the authored `SKILL.md` frontmatter**: both `ClaudeTransformer` and `AgentInstaller` rebuilt `description` from the registry's short display string, dropping the `Use when …` / `Triggers on: …` clauses that drive skill auto-activation. All 16 skills diverged. The authored description now wins, with the registry as fallback.
- **Emitted frontmatter broke on unusual authored values**: a description containing `: ` was parsed as a nested mapping key, and a literal (`|`) block's newlines truncated the value at its first line — the form `skills/optimize-claude-config/SKILL.md` authors. A new `yaml_frontmatter.dart` folds descriptions into a `>-` block and quotes single-line values such as `allowed-tools` only when the plain form would be misparsed, so existing output is unchanged.
- **`workflow-builder`'s `references/` was never installed**: its plan links to `references/plan.md` and `references/run.md`, which `WorkflowSkill` had no concept of. Workflow skills can now declare a references directory; `skillDir` installs them as siblings and the flat formats append them inline.
- **Work-log hook dropped entries from concurrent projects**: the Stop hook's 5-second debounce was keyed on a single global per-day log file, so a second project logging within 5 seconds of the first was silently discarded — while two turns of the *same* session 1 second apart both wrote, which is the case the debounce existed to prevent. It is now keyed per session, so it suppresses the case it must and permits the case it must not.
- **`optimize-claude-config`'s `allowed-tools` was a space-separated blob**: `Bash Read Edit Write` instead of the comma-separated form all ten sibling skills use. Under a comma-splitting parser this grants none of the four declared tools. The file ships verbatim through the marketplace plugin symlink, and — since installers now re-emit the authored value — through `somnio install` as well.

- **`somnio uninstall` left Cursor execution rules behind**: `~/.cursor/somnio_rules/` was never removed, because Cursor was excluded from the only cleanup path that deletes execution rules. It is now removed like every other agent's.
- **`somnio uninstall` left Claude skills behind**: cleanup iterated a hardcoded skill list that had drifted from `SkillRegistry`, so `python-health-audit`, `python-best-practices`, `dart-model-from-json`, `optimize-claude-config` and the legacy `somnio-rh` / `somnio-rp` were never removed from `~/.claude/skills/`. The list is now derived from the registry, so new skills are covered automatically.
- **`somnio uninstall` skipped `~/.agents/skills/`**: skills.sh's canonical location was only cleaned when `~/.claude/skills/` also existed, so it leaked whenever the symlinks were already gone. Both locations are now cleaned independently.

### Removed

- **`somnio install --force` flag**: Removed the `--force` flag from the `somnio install` command. The flag was documented but never implemented — `somnio install` always overwrote files regardless of the flag. Removing it removes a misleading flag but changes no actual behavior.

### Security

- **Shell command injection via `.nvmrc` in the NestJS pre-flight**: `_readNodeVersion` returned the file's contents with only `.trim()` applied and interpolated them straight into a `bash -c` script, so auditing an untrusted repo whose `.nvmrc` contained shell metacharacters executed them with the invoking user's privileges — before any AI step and before the user approved anything, while the pre-flight reported PASSED. Node version specifiers are now validated at read time against a strict allowlist (`18`, `v18.17.0`, `lts/*`, `lts/iron`, `node`, `stable`), rejecting anything else with a warning. Validating at the source covers every consumer of the value.

## [2.7.0] - 2026-07-14

### Added

- **AI Harness & Adoption audit section**: All four health audits (`flutter-health-audit`, `nestjs-health-audit`, `python-health-audit`, `react-health-audit`) now score a 9th dimension — `CLAUDE.md`, `.claude/rules/`, `settings.json` permissions and hooks, custom agents, commands/skills, the pre-push git hook, advanced orchestration, and lifecycle/versioning — via a new `harness-analyzer` subagent (`model: mid`) and shared `references/harness-analysis.md` rubric (100 points across 9 dimensions, existence + quality split). Weighted at 0.10, with the existing 8 sections rescaled to sum to 0.90.

### Fixed

- **Runner report-generator dispatch (Phase 0)**: `somnio run` compared `step.ruleName.endsWith('_report_generator')` against rule names that are always hyphenated (`report-generator`), so the comparison never matched — `executeReportGenerator()` and the follow-on format-enforcer pass were unreachable, and every audit silently skipped enforcement. Fixed to compare against the exact rule name via a new `kReportGeneratorRuleName` / `kReportFormatEnforcerRuleName` constant.
- **Runner pre-flight artifact lookup (Phase 0)**: pre-flight artifacts were written with an underscore-joined `<techPrefix>_<rule_name>` key but looked up by bare rule name, so `flutter`/`nestjs`/`security` pre-flight steps (tool install, version checks, etc.) never matched their cached artifact and were always re-executed through the AI instead of reusing the deterministic pre-flight result. Fixed via a new pure, tested `preflightKey()` helper in `cli/lib/src/runner/rule_names.dart`, used at all three lookup sites in `run_command.dart`.
- **Rubrics no longer hardcode invoker-specific artifact paths**: the shared `references/` rubrics of the four health audits hardcoded the in-session artifact path (e.g. `reports/.artifacts/flutter_health/step_07_harness_analysis.md`), contradicting the CLI runner's own path convention (`step_{plan-index}_{rule-with-hyphens}.md` per `_artifactPath()`) when run via `somnio run`. Rubrics now defer to the path the invoker names; report generators locate the coverage/harness artifacts by glob (`step_*_test?coverage.md`) instead of an exact filename.
- **`SOMNIO_ARTIFACT_FILE` exported to step processes**: `StepExecutor` now exports the step's artifact path as the `SOMNIO_ARTIFACT_FILE` environment variable when spawning the AI CLI, so bash scripts embedded in rule files (e.g. the Python coverage runner) resolve the CLI's artifact path deterministically instead of relying on the model substituting it. In-session dispatch leaves the variable unset and falls back to the Dispatch Table path.

## [2.6.0] - 2026-06-04

### Added

- **Python Health Audit Skill**: New `python-health-audit` skill (`somnio-ph` / `ph`) that performs a comprehensive Python Project Health Audit. Analyzes tech stack, architecture, API/interface design, data layer, testing, code quality, CI/CD, and documentation. Produces a Google Docs-ready report with section scores and weighted overall score.
- **Python Best Practices Skill**: New `python-best-practices` skill (`somnio-pp` / `pp`) that runs a micro-level Python code quality audit. Validates code against live GitHub standards for typing, code style, function design, data validation, error handling, module structure, and testing. Produces a detailed violations report with prioritized action plan.
- **Python agent rules stacks**: Added `django`, `fastapi`, `flask`, and `python` to the `AgentRuleRegistry.stacks` list, enabling `somnio rules install` to target Python and its major frameworks alongside the existing Flutter/NestJS/React stacks.
- **Multi-model subagent orchestration**: All nine audit skills now fan out into a per-skill orchestrator + tiered analysis subagents (`cheap`/`mid`) + a dedicated frontier-tier report-writer, concentrating premium inference on the single user-facing report.
- **Portable model-tier convention**: Added the provider-neutral `cheap`/`mid`/`frontier` model-tier convention for audit `agents/*.md`, backed by a `modelTiers` map and a `resolveTier(...)` helper on `AgentConfig` that resolves tiers to per-agent model IDs (populated for Claude, Cursor, Gemini, Codex, Augment, and Qwen).
- **Subagent bundling/install**: Each in-scope skill's `agents/` directory is now bundled (via `SkillBundle.agentsDirectory` + `ContentLoader.loadAgentFiles`) and, for the Claude skill-dir install format, written under `<skill>/agents/` with each subagent's `model: <tier>` frontmatter resolved to the target agent's concrete model ID at install time; non-skill-dir formats skip `agents/` (no native subagent-dispatch surface).

### Changed

- **Retiered audit subagents**: Audit skills are retiered so mechanical scanners run on the cheap tier while synthesis runs on the frontier tier, concentrating premium inference on the single user-facing report.
- **`somnio run` per-step tiers**: `somnio run` now captures an optional per-step model tier (`{model: cheap|mid|frontier}` on a Rule Execution Order step) and resolves it via each agent's `modelTiers` before executing that step, with graceful fallback to `defaultModel` for agents lacking distinct tiers; the existing `fallbackModel` quota-retry behavior is preserved.

## [2.5.0] - 2026-05-30

### Added

- **Interactive install wizard**: `somnio install` now lets you pick which agents and skills to install via an arrow-key + spacebar menu instead of installing everything. New `--all-skills` flag installs every skill without prompting, and `--skills <ids>` installs a specific comma-separated subset (skips the wizard). When there is no interactive terminal (CI, pipes) it falls back to installing all skills so automation never hangs.
- **`somnio update` skill selection**: After updating the CLI, `update` now opens the same agent/skill wizard instead of silently reinstalling everything. Non-interactive runs (CI, pipes) still reinstall all skills, and `--all-skills` forces that behavior in a terminal.
- **Dart Model from JSON Skill**: New standalone `dart-model-from-json` skill that generates Dart model classes from a JSON structure using `json_annotation` and `equatable` (`copyWith`, `fromJson`, `toJson`, Equatable props; handles nested objects and arrays). Registered in the CLI skill registry.
- **Optimize Claude Config Skill**: New standalone `optimize-claude-config` skill that audits and optimizes a repo's Claude Code configuration so path-scoped rules load lazily and `CLAUDE.md` stays a lightweight index. Maps the real project tree (`git ls-files`) to validate every glob, migrates rule frontmatter to the native lazy-load `paths:` form, flags stale/over-broad globs, slims redundant `CLAUDE.md` content, and installs the read-not-create `PreToolUse(Write)` hook. Idempotent and conservative; supports `--audit-only` and an optional path argument. Stack-agnostic (requires `git` + `python3`). Registered in the CLI skill registry.
- **Flutter Rules**: Added `code-patterns`, `layout`, and `ui-theming` rules under `agent-rules/rules/flutter/`.
- **Test coverage**: Added a comprehensive unit-test suite (~21 new/extended test files, 379 tests) covering transformers, agents, content loaders, installers, runner, workflow, and utils. Every non-excluded source file under `cli/lib/` now has **100% line coverage**.

### Changed

- **Coverage gate (`pre-push`)**: The hook now enforces the threshold **per file** instead of as an aggregate average, and runs `format_coverage --check-ignore` so files marked `// coverage:ignore-file` (entrypoints, command shells, interactive prompts, and process-spawning orchestrators) are excluded from the calculation. It lists every offending file when the gate fails.
- **Interactive menus**: Migrated all selection prompts (`install`, `add`, `workflow`) from `mason_logger` to `interact_cli` with a Somnio-branded theme. The new menus redraw with relative cursor movement, fixing the jumping / duplicated-line rendering glitches the previous prompts showed when the list reached the bottom of the terminal.
- **Agent Rules**: Refactored flutter, nestjs, and react rule content across stacks and regenerated all tool adapters (Claude, Cursor, Windsurf, Copilot, Codex, Antigravity).
- **Docs**: Updated `docs/agent-rules.md` and the Cursor/Antigravity adapter READMEs to reflect the current flutter rule set.
- **flutter-best-practices Skill**: Updated standards references to point at `code-patterns` instead of the removed `dart-model-from-json` rule.

### Removed

- **Flutter Rule**: Removed `agent-rules/rules/flutter/dart-model-from-json.md`; its functionality now lives in the `dart-model-from-json` skill.

## [2.4.0] - 2026-05-26

### Added

- **Work-Log Hook**: New `hooks/work-log-stop.sh` script (portable, version-controlled) that appends a Haiku-generated 2-3 sentence summary of each Claude Code session turn to `~/.work-log/YYYY-MM-DD.md`. Logs root repo + worktree name (`mini-meta-repo/refactor-flutter_http`) so entries map cleanly to Clockify projects.
- **CLI `somnio hooks`**: New command to opt-in install the work-log Stop hook — copies the script to `~/.claude/hooks/`, makes it executable, and merges the Stop hook entry into `~/.claude/settings.json`. Idempotent; supports `--force` and `--verbose`.
- **Clockify log-based mode**: `clockify-tracker` skill now supports a second mode triggered by "use logs" / "usa los logs". Reads `~/.work-log/` daily files, maps repos to Clockify projects via `~/.clockify-prefs.json` (persisted), handles multi-project days with user-defined hour splits, generates 2-sentence executive summaries per entry, and shows a full preview before posting.
- **Docs**: Added `docs/work-log-stop-hook.md` explaining the hook design, setup, and relation to Clockify.

### Changed

- **Work-Log Hook**: Hook now logs the root git repo name instead of the worktree directory name, and appends the worktree name as a suffix (`root/worktree`) for traceability. Uses `which claude` instead of a hardcoded binary path for portability.
- **`clockify-tracker` command**: Updated description to document both manual mode (unchanged) and the new log-based mode.

## [2.3.0] - 2026-05-12

### Added

- **Agent Rules**: Multi-tool adapter system with rule files for Claude, Codex, Copilot, and Windsurf across functions and TypeScript stacks
- **Agent Rules**: Canonical rule sources under `agent-rules/rules/` for functions architecture, functions testing, and TypeScript best practices
- **Ship Skill**: New `ship` skill for automated PR workflow
- **Skills**: Report templates (`report-template.md`) added to all audit and best-practices skills (Flutter, NestJS, React, Security)

### Changed

- **CLI**: Updated `add`, `rules`, and `run` commands, registries, transformer, and scaffold generator to support the new agent-rules adapter system
- **Skills**: Updated SKILL.md files and references for flutter-best-practices, flutter-health-audit, nestjs-best-practices, nestjs-health-audit, react-best-practices, react-health-audit, and security-audit

### Removed

- **Plugins**: Removed legacy plugins — `engineering-management`, `marketing`, and `operations`

## [2.2.0] - 2026-04-16

### Added

- **Agent Rules**: Per-stack rule installs — Claude modular layout support with separate files per stack (Flutter, NestJS, React) instead of a single merged `CLAUDE.md`
- **Agent Rules**: `somnio rules uninstall` now cleans up all installed rule files
- **Engineering Management**: 10 new external service connectors for the engineering management plugin

### Changed

- **Health Audits**: Improved installation logic with stricter execution discipline and parallelization for faster audit runs
- **Agent Rules**: Migrated code generation script from shell to Python; generated outputs are now gitignored

### Fixed

- **CLI**: Fixed Antigravity skill installation and registered missing skills
- **Flutter Health Audit**: Enforced per-section coverage breakdown in the Testing section of the report

## [2.1.1] - 2026-03-25

### Fixed

- **Rules Install**: Fixed agent detection not finding Cursor (via `/Applications/Cursor.app`) or Antigravity (via `agy`/`antigravity` binaries) — detection now checks all methods: binary, detectionBinaries, detectionPaths, and installPath fallback
- **Rules Install**: Fixed screen reprinting/flickering when navigating the agent selection with arrow keys — detection table no longer renders above the interactive picker
- **Rules Install**: Fixed Claude adapter (`CLAUDE.md`) not found on git-based installs — file was not tracked in git
- **CLI**: Fixed `version.dart` version constant out of sync with `pubspec.yaml` (was stuck at `2.0.0`)

## [2.1.0] - 2026-03-25

### Added

- **Agent Rules**: New `somnio rules` CLI command with `install` and `status` subcommands for multi-agent coding rules management
- **Agent Rules**: Coding standards for NestJS, Flutter, and React with adapters for Claude, Cursor, Windsurf, Copilot, Codex, and Antigravity
- **Clockify Tracker**: New `clockify-tracker` skill with Clockify REST API integration for time tracking
- **Clockify Tracker**: New `clockify-tracker` command to expose the skill via CLI

### Changed

- **Plugins**: Renamed `plugins/developer` to `plugins/development` across all references and documentation

### Fixed

- **CLI**: Fixed `plan_parser` command handling and improved argument resolution
- **CLI**: Added `plan_parser` unit and integration tests for better reliability

## [2.0.0] - 2026-03-25

### Added

- **Plugin Architecture**: Native Claude Code plugin support with `.claude-plugin/` structure and `plugin.json` manifests
- **Workflow System**: Custom workflow system for multi-step, multi-model AI task orchestration
- **Git Skills**: New git-related skills including `git-commit-format` and `git-branch-format`
- **Marketing Plugin**: New `somnio-marketing` plugin with content strategy, ASO audits, and campaign analysis skills
- **Operations Plugin**: New `somnio-operations` plugin for user stories, backlog management, and project workflows
- **Engineering Management Plugin**: New `somnio-engineering-management` plugin with performance reviews and HandShake acknowledgement generation
- **Report Metadata**: Metadata fields (model, timestamp, agent version) injected into health audit reports

### Changed

- **Architecture**: Complete refactor to Agent Skills plugin architecture — skills are now distributed as Claude Code plugins (breaking change)
- **CLI**: Migrated from `skills.sh` shell scripts to structured Dart-based plugin installer
- **Multi-Agent Registry**: Data-driven multi-agent registry supporting 17 agents across all audit types

## [1.0.9] - 2026-02-27

### Added

- **Health Audit Reports**: Code Coverage field in Testing section (below Score)
- **Flutter**: Overall coverage (lib + packages) for single app; per-app overall for monorepo (apps/)
- **NestJS**: Total project coverage aggregated from lcov.info and coverage-summary.json
- **CLI preflight**: Automatic Code Coverage computation and injection into test_coverage artifacts

### Changed

- **Flutter test coverage**: Mandatory Code Coverage output in COVERAGE OVERVIEW
- **NestJS test coverage**: Mandatory Code Coverage output with lcov/coverage-summary parsing
- **Report templates**: Testing section includes Code Coverage placeholder
- **Report generators**: Extract Code Coverage from test_coverage artifact for Testing section

## [1.0.8] - 2025-02-26

### Added

- **Security Audit**: New `security_dependency_age.yaml` rule to detect outdated and deprecated packages per ecosystem
- **Security Audit**: New `security_gitleaks.yaml` rule for git history secret scanning with install recommendation
- **Security Audit**: New `security_sast.yaml` rule for static application security testing
- **Security Audit**: New `security_trivy.yaml` rule for container and filesystem vulnerability scanning

### Changed

- **CLI `somnio run`**: Added Gemini model support (`gemini-3-flash-preview`, `gemini-3-pro-preview`, `gemini-3.1-pro-preview`)
- **Security Audit**: Enhanced `security_dependency_audit.yaml` with improved vulnerability detection
- **Security Audit**: Updated `security_file_analysis.yaml` with expanded sensitive file checks
- **Security Audit**: Refined `security_gemini_analysis.yaml` for Gemini CLI integration
- **Security Audit**: Improved `security_report_format_enforcer.yaml` and `security_report_generator.yaml`
- **Security Audit**: Expanded `security_secret_patterns.yaml` with additional secret detection patterns
- **Security Audit**: Updated `security_tool_installer.yaml` with new tool support (Trivy, Gitleaks)
- **Security Audit**: Updated `security.plan.md` and workflow with new modular execution steps
- **Flutter/NestJS**: Updated `best_practices.plan.md` in both plans

### Fixed

- **Health audit follow-up**: When user responds YES/Y after a health audit, Best Practices and Security Audit are now actually executed instead of only showing the command
- **Health audit follow-up**: Extended prompt to suggest both Best Practices Check and Security Audit (previously only suggested Security Audit)
- **Health audit follow-up**: Per-bundle artifacts and report paths to avoid overwriting when running sequential audits
- `.gitignore` updates for security audit artifacts

## [1.0.7] - Previous

- Add security audit plan and Gemini model updates (#30)
- Interactive CLI selection and model validation for somnio run (#29)
- Improved banner using company colors (#28)
- NestJS Antigravity Workflows (#27)
- Setup command for AI CLI install (#26)
- Cursor CLI Support (#25)
