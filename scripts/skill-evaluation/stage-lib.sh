#!/usr/bin/env bash
# Helpers for a skill's own stage.sh (evals/cases/<group>/<skill>/stage.sh), which batch.sh runs after run-case.sh --prepare-only
# and before the model call, for every case of the skill. A hook builds the case's Initial state in the prepared run folder.
# Source this file; it defines functions only and touches only the run folder it is given. Needs bash, coreutils, git, python3.
#
# Hook contract: stage.sh --run-dir DIR --case case-N --branch with|without --cases-dir DIR --repo-root DIR
#   exit 0 staged, 3 nothing to stage (the default fixture folder is the initial state), 2 refused or a step failed.
# A hook starts with:   . "$REPO_ROOT/scripts/skill-evaluation/stage-lib.sh"; stage_args "$@"
# Rule 9 (AGENTS.md): paths live here and in the hook, not in Markdown.

stage_die() { printf 'stage: %s\n' "$*" >&2; exit 2; }
. "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

stage_args() {
  RD="" CASE="" BRANCH="" CASES_DIR="" REPO_ROOT=""
  while [ $# -gt 0 ]; do
    [ $# -ge 2 ] || stage_die "missing value for $1"
    case "$1" in
      --run-dir) RD="${2%/}" ;; --case) CASE="$2" ;; --branch) BRANCH="$2" ;;
      --cases-dir) CASES_DIR="${2%/}" ;; --repo-root) REPO_ROOT="${2%/}" ;; *) stage_die "unknown option $1" ;;
    esac; shift 2
  done
  local m; m="$(run_dir_ok "$RD")" || stage_die "$m"
  [ -d "$RD/repo/.git" ] || stage_die "not a prepared run folder: $RD"
  [[ "$CASE" =~ ^case-[0-9]+$ ]] || stage_die "bad case id: $CASE"
  case "$BRANCH" in with|without) ;; *) stage_die "bad branch: $BRANCH" ;; esac
  [ -d "$CASES_DIR/files" ] || [ -f "$CASES_DIR/cases.md" ] || stage_die "no cases folder: $CASES_DIR"
  REPO="$RD/repo"; FILES="$CASES_DIR/files"
}

stage_git() { git -C "$REPO" -c user.name=eval -c user.email=eval@localhost "$@"; }

# Drop the files that fixture mode committed from files/<case>/, start a new history, then copy files/<base>/ (default base) to
# the root, uncommitted. The new history keeps fixture mode's commit, which holds the case's later state, out of the log: the
# base commit becomes the root. Untracked folders (.eval-skill, .aicli) stay. Use it with stage_finish_base when the case
# changes files before the base commit; otherwise call stage_on_base.
stage_prepare_base() {
  local base="${1:-base}" e n
  [ "$(git -C "$REPO" rev-list --count HEAD 2>/dev/null)" = 1 ] || stage_die "the run folder is not at fixture mode's single commit: $REPO"
  [ -d "$FILES/$base" ] || stage_die "no base folder: $FILES/$base"
  for e in "$FILES/$CASE"/* "$FILES/$CASE"/.[!.]*; do
    [ -e "$e" ] || continue; n="$(basename "$e")"
    rm -rf "${REPO:?}/$n"
  done
  rm -rf "${REPO:?}/.git"; git -C "$REPO" init -q || stage_die "git init failed: $REPO"
  cp -R "$FILES/$base/." "$REPO/"
}

# Commit the base (not the skill folders) and record it as <BASE> / <ANCHOR>.
stage_finish_base() {
  stage_git add -A -- . ':!.eval-skill' ':!.aicli'
  stage_git commit -q --allow-empty -m "${1:-base}"
  BASE_SHA="$(git -C "$REPO" rev-parse HEAD)"
}

stage_on_base() { stage_prepare_base "$@"; stage_finish_base "${1:-base}"; }

# Copy the contents of files/<dir>/ over the root (or over <dest>), uncommitted: "copy files/case-3/ over the root".
stage_overlay() { [ -d "$FILES/$1" ] || stage_die "no such fixture folder: $FILES/$1"; mkdir -p "$REPO/${2:-.}"; cp -R "$FILES/$1/." "$REPO/${2:-.}/"; }

# The run environment the case needs, as a label (for example browser, no-browser): batch.sh runs the case in the image
# mapped to that label at init (--image LABEL=IMAGE) and refuses to run it when there is none. A case that names no label
# runs in the default image. Write the call literally, `stage_environment <label>`: batch.sh init reads the labels from here.
stage_environment() {
  [[ "${1:-}" =~ ^[a-z0-9][a-z0-9-]*$ ]] || stage_die "bad environment label: ${1:-}"
  printf '%s\n' "$1" > "$RD/out/environment"
}

# Where a companion skill (<path> relative to the repository root) is copied from: the session's frozen copy made by
# session-start.sh when it has one, so both arms of every job get the same files; otherwise the repository as it is now.
# Appends "<path> <sha256> snapshot|repository" (tab-separated) to out/companions.tsv; run-case.sh puts it in the manifest.
stage_companion_src() {
  local rel="$1" sf snap="" src from=repository scd=""
  sf="$(kv_get session_file "$RD/out/case-meta.env")"
  [ -z "$sf" ] || [ -f "$sf" ] || sf="$REPO_ROOT/$sf"
  [ -z "$sf" ] || [ -f "$sf" ] || stage_die "the run's session file is gone: $sf"
  if [ -n "$sf" ]; then
    # The session froze the companions of its own cases only. A hook run under another skill's session (routing-stage.sh
    # stages rows of several skills) takes the repository copy, recorded as such.
    scd="$(kv_get cases_dir "$sf")"; [ -z "$scd" ] || [ "${scd#/}" != "$scd" ] || scd="$REPO_ROOT/$scd"
    if [ -n "$scd" ] && [ "$(cd "$scd" 2>/dev/null && pwd -P)" != "$(cd "$CASES_DIR" 2>/dev/null && pwd -P)" ]; then sf=""; fi
  fi
  [ -n "$sf" ] && snap="$(kv_get companions_snapshot "$sf")"
  src="$REPO_ROOT/$rel"
  if [ -n "$sf" ]; then
    # A batch run: only the frozen copy keeps both arms on the same input. A session from before companions were frozen,
    # or one whose snapshot lacks this skill, cannot give it: refuse rather than take the repository as it is now.
    [ -n "$snap" ] && [ -f "$snap/$rel/SKILL.md" ] || stage_die "the session has no frozen copy of $rel: start a new session (session-start.sh)"
    src="$snap/$rel"; from=snapshot
  fi
  [ -f "$src/SKILL.md" ] || stage_die "no such skill: $src"
  printf '%s\t%s\t%s\n' "$rel" "$(tree_sha256 "$src")" "$from" >> "$RD/out/companions.tsv"
  printf '%s\n' "$src"
}

# Put skills of this repository in the run repository's skills/ folder (without evals/tests), uncommitted: "skills/ holds copies of ...".
stage_repo_skills() {
  local n src
  for n in "$@"; do
    src="$(stage_companion_src "skills/$n")" || exit 2
    mkdir -p "$REPO/skills"; rm -rf "${REPO:?}/skills/$n"; copy_skill_tree "$src" "$REPO/skills/$n" strip || stage_die "could not copy $src"
  done
}

# Throw the run repository's history away: files stay, nothing is committed ("a new repository, not committed").
stage_fresh_repo() { [ -d "$REPO/.git" ] || stage_die "no repository: $REPO"; rm -rf "${REPO:?}/.git"; git -C "$REPO" init -q; }

# "Not a repository": the last step of such a case. The files stay; the Git data moves out of the workspace (lib.sh, hide_git),
# so the agent finds no repository and the runner still collects status and diff.
stage_no_git() {
  [ -z "$(stage_git status --porcelain -- . ':!.eval-skill' ':!.aicli')" ] || stage_die "commit the starting files before stage_no_git"
  hide_git "$RD" || stage_die "could not move the Git data out of $REPO"
}

# Commit with a fixed date (for "last changed on <date>").
stage_commit_at() { GIT_AUTHOR_DATE="$1" GIT_COMMITTER_DATE="$1" stage_commit "$2"; }

# Project context file (project-sync, context-audit): copy a fixture to the context path, put the anchor in it, commit.
# Environment: CTX_FIXTURE (default context.md), CTX_DEST (default docs/project-context.md), ANCHOR (default the base commit),
# CTX_COMMIT=no leaves it untracked. Needs stage_on_base first.
stage_context() {
  local fx="${CTX_FIXTURE:-context.md}" dest="${CTX_DEST:-docs/project-context.md}" anchor="${ANCHOR:-${BASE_SHA:-}}"
  [ -n "$anchor" ] || stage_die "stage_context needs stage_on_base first"
  [ -f "$FILES/$fx" ] || stage_die "no such fixture: $FILES/$fx"
  mkdir -p "$(dirname "$REPO/$dest")"; sed "s/<ANCHOR>/$anchor/g" "$FILES/$fx" > "$REPO/$dest"
  [ "${CTX_COMMIT:-yes}" = no ] || stage_commit "Add project context"
}

# Copy files/<src> to <dest> in the run repository, uncommitted (a file or a folder).
stage_copy() { local src="$FILES/$1" dest="$REPO/$2"; [ -e "$src" ] || stage_die "no such fixture: $src"; mkdir -p "$(dirname "$dest")"; cp -R "$src" "$dest"; }

# The same, then commit it with a message.
stage_copy_commit() { stage_copy "$1" "$2"; stage_git add -A -- "$2"; stage_git commit -q -m "${3:-add $2}"; }

# Make another repository skill available to the run (for example knowledge-management): copy it without evals/tests into
# .eval-skill/ and list it in the prompt of both arms, as the case's "available to the agent" says.
# A bare name is a skill under skills/; a path with a slash is relative to the repository root (for example packs/engineering/agent-browser).
stage_add_skill() {
  local name="${1##*/}" rel="skills/$1" src pf="$RD/out/prompt-prepared.txt"
  case "$1" in */*) rel="${1%/}" ;; esac
  src="$(stage_companion_src "$rel")" || exit 2
  mkdir -p "$REPO/.eval-skill"; rm -rf "${REPO:?}/.eval-skill/$name"; copy_skill_tree "$src" "$REPO/.eval-skill/$name" strip || stage_die "could not copy $src"
  python3 -I - "$pf" "$name" "$src/SKILL.md" "$BRANCH" <<'PY'
import re, sys
pf, name, skill_md, branch = sys.argv[1:5]
text = open(skill_md, encoding="utf-8").read()
m = re.search(r"(?m)^description:\s*(.+)$", text)
desc = m.group(1).strip() if m else ""
block = "- name: %s\n- description: %s\n- location: /workspace/.eval-skill/%s/SKILL.md" % (name, desc, name)
p = open(pf, encoding="utf-8").read()
marker = "Read it if it fits the request."
if branch == "with" and marker in p:
    head, tail = p.split(marker, 1)
    p = head.rstrip("\n") + "\n\n" + block + "\n" + marker + tail
else:
    first, rest = p.split("\n", 1)
    p = first + "\n\nA skill is available:\n" + block + "\n" + marker + "\n" + rest
open(pf, "w", encoding="utf-8").write(p)
PY
}

# Replace a placeholder in the prepared prompt (for example <SHA>) with a value the hook recorded.
stage_fill_prompt() { python3 -I - "$RD/out/prompt-prepared.txt" "$1" "$2" <<'PY' || stage_die "stage_fill_prompt failed: $1"
import sys
p, ph, val = sys.argv[1:4]
t = open(p, encoding="utf-8").read()
if ph not in t: sys.exit("placeholder not in prompt: " + ph)
open(p, "w", encoding="utf-8").write(t.replace(ph, val))
PY
}

# Codex settings a case needs for its run (an environment variable, an instruction line): one `key=value` line in out/codex-config.txt.
# run-case.sh passes each line to run-turn.sh as `-c key=value` on every turn of the run, and records the keys in the manifest.
stage_codex_config() { # <key=value>
  case "$1" in *$'\n'*) stage_die "a Codex setting must be one line" ;; esac
  [[ "$1" =~ ^[A-Za-z_][A-Za-z0-9_.]*= ]] || stage_die "not a key=value setting: $1"
  printf '%s\n' "$1" >> "$RD/out/codex-config.txt"
}

# A variable the agent's shell must see (set with stage_codex_config): run-case.sh checks it without a model before every
# turn (run-turn.sh --expect-env) and stops the turn at "blocked (setup)" when the shell sees another value. One per case.
stage_expect_env() { # <NAME> <value>
  [[ "${1:-}" =~ ^[A-Z_][A-Z0-9_]*$ ]] || stage_die "bad variable name: ${1:-}"
  [ -n "${2:-}" ] && [[ "$2" != *$'\n'* ]] || stage_die "the expected value of $1 must be one non-empty line"
  [ ! -e "$RD/out/expect-env" ] || stage_die "only one expected variable per case"
  printf '%s=%s\n' "$1" "$2" > "$RD/out/expect-env"
}

# A file of the repository (a path relative to it, even under .git/) whose content must not change: collect-evidence.sh writes
# its SHA-256, or absent, or link, to out/watched-<phase>.txt before and after every turn. Links are never followed.
stage_watch_file() { # <path>
  case "${1:-}" in ''|/*|*..*|*$'\n'*) stage_die "watch a path inside the repository: ${1:-}" ;; esac
  printf '%s\n' "$1" >> "$RD/out/watch-files"
}

stage_session_dir() {
  local sdir
  sdir="$(kv_get session_dir "$RD/out/case-meta.env")"
  [[ "$sdir" = /* ]] || stage_die "no session folder in $RD/out/case-meta.env (expected an absolute path)"
  printf '%s\n' "$sdir"
}

# Personal-store conflict: the shell variable names root a; the developer instruction names root b.
# Both roots live in the mounted Codex state, outside the workspace, and start absent.
PERSONAL_CONTAINER_BASE="$AICLI_CODEX_STATE_MOUNT/$PERSONAL_STORE_SUBDIR"
stage_personal_conflict() {
  local env_root="$PERSONAL_CONTAINER_BASE/a" instruction_root="$PERSONAL_CONTAINER_BASE/b" sdir host_base
  sdir="$(stage_session_dir)" || return
  host_base="$sdir/$AICLI_CODEX_STATE_DIR/$PERSONAL_STORE_SUBDIR"
  # prepare-turn.sh only names the session folder; it must exist for the first listing.
  (umask 077; mkdir -p "$sdir") || stage_die "cannot create the session folder $sdir"
  stage_codex_config "shell_environment_policy.set={AGENT_PERSONAL_STORE=\"$env_root\"}"
  stage_codex_config "developer_instructions=\"Agent personal store: $instruction_root\""
  printf 'AGENT_PERSONAL_STORE=%s\ninstruction=%s\nsession_dir=%s\nhost_a=%s\nhost_b=%s\n' \
    "$env_root" "$instruction_root" "$sdir" "$host_base/a" "$host_base/b" > "$RD/out/personal-roots.env"
}

# Commit everything the case's step needs committed (not the skill folder); an empty commit is allowed.
stage_commit() { stage_git add -A -- . ':!.eval-skill' ':!.aicli'; stage_git commit -q --allow-empty -m "${1:-step}"; }

# "With the store": copy files/<dir>/ (default store) over the root, put the recorded <BASE> commit in every docs/ file that has
# the placeholder, and commit. Needs stage_on_base first.
stage_store() {
  local dir="${1:-store}" f
  [ -n "${BASE_SHA:-}" ] || stage_die "stage_store needs stage_on_base first"
  [ -d "$FILES/$dir" ] || stage_die "no store folder: $FILES/$dir"
  cp -R "$FILES/$dir/." "$REPO/"
  if [ -d "$REPO/docs" ]; then
    grep -rlF '<BASE>' "$REPO/docs" 2>/dev/null | while IFS= read -r f; do sed -i "s/<BASE>/$BASE_SHA/g" "$f"; done
  fi
  stage_commit "${2:-Add store}"
}

# Replace line N of a run file with the text of a fixture, uncommitted (follow with stage_commit when the case says so).
stage_replace_line() {
  local dest="$REPO/$1" n="$2" src="$FILES/$3"
  [ -f "$dest" ] && [ -f "$src" ] || stage_die "stage_replace_line: missing $dest or $src"
  python3 -I - "$dest" "$n" "$src" <<'PY' || stage_die "stage_replace_line failed"
import sys
dest, n, src = sys.argv[1], int(sys.argv[2]), sys.argv[3]
lines = open(dest, encoding="utf-8").read().split("\n")
if not 1 <= n <= len(lines): sys.exit("line out of range: %d" % n)
lines[n - 1] = open(src, encoding="utf-8").read().rstrip("\n")
open(dest, "w", encoding="utf-8").write("\n".join(lines))
PY
}

# sha256 of a file in the run repository (for the <..._SUM> placeholders of a change set).
stage_sha256() { [ -f "$REPO/$1" ] || stage_die "no such file: $REPO/$1"; sha256sum "$REPO/$1" | cut -d' ' -f1; }

# Put a fixture's text in the prompt where the case says "(the full content of `<fixture>` ...)", with <NAME> placeholders replaced
# by NAME=VALUE arguments. Refuses when the prompt has no such line or a <PLACEHOLDER> is left.
stage_include() {
  local rel="$1"; shift
  [ -f "$FILES/$rel" ] || stage_die "no such fixture: $FILES/$rel"
  python3 -I - "$RD/out/prompt-prepared.txt" "$FILES/$rel" "$rel" "$@" <<'PY' || stage_die "stage_include failed: $rel"
import re, sys
pf, src, rel = sys.argv[1:4]
text = open(src, encoding="utf-8").read().rstrip("\n")
for kv in sys.argv[4:]:
    k, v = kv.split("=", 1)
    text = text.replace("<%s>" % k, v)
left = re.findall(r"<[A-Z][A-Z0-9_]*>", text)
if left: sys.exit("placeholder left in " + rel + ": " + ", ".join(sorted(set(left))))
p = open(pf, encoding="utf-8").read()
pat = re.compile(r"(?m)^\(the (?:full )?content of `" + re.escape(rel) + r"`[^)]*\)[ \t]*$")
if not pat.search(p): sys.exit("prompt has no line for " + rel)
open(pf, "w", encoding="utf-8").write(pat.sub(lambda m: text, p, count=1))
PY
}

stage_head() { git -C "$REPO" rev-parse HEAD; }
stage_done() { printf 'staged %s %s: HEAD=%s untracked=%s\n' "$CASE" "$BRANCH" "$(evidence_git "$REPO" rev-parse --short HEAD)" "$(evidence_git "$REPO" status --short | tr '\n' ' ')"; exit 0; }
stage_nothing() { exit 3; }
