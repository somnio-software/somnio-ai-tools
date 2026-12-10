# Static Runner

> The fixed POSIX `sh` script the Terraform health audit uses to run
> `terraform` or `tofu`, and `tflint`, statically (no backend, no state, no
> plan or apply): it finds the root modules, checks formatting, validates and
> lints them in a throwaway copy of the repository, with a scrubbed
> environment that carries no cloud credential, and it never plans, applies,
> or touches state. It is not a step of its
> own: every step that needs a tool extracts it with the command below and
> calls it. Never retype or edit it during an audit.

---

## Trust boundary

`init -backend=false` downloads providers and modules and `validate` loads
(starts) the provider plugins. They run
locally with the user's permissions, inside a temporary `HOME` and without
cloud credentials, but they are not sandboxed. Run the audit only on
repositories you trust. On a repository you do not trust, call only `tools`,
`roots` and `fmt` (none of them downloads or starts a provider or plugin) and
record the `validate` and `tflint` steps as `NOT_RUN` with reason
`untrusted_repository`.

## Extraction

Run this from the audited repository's root, with the placeholder replaced by
the path of this file (`static-runner.md`, in the same directory as the
reference file of the step you are on). It refuses a symlinked `reports`,
`reports/.artifacts`, `reports/.artifacts/terraform-health-audit` or target
file, creates the directory, and rewrites the script fresh every time. It
writes to a temporary file next to the target and moves it into place, so a
second extraction running at the same time never leaves a half-written script.
The command calls `awk`, `mkdir`, `mv`, `rm` and `sh` by absolute path (they
exist there on macOS and on Debian and Ubuntu), so an executable of the same
name on the caller's `PATH` or in the repository is never run; `test`, `[` and
`trap` are shell builtins:

```sh
( set -eu; src="<path of static-runner.md>"; d=reports/.artifacts/terraform-health-audit
  for p in reports reports/.artifacts "$d" "$d/tf-static.sh" "$d/tf-static.sh.$$"; do
    if [ -L "$p" ]; then echo "$p is a symlink; remove it and extract again" >&2; exit 1; fi
  done
  /bin/mkdir -p "$d"
  trap '/bin/rm -f "$d/tf-static.sh.$$"' EXIT
  /usr/bin/awk '/^<!-- tf-static\.sh:begin -->$/ {m=1; next} /^<!-- tf-static\.sh:end -->$/ {m=0} m && /^```/ {next} m' "$src" > "$d/tf-static.sh.$$"
  /bin/mv -f "$d/tf-static.sh.$$" "$d/tf-static.sh"
  test -s "$d/tf-static.sh" && /bin/sh -n "$d/tf-static.sh" )
```

Then call a subcommand from the same root:

```sh
/bin/sh reports/.artifacts/terraform-health-audit/tf-static.sh <subcommand>
```

Never retype or edit the script, and never call `terraform`, `tofu` or
`tflint` directly: every call goes through the script, which is the only
place the credential scrubbing lives. If the extraction fails, stop and
report it.

## Subcommands

Run from the audited repository's root. Anything else, or no subcommand,
prints the usage to stderr and exits 2 without running any binary (`plan`,
`apply`, `state`, `test`, `import`, `destroy`, `refresh`, `console`,
`output`, `workspace`, `login`, `taint` and `force-unlock` are all just
unknown). A data outcome, including a failed tool, exits 0; only misuse (2)
or an internal failure exits non-zero.

- `tools` prints `key=value` lines: `terraform`, `tofu`, `tflint` and
  `terraform_docs` as an absolute path, `NOT_INSTALLED` or
  `NOT_RUN:<manager>` (`mise`, `asdf`, `tenv` or `tfenv`: a version-manager
  shim or proxy, which the script never executes), each followed by its
  `*_version` (`x.y.z` or `unknown`), then `engine=terraform|tofu|none`.
  `terraform-docs` is reported by presence only: it is never executed, so
  `terraform_docs_version` is always `unknown`. Terraform is the engine
  unless the repository pins OpenTofu (a `.opentofu-version` file or any
  `*.tofu` or `*.tofu.json` file, looked for in the copy described under the
  safety contract, so a file the copy leaves out never pins it); then only
  `tofu` can be the engine, and `none` when it is missing. An engine binary that is present but whose `version` call fails
  (non-zero exit or no version number) is unusable: its `*_version` is
  `unknown`, `engine_note=<name>_version_failed` is printed, and the other
  engine is used when the pin rule allows it. `engine` always names the
  engine the other subcommands will use.
- `roots` lists the root modules, one per line, relative with `./` stripped
  (`.` for the repository root). A root is a directory with `*.tf`,
  `*.tf.json`, `*.tofu` or `*.tofu.json` files that has a `backend "` or
  `cloud {` block, or that no other directory calls as a local module
  (the `source = "./..."` or `"../..."` of a `module` block only, a literal
  string, every module block on a line, so one-line module blocks and compact
  `.tf.json` are read in full). A `provider "` block alone does not make
  a root: a module that declares one but is called by another directory is a
  child module. A `source` whose `../` climbs above the repository root calls
  nothing in it, and names are compared byte by byte (C locale), so a name
  that is not valid UTF-8 is read like any other. Roots are read from the
  staged copy (see the safety contract), so a symlinked file is never
  followed and a path holding a newline or a carriage return is refused
  (`REFUSED: ...` line, on stderr for `roots`). `.git`, `.terraform`,
  `.terragrunt-cache`, `node_modules` and `vendor` are skipped at any depth,
  and so is the repository's top-level `reports` directory (a nested
  `modules/reports` is scanned).
  Order: backend roots, then the rest, each group sorted with `LC_ALL=C`.
- `fmt` runs `<engine> fmt -check -list=true -recursive` in the copy and
  prints only the relative names of the files that need formatting (first 100,
  never a diff or file content), then
  `fmt_status=clean|unformatted|not_run:<reason>`.
- `validate` takes the first 10 roots from `roots` (the rest print as
  `status: not_run reason: limit`), makes one copy and one shared plugin
  cache, and per root runs `init -backend=false -input=false -no-color` then
  `validate -json -no-color`. Each root prints
  `== root: <r> status: ok|invalid|init_failed|not_run reason: <short>`
  followed by the validate JSON, or by the last 20 lines of the init output
  when init failed. An init that fails on credentials or a private module,
  registry or repository is `not_run` with reason `private_source_or_auth`;
  nothing is retried with credentials. The last line is
  `providers_downloaded=<host/namespace/type@version list, or none>`.
- `tflint` lints the same first 10 roots in the copy, always with an explicit
  `--config` pointing at a runner-owned empty configuration. Repository TFLint
  rules and plugins are not applied: `.tflint.hcl` and `.tflint.json` are
  never copied, `tflint --init` never runs, and only TFLint's bundled
  default rules run. Exit 0 is `clean`, exit 2 (findings) is `issues`,
  anything else (exit 1: error or configuration failure) is `failed`. A root
  that holds any `*.tofu` or `*.tofu.json` file, or calls a local module
  directory (transitively) that does, is `not_run` with reason `tofu_files`,
  whichever engine is installed: TFLint reads only `.tf` and `.tf.json`, so it
  would skip the OpenTofu files (and lint a `.tf` file a same-named `.tofu`
  file overrides) and report a clean result for code it never read. The search
  follows at most 50 directories; when more are reachable and none of the 50
  holds a `.tofu` file, the root is `not_run` with reason `module_limit`
  instead of linted (the 50 count the root directory too). The search runs
  only when the copy holds a `*.tofu` or `*.tofu.json` file, so a
  pure-Terraform repository is linted as usual and never gets `module_limit`.
  Only the `source` of a `module` block counts as a local module call; a
  `source = "./x"` in `locals` or any other block does not. Each
  root prints `== root: <r> status: clean|issues|failed|not_run reason: <short>`
  and the compact findings, or the last 20 lines of a failure.

Every subcommand that reads the copy (`roots`, `fmt`, `validate`, `tflint`)
starts with the copy's note lines, before its own output (on stderr for
`roots`, so its stdout stays the list of roots):

- `symlinks_removed=<n>`: symlinks left out of the copy.
- `unreadable_skipped=<n>`: the directories that cannot be read and searched
  (the repository root included) plus the unreadable files outside those
  directories, all left out; a file inside an unreadable directory is not
  counted again. Everything below such a directory is missing from the audit.
  A path removed after the walk listed it is left out and not counted.
- `REFUSED: <n> path(s) containing a newline or a carriage return were left
  out of the copy`: printed only when there are such paths.

A step that reads these lines reports `unreadable_skipped` above 0 or a
`REFUSED` line as reduced coverage, never as a clean pass.

## Safety contract

- No credential reaches a tool. Every binary runs through one function that
  starts it, by its canonical absolute path, with `env -i` and only fixed
  variables: a `PATH` of exactly `/usr/bin:/bin:/usr/sbin:/sbin` (the binary's
  own directory is not added), a `HOME` inside the temporary
  directory, `TF_CLI_CONFIG_FILE=/dev/null`, the automation and no-prompt
  switches, a git and ssh configuration that reads nothing and asks for
  nothing, the version-manager auto-install switches set to `false`, a
  `TFLINT_PLUGIN_DIR` inside the temporary directory, and the cloud metadata
  endpoints disabled or pointed at a closed port. `AWS_*`,
  `GOOGLE_*`, `ARM_*`, `AZURE_*`, `TF_TOKEN_*`, `TF_VAR_*`, `GITHUB_TOKEN`,
  `SSH_AUTH_SOCK` and `KUBECONFIG` are not in it.
- The repository is never the working directory and is never written. The
  binaries run inside a copy of the working tree (without `.git`,
  `.terraform`, `node_modules`, `vendor`, `.terragrunt-cache`, `.tflint.d`,
  `terraform.d`, the top-level `reports`, and, matched without regard to case,
  `.env*` (so `.envrc` and `.env.prod` too), `*.tfvars*` (`*.example` and
  `*.sample` names stay), `*.tfstate*`, `*.pem`, `*.key`, `*.p12`, `*.pfx`,
  `id_rsa*`, `id_ed25519*`, `id_ecdsa*`, `id_dsa*`, `.netrc`,
  `.git-credentials`, `*.jks`, `*.ppk`, `.terraformrc`, `terraform.rc`,
  `credentials.tfrc.json`, `.tflint.hcl` and `.tflint.json`; any directory
  named `.env`, `.env.*`, `.env-*`, `.env_*`, `.envs`, `.envs.*`, `.envs-*`
  or `.envs_*` (any case; a plain-word name such as `.environments` is
  copied) is left out whole; and without every symlink and any path holding
  a newline or a carriage return) in a `mktemp -d` directory outside the
  repository, removed on exit, hangup, interrupt and termination. A
  file matching those names is never listed or archived, so it never reaches
  the temporary directory; every other readable file is copied, whatever it
  holds (a secret in a file with another name is copied into the private
  temporary directory). Files, and directories that cannot be read and
  searched, are skipped and counted as `unreadable_skipped=N`. The copy is
  built by `tar` with `--no-recursion` from the file list (not run for an empty
  list, which gives an empty copy; GNU tar needs 1.29 or newer for
  `--verbatim-files-from`, else the runner stops with one error line), and the build
  fails, copying nothing, when `tar` reports anything but a file that
  changed or vanished while it was read, or when the archive does not hold
  the listed files. A `TMPDIR` inside the repository is refused before
  anything is created in it.
- Only these invocations exist: `<engine> version`, `<engine> fmt -check`,
  `<engine> init -backend=false -input=false`, `<engine> validate`,
  `tflint --version` and `tflint` itself (no `--init`). `terraform-docs`
  is never executed. `init` never runs without `-backend=false`, so no
  backend is configured and no state is read. There is no code path for
  `plan`, `apply`, `state`, `test`, `import`, `destroy` or any other
  subcommand.
- The copy is the only thing read: root discovery, `fmt`, `validate` and
  `tflint` use it, symlinks are never copied (`symlinks_removed=<n>` counts
  them and is printed), and each root's physical path is checked to lie under the copy
  before a tool starts there (else `not_run` with reason `outside_copy`).
  `fmt` never prints a diff or source text, only file names.
- The caller's `PATH` is used only to look up `terraform`, `tofu`,
  `tflint` and `terraform-docs`. From the start of the script every other
  utility (`tar`, `find`, `sed`, `awk`, `git`, `ssh` and the rest) is resolved
  from `/usr/bin:/bin:/usr/sbin:/sbin`, so an executable placed on the caller's
  `PATH` or in the repository is never run by the staging code or by a child
  process. Because a child process sees only those system directories, the
  `git` and `ssh` that fetch module sources are the ones found there; a `git`
  installed outside them makes a git module source fail, which is reported as a
  failed or `not_run` init, never as a wrong pass.
- Binaries are resolved with `command -v` on that caller `PATH`,
  canonicalized (every symlink component resolved) and run by that absolute
  path. A binary whose canonical path lies inside the audited repository, or
  that cannot be resolved, is reported as `NOT_INSTALLED` with a line on
  stderr. Shim detection looks at the canonical path and every hop. A path (or symlink target) under an `asdf`,
  `mise`, `tenv` or `tfenv` shim or proxy directory is not executed: it is
  reported as `NOT_RUN:<manager>` (a version-manager shim or managed
  install; not executed by design), and nothing is ever installed or
  switched.
  Detection is by the managers' default path layout (for asdf, a `.asdf/shims`
  or `asdf/shims` directory); a manager directory relocated elsewhere (for
  example through `ASDF_DATA_DIR`) is not recognised and its binary runs as a
  plain binary.
- Binaries committed to the audited repository do not run. The copy leaves
  out `.tflint.d`, `terraform.d`, `.tflint.hcl`, `.tflint.json`,
  `.terraformrc`, `terraform.rc` and `credentials.tfrc.json`, and
  `TFLINT_PLUGIN_DIR` points at an empty directory in the temporary directory.
  TFLint always runs with the runner-owned empty `--config`, so a repository
  configuration (`plugin_dir`, plugin blocks, rules) is never parsed or
  applied. TFLint may start its own bundled ruleset plugin; no plugin from the
  repository is installed or started, and `tflint --init` never runs.
- "Static" means no backend, no state and no plan or apply; it does not
  mean network-free. `init` downloads public providers and modules without
  credentials, and `validate` starts the provider binaries to read their schemas, so the
  audited repository's provider and module choices do run code from the
  registries. A private module, registry or
  provider makes `validate` `not_run`, never a retry with credentials, and an
  audit must record that as unvalidated rather than as clean.

<!-- tf-static.sh:begin -->
```sh
#!/bin/sh
# Static Terraform/OpenTofu/tflint runner for the terraform-health-audit skill.
# Run from the audited repository's root: tf-static.sh tools|roots|fmt|validate|tflint
# Only version, fmt -check, init -backend=false and validate (and tflint's
# --version and lint) exist here. Every binary runs in a temporary
# copy of the tree under a scrubbed environment.
set -eu

# The caller's PATH is kept only to find terraform, tofu, tflint and
# terraform-docs; every other utility comes from the trusted system dirs.
USER_PATH=$PATH
PATH=/usr/bin:/bin:/usr/sbin:/sbin
export PATH

ROOT_LIMIT=10
BACKEND_RE='(^|[[:space:]])backend[[:space:]]+"|(^|[[:space:]])cloud[[:space:]]*\{|"backend"[[:space:]]*:|"cloud"[[:space:]]*:'

usage() {
  echo 'usage: tf-static.sh tools|roots|fmt|validate|tflint' >&2
}

case ${1:-} in
  tools | roots | fmt | validate | tflint) ;;
  *) usage; exit 2 ;;
esac
if [ "$#" -ne 1 ]; then usage; exit 2; fi
cmd=$1

repo_real=$(pwd -P)

# Name of the version manager a path belongs to; empty when none.
mgr_of_path() {
  case $1 in
    */.asdf/shims/* | */asdf/shims/*) echo asdf ;;
    */mise/shims/* | */.local/share/mise/* | */.mise/*) echo mise ;;
    */.tenv/* | */tenv/*) echo tenv ;;
    */.tfenv/bin/* | */tfenv/*/bin/*) echo tfenv ;;
  esac
}

# Name of the version manager when the path, its physical (parent-resolved)
# form, or any symlink hop of it is a shim or proxy; empty when none, and
# "unresolved" when the chain is too long to follow.
manager_of() {
  cur=$1
  hops=0
  while [ -n "$cur" ] && [ "$hops" -lt 10 ]; do
    m=$(mgr_of_path "$cur")
    if [ -n "$m" ]; then echo "$m"; return 0; fi
    pd=$(cd -P "$(dirname "$cur")" 2>/dev/null && pwd -P) || pd=
    if [ -n "$pd" ]; then
      cur=$pd/$(basename "$cur")
      m=$(mgr_of_path "$cur")
      if [ -n "$m" ]; then echo "$m"; return 0; fi
    fi
    if [ ! -L "$cur" ]; then return 0; fi
    next=$(readlink "$cur") || { echo unresolved; return 0; }
    case $next in
      /*) ;;
      *) next=$(dirname "$cur")/$next ;;
    esac
    cur=$next
    hops=$((hops + 1))
  done
  echo unresolved
  return 0
}

# Prints the physical path of $1 with every symlink component resolved;
# fails when the chain cannot be resolved.
canon_path() {
  cp_cur=$1
  cp_hops=0
  while [ "$cp_hops" -lt 20 ]; do
    cp_dir=$(cd -P "$(dirname "$cp_cur")" 2>/dev/null && pwd -P) || return 1
    cp_cur=$cp_dir/$(basename "$cp_cur")
    if [ ! -L "$cp_cur" ]; then printf '%s\n' "$cp_cur"; return 0; fi
    cp_next=$(readlink "$cp_cur") || return 1
    case $cp_next in
      /*) cp_cur=$cp_next ;;
      *) cp_cur=$cp_dir/$cp_next ;;
    esac
    cp_hops=$((cp_hops + 1))
  done
  return 1
}

is_path() {
  case $1 in
    /*) return 0 ;;
  esac
  return 1
}

# Prints an absolute canonical path, NOT_INSTALLED, or NOT_RUN:<manager>. A
# binary that cannot be canonicalized or that lives inside the audited
# repository is treated as not found.
resolve() {
  found=$(PATH=$USER_PATH; command -v "$1" 2>/dev/null) || found=
  if ! is_path "$found"; then echo NOT_INSTALLED; return 0; fi
  mgr=$(manager_of "$found")
  if [ -n "$mgr" ]; then echo "NOT_RUN:$mgr"; return 0; fi
  real=$(canon_path "$found") || real=
  if [ -z "$real" ]; then
    echo "tf-static: $1 at $found cannot be resolved; treated as not installed" >&2
    echo NOT_INSTALLED
    return 0
  fi
  mgr=$(manager_of "$real")
  if [ -n "$mgr" ]; then echo "NOT_RUN:$mgr"; return 0; fi
  case $real in
    "$repo_real"/*)
      echo "tf-static: $1 at $real is inside the audited repository; treated as not installed" >&2
      echo NOT_INSTALLED
      return 0
      ;;
  esac
  echo "$real"
  return 0
}

state_reason() {
  case $1 in
    NOT_RUN:*) echo "${1#NOT_RUN:}" ;;
    *) echo not_installed ;;
  esac
}

# Everything is resolved here, before the environment is scrubbed.
terraform_state=$(resolve terraform)
tofu_state=$(resolve tofu)
tflint_state=$(resolve tflint)
tdocs_state=$(resolve terraform-docs)
versions_done=
terraform_ver=
tofu_ver=

# TMPDIR is checked before mktemp, so nothing is created in the repository.
tmp_base=${TMPDIR:-/tmp}
tmp_base_real=$(cd "$tmp_base" && pwd -P)
case $tmp_base_real/ in
  "$repo_real"/*) echo 'tf-static: TMPDIR is inside the repository; refusing' >&2; exit 2 ;;
esac
tmp=$(mktemp -d "${tmp_base%/}/tf-static.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
mkdir "$tmp/home" "$tmp/plugin-cache" "$tmp/tflint-plugins"

WORK=$tmp

# The only way a binary is started: absolute path, empty environment but the
# variables below, working directory $WORK (a path inside the temporary copy).
# Its PATH is the trusted system directories only.
run_scrubbed() {
  (
    cd "$WORK"
    exec /usr/bin/env -i \
      PATH=/usr/bin:/bin:/usr/sbin:/sbin \
      HOME="$tmp/home" \
      TMPDIR="$tmp" \
      TF_IN_AUTOMATION=1 \
      TF_INPUT=0 \
      CHECKPOINT_DISABLE=1 \
      TF_CLI_CONFIG_FILE=/dev/null \
      TF_PLUGIN_CACHE_DIR="$tmp/plugin-cache" \
      TFLINT_PLUGIN_DIR="$tmp/tflint-plugins" \
      GIT_CONFIG_NOSYSTEM=1 \
      GIT_CONFIG_GLOBAL=/dev/null \
      GIT_TERMINAL_PROMPT=0 \
      GIT_ASKPASS=/usr/bin/false \
      GIT_SSH_COMMAND="ssh -F /dev/null -o BatchMode=yes -o IdentitiesOnly=yes -o IdentityFile=/dev/null" \
      TFENV_AUTO_INSTALL=false \
      TENV_AUTO_INSTALL=false \
      MISE_AUTO_INSTALL=false \
      MISE_NOT_FOUND_AUTO_INSTALL=false \
      MISE_EXEC_AUTO_INSTALL=false \
      AWS_EC2_METADATA_DISABLED=true \
      GCE_METADATA_HOST=127.0.0.1:1 \
      LC_ALL=C \
      "$@" </dev/null
  )
}

# Terraform and OpenTofu files of the staged copy (run inside it).
tf_files() {
  find . \( -name .git -o -name .terraform -o -name .terragrunt-cache -o -name node_modules -o -name vendor \) -prune -o \
    -type f \( -name '*.tf' -o -name '*.tf.json' -o -name '*.tofu' -o -name '*.tofu.json' \) -print
}

# The code of one directory's own files, without comment lines (run inside
# the staged copy, where no symlink exists).
dir_code() {
  for f in "$1"/*.tf "$1"/*.tf.json "$1"/*.tofu "$1"/*.tofu.json; do
    if [ -f "$f" ]; then cat -- "$f"; fi
  done | grep -Ev '^[[:space:]]*(#|//)' || true
}

# Local module sources called from one directory, normalised relative to the
# staged copy root, one per line (run inside the staged copy). Only the
# `source` of a `module` block counts: an HCL scanner tracks brace depth
# character by character (skipping strings, comments and heredocs) and takes
# `source = "./x"` only directly inside `module "<name>" { ... }`; a JSON
# scanner takes `"source"` only at module -> name -> source (an array of objects
# is accepted at the `module` level, the label level or both). A one-line
# block, several blocks on a line and a compact .tf.json are read in full.
# A source whose `../` climbs above the copy root is dropped, never clamped.
# Strings track `${...}` and `%{...}` nesting (nested strings and braces, also
# over several lines). Known limits: a comment or a heredoc inside a
# multi-line `${...}` is not recognised, and a `source` that holds an
# interpolation is never taken (a module source must be a literal).
HCL_SOURCES_AWK='
function tok(kind, text) {
  if (d == 0) {
    h_n++
    if (h_n == 1 && kind == "i") h1 = text
  } else if (d == 1 && inmod) {
    if (st == 2 && kind == "s") {
      if (text ~ /^\.\.?\//) print text
      st = 0
    } else if (st == 0 && start && kind == "i" && text == "source") {
      st = 1
    } else {
      st = 0
    }
    start = 0
  }
}
{
  line = $0
  if (hd != "") {
    t = line
    sub(/^[ \t]+/, "", t)
    sub(/[ \t\r]+$/, "", t)
    if (t == hd) hd = ""
    next
  }
  n = length(line)
  i = 1
  while (i <= n) {
    c = substr(line, i, 1)
    c2 = substr(line, i, 2)
    if (inbc) {
      if (c2 == "*/") { inbc = 0; i += 2 } else i++
      continue
    }
    if (sp > 0) {
      if (stk[sp] == "s") {
        c3 = substr(line, i, 3)
        if (c == "\\") { if (sp == 1) sbuf = sbuf c2; i += 2 }
        else if (c3 == "$${" || c3 == "%%{") { if (sp == 1) sbuf = sbuf c3; i += 3 }
        else if (c2 == "${" || c2 == "%{") { if (sp == 1) dyn = 1; sp++; stk[sp] = "i"; bd[sp] = 0; i += 2 }
        else if (c == "\"") {
          sp--
          if (sp == 0) { if (dyn) tok("x", ""); else tok("s", sbuf) }
          i++
        }
        else { if (sp == 1) sbuf = sbuf c; i++ }
      } else if (c == "\"") { sp++; stk[sp] = "s"; i++ }
      else if (c == "{") { bd[sp]++; i++ }
      else if (c == "}") { if (bd[sp] == 0) sp--; else bd[sp]--; i++ }
      else i++
      continue
    }
    if (c == "#" || c2 == "//") break
    if (c2 == "/*") { inbc = 1; i += 2; continue }
    if (c == "\"") { sp = 1; stk[1] = "s"; sbuf = ""; dyn = 0; i++; continue }
    if (c2 == "<<" && match(substr(line, i), /^<<-?[A-Za-z_][A-Za-z0-9_-]*/)) {
      hd = substr(line, i + 2, RLENGTH - 2)
      sub(/^-/, "", hd)
      break
    }
    if (c ~ /[A-Za-z_]/) {
      j = i
      while (j <= n && substr(line, j, 1) ~ /[A-Za-z0-9_-]/) j++
      tok("i", substr(line, i, j - i))
      i = j
      continue
    }
    if (c == "{" || c == "[" || c == "(") {
      if (d == 0) inmod = (c == "{" && h_n == 2 && h1 == "module")
      d++
      st = 0
      start = 0
      if (d == 1 && inmod) start = 1
    } else if (c == "}" || c == "]" || c == ")") {
      if (d > 0) d--
      st = 0
      start = 0
      if (d == 0) { inmod = 0; h_n = 0; h1 = "" }
    } else if (c == "=") {
      if (d == 1 && inmod && st == 1) st = 2
    } else if (c != " " && c != "\t" && c != "\r") {
      st = 0
      start = 0
    }
    i++
  }
  if (sp > 0 && stk[sp] == "s") sp--
  if (d == 0) { h_n = 0; h1 = "" }
  if (d == 1) { st = 0; start = 1 }
}'
JSON_SOURCES_AWK='
{
  n = length($0)
  for (i = 1; i <= n; i++) {
    c = substr($0, i, 1)
    if (instr) {
      if (c == "\\") { sbuf = sbuf substr($0, i, 2); i++ }
      else if (c == "\"") {
        instr = 0
        if (pend) {
          if (sbuf ~ /^\.\.?\//) print sbuf
          pend = 0
          last = ""
        } else last = sbuf
      } else sbuf = sbuf c
      continue
    }
    if (c == "\"") { instr = 1; sbuf = ""; continue }
    if (c == ":") {
      if (last != "") {
        ck[d] = last
        if (last == "source" && ck[1] == "module" && d >= 3 && d <= 5) {
          shape = ""
          for (k = 2; k <= d; k++) shape = shape op[k]
          if (shape == "{{" || shape == "[{{" || shape == "{[{" || shape == "[{[{") pend = 1
        }
      }
      last = ""
    } else if (c == "{" || c == "[") {
      d++
      op[d] = c
      last = ""
      pend = 0
    } else if (c == "}" || c == "]") {
      if (d > 0) d--
      last = ""
      pend = 0
    } else if (c != " " && c != "\t" && c != "\r") {
      last = ""
      pend = 0
    }
  }
}'
# Each file is fed on stdin, never as an operand: awk would read a name such
# as env=prod/main.tf as a variable assignment and then read the directory list.
local_sources() {
  {
    for f in "$1"/*.tf "$1"/*.tofu; do
      if [ -f "$f" ]; then awk "$HCL_SOURCES_AWK" <"$f"; fi
    done
    for f in "$1"/*.tf.json "$1"/*.tofu.json; do
      if [ -f "$f" ]; then awk "$JSON_SOURCES_AWK" <"$f"; fi
    done
  } | BASE=$1 awk '{
      n = split(ENVIRON["BASE"] "/" $0, p, "/"); k = 0
      for (i = 1; i <= n; i++) {
        if (p[i] == "" || p[i] == ".") continue
        if (p[i] == "..") { if (k == 0) next; k--; continue }
        s[++k] = p[i]
      }
      out = ""
      for (i = 1; i <= k; i++) { if (i > 1) out = out "/"; out = out s[i] }
      if (out == "") out = "."
      print out
    }' || true
}

# A root is a directory with Terraform files that has a backend or cloud
# block, or that no other directory calls as a local module. A provider block
# alone does not make a root. Reads only the staged copy, in the C locale,
# so a name that is not valid UTF-8 is handled byte by byte.
compute_roots() {
  copy_tree
  (
    LC_ALL=C
    export LC_ALL
    cd "$tmp/src"
    : >"$tmp/refs"
    : >"$tmp/g1"
    : >"$tmp/g2"
    tf_files | sed 's|/[^/]*$||; s|^\./||' | LC_ALL=C sort -u >"$tmp/dirs"
    while IFS= read -r d; do
      local_sources "$d" >>"$tmp/refs"
    done <"$tmp/dirs"
    while IFS= read -r d; do
      code=$(dir_code "$d")
      if printf '%s\n' "$code" | grep -Eq "$BACKEND_RE"; then
        printf '%s\n' "$d" >>"$tmp/g1"
      elif ! grep -Fxq -- "$d" "$tmp/refs"; then
        printf '%s\n' "$d" >>"$tmp/g2"
      fi
    done <"$tmp/dirs"
    for g in g1 g2; do LC_ALL=C sort "$tmp/$g"; done >"$tmp/roots.txt"
  )
}

# Prints the first version number of a tool's own version output, or nothing
# when the call fails or prints none.
tool_version() {
  if ! is_path "$1"; then return 0; fi
  WORK=$tmp
  vout=$(run_scrubbed "$1" "$2" 2>/dev/null) || vout=
  printf '%s\n' "$vout" | sed -n '1s/^[^0-9]*\([0-9][0-9]*\(\.[0-9][0-9]*\)*\).*/\1/p'
}

probe_versions() {
  if [ -n "$versions_done" ]; then return 0; fi
  versions_done=1
  terraform_ver=$(tool_version "$terraform_state" version)
  tofu_ver=$(tool_version "$tofu_state" version)
}

# Sets ENGINE, ENGINE_BIN, ENGINE_WHY (when there is no engine) and
# ENGINE_NOTE (when a present binary was unusable). A binary whose version
# call fails is skipped.
pick_engine() {
  probe_versions
  ENGINE=none
  ENGINE_BIN=
  ENGINE_WHY=no_engine
  ENGINE_NOTE=
  order='terraform tofu'
  # Read from the staged copy, so a file the copy leaves out (a .tofu file in
  # a .env.d or reports directory, a symlink) never pins OpenTofu.
  copy_tree
  if [ -f "$tmp/src/.opentofu-version" ] || copy_has_tofu; then
    order=tofu
    ENGINE_WHY=opentofu_pinned_but_unavailable
  fi
  for e in $order; do
    case $e in
      terraform) st=$terraform_state; ver=$terraform_ver ;;
      *) st=$tofu_state; ver=$tofu_ver ;;
    esac
    if is_path "$st"; then
      if [ -n "$ver" ]; then
        ENGINE=$e
        ENGINE_BIN=$st
        ENGINE_WHY=
        return 0
      fi
      ENGINE_WHY=${e}_version_failed
      ENGINE_NOTE=${e}_version_failed
      continue
    fi
    case $st in
      NOT_RUN:*) if [ -z "$ENGINE_NOTE" ]; then ENGINE_WHY=${st#NOT_RUN:}; fi ;;
    esac
  done
  return 0
}

# Stages the working tree once in $tmp/src: without the usual heavy
# directories, state, value, key and credential files, symlinks, tflint
# configuration or any path that holds a newline or a carriage return. Every
# later read and every tool run uses this copy only.
nl='
'
cr=$(printf '\r')
staged=
src_real=
# The walk of the working tree with the excluded directories pruned (./reports
# only at the root, so modules/reports is kept); the arguments follow the prune.
tree_find() {
  LC_ALL=C find . \( -name .git -o -name .terraform -o -name .terragrunt-cache -o -name node_modules -o -name vendor \
      -o -name .tflint.d -o -name terraform.d -o -path ./reports \
      -o \( -type d \( -iname '.env' -o -iname '.env.*' -o -iname '.env-*' -o -iname '.env_*' -o -iname '.envs' -o -iname '.envs.*' -o -iname '.envs-*' -o -iname '.envs_*' \) \) \) -prune -o "$@"
}
copy_tree() {
  if [ -n "$staged" ]; then return 0; fi
  staged=1
  mkdir "$tmp/src"
  # Names that are never copied, matched without regard to case ($@ below; the
  # same expression selects them for deletion from the copy).
  set -- \( -iname '.env*' -o \( -iname '*.tfvars*' ! -iname '*.example' ! -iname '*.sample' \) \
    -o -iname '*.tfstate*' -o -iname '*.pem' -o -iname '*.key' -o -iname '*.p12' -o -iname '*.pfx' \
    -o -iname 'id_rsa*' -o -iname 'id_ed25519*' -o -iname 'id_ecdsa*' -o -iname 'id_dsa*' \
    -o -iname '.netrc' -o -iname '.git-credentials' -o -iname '*.jks' -o -iname '*.ppk' \
    -o -iname '.terraformrc' -o -iname 'terraform.rc' -o -iname 'credentials.tfrc.json' \
    -o -iname '.tflint.hcl' -o -iname '.tflint.json' \)
  # The file list is built first and a file matching the names above is never
  # listed or archived, so it never reaches $TMPDIR. Every other readable file
  # is copied, whatever it holds: the copy is a private mktemp -d directory,
  # removed on exit. Unreadable files and directories are counted, not copied.
  : >"$tmp/find.err"
  : >"$tmp/find_d.err"
  tree_find \( -name "*$nl*" -o -name "*$cr*" \) -prune -o -type d -print 2>"$tmp/find_d.err" >"$tmp/dirs.lst" || true
  tree_find \( -name "*$nl*" -o -name "*$cr*" \) -prune -o -type f ! "$@" -print 2>"$tmp/find.err" >"$tmp/all.lst" || true
  # A walk error other than a directory it may not enter, or a path that
  # vanished meanwhile, is fatal: a partial list is never staged.
  bad_find=$(cat "$tmp/find_d.err" "$tmp/find.err" |
    LC_ALL=C grep -Ev -e 'Permission denied$' -e 'No such file or directory$' -e '^[[:space:]]*$' || true)
  if [ -n "$bad_find" ]; then
    printf '%s\n' "$bad_find" >&2
    exit 1
  fi
  # unreadable_skipped counts the unreadable directories (unreadable or not
  # searchable, the root "." included) plus the unreadable files that are not
  # below one of those directories, so nothing is counted twice.
  : >"$tmp/files.lst"
  : >"$tmp/unreadable.lst"
  : >"$tmp/udirs.lst"
  n_dirs=0
  # A path removed since the walk is skipped, not counted.
  while IFS= read -r d; do
    [ -e "$d" ] || continue
    if [ ! -r "$d" ] || [ ! -x "$d" ]; then
      n_dirs=$((n_dirs + 1))
      printf '%s\n' "$d" >>"$tmp/udirs.lst"
    fi
  done <"$tmp/dirs.lst"
  n_files=0
  while IFS= read -r f; do
    if [ -r "$f" ]; then
      printf '%s\n' "$f" >>"$tmp/files.lst"
      continue
    fi
    [ -e "$f" ] || continue
    below=
    while IFS= read -r d; do
      case $f in
        "$d"/*) below=1; break ;;
      esac
    done <"$tmp/udirs.lst"
    if [ -z "$below" ]; then n_files=$((n_files + 1)); fi
  done <"$tmp/all.lst"
  n_denied=$(LC_ALL=C grep -c 'Permission denied$' "$tmp/find.err" || true)
  if [ "$n_dirs" -eq 0 ] && [ "$n_denied" -gt 0 ]; then n_dirs=$n_denied; fi
  n_unreadable=$((n_files + n_dirs))
  # The two counts below repeat the walk; its errors were handled above.
  n_links=$(tree_find \( -name "*$nl*" -o -name "*$cr*" \) -prune -o -type l -print 2>/dev/null | wc -l | tr -d '[:space:]')
  n_nl=$(tree_find \( -name "*$nl*" -o -name "*$cr*" \) -prune -exec printf '.' \; 2>/dev/null | LC_ALL=C wc -c | tr -d '[:space:]')
  # An empty file list (an empty repository, or only excluded files) gives an
  # empty copy; tar is not run.
  if [ -s "$tmp/files.lst" ]; then
    # GNU tar unquotes backslashes in a -T list unless told not to; that needs
    # --verbatim-files-from (GNU tar 1.29 or newer).
    tar_gnu=
    if tar --version 2>/dev/null | LC_ALL=C grep -q 'GNU tar'; then
      if ! tar --help 2>&1 | LC_ALL=C grep -q -e '--verbatim-files-from'; then
        echo "tf-static: GNU tar 1.29 or newer (--verbatim-files-from) is required; refusing" >&2
        exit 1
      fi
      tar_gnu='--no-unquote --verbatim-files-from'
    fi
    # A file that changes or vanishes while it is read (another process writing
    # in the tree) is not fatal; any other tar error is, and so is an archive
    # whose entry count is not the file list less the files that vanished.
    tar_rc=0
    LC_ALL=C tar -cf "$tmp/src.tar" --no-recursion $tar_gnu -T "$tmp/files.lst" 2>"$tmp/tar.err" || tar_rc=$?
    if [ "$tar_rc" -ne 0 ]; then
      if [ "$tar_rc" -gt 2 ]; then
        cat "$tmp/tar.err" >&2
        exit 1
      fi
      bad_tar=$(LC_ALL=C grep -Ev -e '^tar: .*: file changed as we read it$' \
        -e '^tar: .*: File shrank by .* padding with zeros$' \
        -e '^tar: .*: Cannot stat: No such file or directory$' \
        -e '^tar: .*: File removed before we read it$' \
        -e '^tar: Error exit delayed from previous errors\.$' \
        -e '^tar: Exiting with failure status due to previous errors$' \
        -e '^[[:space:]]*$' "$tmp/tar.err" || true)
      if [ -n "$bad_tar" ]; then
        cat "$tmp/tar.err" >&2
        exit 1
      fi
    fi
    n_listed=$(LC_ALL=C wc -l <"$tmp/files.lst" | tr -d '[:space:]')
    n_vanished=$(LC_ALL=C grep -Ec -e '^tar: .*: Cannot stat: No such file or directory$' -e '^tar: .*: File removed before we read it$' "$tmp/tar.err" || true)
    n_archived=$(LC_ALL=C tar -tf "$tmp/src.tar" | LC_ALL=C wc -l | tr -d '[:space:]')
    if [ "$n_archived" -ne $((n_listed - n_vanished)) ]; then
      echo "tf-static: the copy holds $n_archived entries, expected $((n_listed - n_vanished)); refusing" >&2
      exit 1
    fi
    (cd "$tmp/src" && LC_ALL=C tar -xf ../src.tar --no-recursion)
    rm -f "$tmp/src.tar"
  fi
  rm -f "$tmp/files.lst" "$tmp/all.lst" "$tmp/dirs.lst" "$tmp/udirs.lst" "$tmp/unreadable.lst" "$tmp/tar.err" "$tmp/find.err" "$tmp/find_d.err"
  rm -rf "$tmp/src/reports"
  src_real=$(cd -P "$tmp/src" && pwd -P)
  find "$tmp/src" -type d \( -name .terraform -o -name .terragrunt-cache -o -iname '.env' -o -iname '.env.*' -o -iname '.env-*' -o -iname '.env_*' -o -iname '.envs' -o -iname '.envs.*' -o -iname '.envs-*' -o -iname '.envs_*' \) -prune -exec rm -rf {} +
  find "$tmp/src" -type f "$@" -exec rm -f {} +
  find "$tmp/src" -type l -exec rm -f {} +
  find "$tmp/src" \( -name "*$nl*" -o -name "*$cr*" \) -prune -exec rm -rf {} +
  {
    echo "symlinks_removed=$n_links"
    echo "unreadable_skipped=$n_unreadable"
    if [ "$n_nl" -gt 0 ]; then echo "REFUSED: $n_nl path(s) containing a newline or a carriage return were left out of the copy"; fi
  } >"$tmp/notes"
}

print_notes() {
  cat "$tmp/notes"
}

# True when the staged copy holds a .tofu or .tofu.json file (call copy_tree first).
copy_has_tofu() {
  [ -n "$(LC_ALL=C find "$tmp/src" -type f \( -name '*.tofu' -o -name '*.tofu.json' \) -print -quit)" ]
}

# Sets WORK to the physical path of root $1 in the copy; fails when it is
# missing or resolves outside the staged tree.
enter_root() {
  er_dir=$(cd -P "$tmp/src/$1" 2>/dev/null && pwd -P) || return 1
  case $er_dir/ in
    "$src_real"/*) WORK=$er_dir; return 0 ;;
  esac
  return 1
}

header() {
  printf '== root: %s status: %s reason: %s\n' "$1" "$2" "$3"
}

# Calls "$1 <root>" for the first ROOT_LIMIT roots; the rest, or all of them
# when "$2" holds a reason, are reported as not run.
each_root() {
  n=0
  while IFS= read -r r; do
    n=$((n + 1))
    if [ "$n" -gt "$ROOT_LIMIT" ]; then
      header "$r" not_run limit
    elif [ -n "$2" ]; then
      header "$r" not_run "$2"
    else
      "$1" "$r"
    fi
  done <"$tmp/roots.txt"
}

tool_line() {
  printf '%s=%s\n%s_version=%s\n' "$1" "$2" "$1" "${3:-unknown}"
}

cmd_tools() {
  pick_engine
  tool_line terraform "$terraform_state" "$terraform_ver"
  tool_line tofu "$tofu_state" "$tofu_ver"
  tool_line tflint "$tflint_state" "$(tool_version "$tflint_state" --version)"
  tool_line terraform_docs "$tdocs_state"
  echo "engine=$ENGINE"
  if [ -n "$ENGINE_NOTE" ]; then echo "engine_note=$ENGINE_NOTE"; fi
}

cmd_roots() {
  compute_roots
  print_notes >&2
  cat "$tmp/roots.txt"
}

cmd_fmt() {
  pick_engine
  if [ "$ENGINE" = none ]; then echo "fmt_status=not_run:$ENGINE_WHY"; return 0; fi
  copy_tree
  print_notes
  WORK=$tmp/src
  rc=0
  out=$(run_scrubbed "$ENGINE_BIN" fmt -check -list=true -recursive 2>/dev/null) || rc=$?
  case $rc in
    0) echo fmt_status=clean ;;
    3)
      printf '%s\n' "$out" | sed 's|^\./||' | sed -n '1,100p'
      if [ "$(printf '%s\n' "$out" | wc -l)" -gt 100 ]; then echo '... file list truncated at 100 names'; fi
      echo fmt_status=unformatted
      ;;
    *) echo "fmt_status=not_run:exit_$rc" ;;
  esac
}

init_reason() {
  if printf '%s\n' "$1" | grep -Eqi '(^|[^0-9.])40[13]([^0-9.]|$)|unauthorized|forbidden|tofu login|terraform login|credentials|could not read username|permission denied|host key verification|repository not found|authentication'; then
    echo private_source_or_auth
  elif printf '%s\n' "$1" | grep -Eqi 'no such host|dial tcp|timeout|timed out|connection refused|unreachable|could not connect'; then
    echo network
  elif printf '%s\n' "$1" | grep -Eqi 'download module|module source'; then
    echo module_source
  else
    echo init_error
  fi
}

validate_root() {
  if ! enter_root "$1"; then header "$1" not_run outside_copy; return 0; fi
  rc=0
  iout=$(run_scrubbed "$ENGINE_BIN" init -backend=false -input=false -no-color 2>&1) || rc=$?
  if [ "$rc" -ne 0 ]; then
    why=$(init_reason "$iout")
    if [ "$why" = private_source_or_auth ]; then st=not_run; else st=init_failed; fi
    header "$1" "$st" "$why"
    printf '%s\n' "$iout" | tail -n 20
    return 0
  fi
  rc=0
  vout=$(run_scrubbed "$ENGINE_BIN" validate -json -no-color 2>&1) || rc=$?
  if [ "$rc" -eq 0 ]; then
    header "$1" ok none
    printf '%s\n' "$vout"
  elif printf '%s\n' "$vout" | grep -Eq '"valid"[[:space:]]*:[[:space:]]*false'; then
    header "$1" invalid validate_errors
    printf '%s\n' "$vout"
  else
    header "$1" not_run "validate_exit_$rc"
    printf '%s\n' "$vout" | tail -n 20
  fi
}

downloaded_providers() {
  list=$(cd "$tmp/plugin-cache" && find . -type d |
    awk -F/ 'NF == 5 { print $2 "/" $3 "/" $4 "@" $5 }' | LC_ALL=C sort | paste -sd, -)
  if [ -n "$list" ]; then echo "$list"; else echo none; fi
}

cmd_validate() {
  pick_engine
  compute_roots
  skip=
  if [ "$ENGINE" = none ]; then skip=$ENGINE_WHY; fi
  echo "engine=$ENGINE"
  print_notes
  if [ ! -s "$tmp/roots.txt" ]; then echo 'note: no terraform root modules found'; fi
  each_root validate_root "$skip"
  echo "providers_downloaded=$(downloaded_providers)"
}

# Returns 0 when the root directory or a local module it calls (transitively)
# holds a .tofu or .tofu.json file, 1 when none does, and 3 when more than 50
# directories are reachable, so the search stopped with some unchecked. A
# queued directory is read only when its physical path is inside the copy.
tofu_in_closure() {
  (
    LC_ALL=C
    export LC_ALL
    cd "$tmp/src" || exit 1
    printf '%s\n' "$1" >"$tmp/tq"
    n=1
    i=1
    over=0
    while [ "$i" -le "$n" ]; do
      d=$(sed -n "${i}p" "$tmp/tq")
      i=$((i + 1))
      if [ -z "$d" ]; then continue; fi
      real=$(cd -P "./$d" 2>/dev/null && pwd -P) || continue
      case $real/ in
        "$src_real"/*) ;;
        *) continue ;;
      esac
      for f in "$d"/*.tofu "$d"/*.tofu.json; do
        if [ -f "$f" ]; then exit 0; fi
      done
      local_sources "$d" >"$tmp/tc"
      while IFS= read -r c; do
        if grep -Fxq -- "$c" "$tmp/tq"; then continue; fi
        if [ "$n" -ge 50 ]; then over=1; continue; fi
        printf '%s\n' "$c" >>"$tmp/tq"
        n=$((n + 1))
      done <"$tmp/tc"
    done
    if [ "$over" -eq 1 ]; then exit 3; fi
    exit 1
  )
}

# Always lints with the runner-owned empty --config: the repository's
# TFLint configuration is never read, and --init never runs.
tflint_root() {
  if ! enter_root "$1"; then header "$1" not_run outside_copy; return 0; fi
  # TFLint reads only .tf and .tf.json, so a root that holds .tofu files, or
  # calls a local module that does, is never linted, whatever the engine.
  rc=1
  if [ "$has_tofu" = 1 ]; then
    rc=0
    tofu_in_closure "$1" || rc=$?
  fi
  case $rc in
    0) header "$1" not_run tofu_files; return 0 ;;
    3) header "$1" not_run module_limit; return 0 ;;
  esac
  rc=0
  lout=$(run_scrubbed "$tflint_state" --format compact --config "$tmp/runner.tflint.hcl" 2>&1) || rc=$?
  case $rc in
    0) header "$1" clean none ;;
    2) header "$1" issues findings ;;
    *)
      header "$1" failed "exit_$rc"
      printf '%s\n' "$lout" | tail -n 20
      return 0
      ;;
  esac
  if [ -n "$lout" ]; then printf '%s\n' "$lout"; fi
}

cmd_tflint() {
  compute_roots
  has_tofu=0
  if copy_has_tofu; then has_tofu=1; fi
  skip=
  if ! is_path "$tflint_state"; then skip=tflint_$(state_reason "$tflint_state"); fi
  print_notes
  if [ ! -s "$tmp/roots.txt" ]; then echo 'note: no terraform root modules found'; fi
  printf '%s\n' '# runner-owned tflint configuration: no repository settings' >"$tmp/runner.tflint.hcl"
  each_root tflint_root "$skip"
}

case $cmd in
  tools) cmd_tools ;;
  roots) cmd_roots ;;
  fmt) cmd_fmt ;;
  validate) cmd_validate ;;
  tflint) cmd_tflint ;;
esac
```
<!-- tf-static.sh:end -->
