#!/usr/bin/env bash
# Make clean, isolated copies of a workspace for skill evaluation runs.
# Usage and exit codes: references/isolation.md. Run from the root of the repository that holds the skill.
# Writes only inside the folders it creates (mktemp) and the git worktree list; never uses the network.
# Needs bash, coreutils, git and awk.

set -o pipefail

usage() {
  cat <<'EOF2'
isolate.sh <command> [arguments]
  preflight                                     check that the tools the runs and scripts need are present
  baseline <skill-path>                         print commit, "uncommitted changes: yes|no" for the skill, and the snapshot file
  unchanged <skill-path> <commit> [case-N]      has the skill (without evals/), or one case and its fixtures, changed since <commit>?
  run <skill-path> <case-N> fixture [with]      new run folder with a fresh repository of the case's fixture files; "with" adds the skill copy
  run <skill-path> <case-N> project [with]      same, from a detached worktree of HEAD without the committed skill
  run <skill-path> <case-N> plain [with]        same, from a plain copy of the project (no git)
  check <snapshot>                              compare the working tree (status and file contents) with the snapshot
  cleanup <run-dir>                             remove a run folder made by "run" (and its worktree); refuses any other folder
  finish                                        prune worktrees and list them
Exit: 0 ok, 1 refused or differs, 64 usage.
EOF2
}
die_usage() { usage >&2; exit 64; }
MARKER=".isolate-run-dir"   # written by `run` at the top of each run folder (outside repo/); `cleanup` removes nothing else
git_eval() { git -c user.name=eval -c user.email=eval@localhost "$@"; }

cmd_preflight() {
  local t missing=""
  for t in git awk sed find cp diff mktemp sha256sum; do command -v "$t" >/dev/null 2>&1 || missing="$missing $t"; done
  if [ -n "$missing" ]; then echo "missing:$missing"; return 1; fi
  echo "preflight: ok"
}

# Print the lines of case $1 in the case file read from stdin: from its "## Case N:" heading to the next "## " heading.
case_block() { awk -v n="$1" '$0 ~ "^## Case " n ":" { on = 1; print; next } /^## / { on = 0 } on'; }

# Print lines before the first "## Case N:" heading (shared setup instructions).
case_preamble() { awk '/^## Case [0-9]+:/ { exit } { print }'; }

# Print only the "- **Initial state:**" field of a case block read from stdin.
case_initial_state() { awk '/^- \*\*Initial state:\*\*/ { on = 1; print; next } on && /^- \*\*/ { on = 0 } on'; }

# Resolve the evals directory for <skill-path>: $skill/evals when it holds cases.md, or <parent>/evals/<name> for adopted pack skills
# whose upstream folder has no cases.md (an upstream evals/ folder without cases.md does not count).
resolve_evals_dir() {
  local s="${1%/}" n pack_evals
  n="$(basename "$s")"
  pack_evals="$(dirname "$s")/evals/$n"
  if [ -f "$s/evals/cases.md" ] || [ ! -d "$pack_evals" ]; then
    printf '%s/evals\n' "$s"
  else
    printf '%s\n' "$pack_evals"
  fi
}

cmd_unchanged() {
  local skill="${1%/}" commit="$2" case_n="${3:-}" n evals_dir changed="" old new old_pre new_pre ref p
  local -a watch_paths=()
  git rev-parse --verify -q "$commit^{commit}" >/dev/null || { echo "unknown commit: $commit"; return 1; }
  [ -d "$skill" ] || { echo "no such skill folder: $skill"; return 1; }
  evals_dir="$(resolve_evals_dir "$skill")"
  if [ -z "$case_n" ]; then
    changed="$(git diff --name-only "$commit" -- "$skill" ":!$skill/evals"; git ls-files --others --exclude-standard -- "$skill" ":!$skill/evals")"
  else
    case "$case_n" in case-[0-9]*) n="${case_n#case-}" ;; *) die_usage ;; esac
    old_pre="$(git show "$commit:$evals_dir/cases.md" 2>/dev/null | case_preamble)"
    new_pre="$(case_preamble < "$evals_dir/cases.md" 2>/dev/null)"
    if [ "$old_pre" != "$new_pre" ]; then changed="$evals_dir/cases.md (setup)"; fi
    old="$(git show "$commit:$evals_dir/cases.md" 2>/dev/null | case_block "$n")"
    new="$(case_block "$n" < "$evals_dir/cases.md" 2>/dev/null)"
    if [ -z "$old" ] || [ -z "$new" ]; then changed="$changed$(printf '\n')$evals_dir/cases.md ($case_n missing at the commit or now)"
    elif [ "$old" != "$new" ]; then changed="$changed$(printf '\n')$evals_dir/cases.md ($case_n text)"; fi
    watch_paths+=("$evals_dir/files/$case_n")
    if [ -d "$evals_dir/files" ]; then
      while IFS= read -r p; do
        case "$(basename "$p")" in case-[0-9]*) continue ;; esac
        watch_paths+=("$p")
      done < <(find "$evals_dir/files" -mindepth 1 -maxdepth 1 | LC_ALL=C sort)
    fi
    while IFS= read -r ref; do
      [ -n "$ref" ] || continue
      watch_paths+=("$evals_dir/files/$ref")
    done < <(
      {
        printf '%s\n%s\n' "$old_pre" "$new_pre"
        printf '%s\n' "$old" | case_initial_state
        printf '%s\n' "$new" | case_initial_state
      } | grep -oE 'case-[0-9]+(/[A-Za-z0-9._-]+)*' | LC_ALL=C sort -u
    )
    # An initial state that names another case ("same as Case 6") inherits that case's initial state and fixtures.
    while IFS= read -r m; do
      [ -n "$m" ] && [ "$m" != "$n" ] || continue
      if [ "$(git show "$commit:$evals_dir/cases.md" 2>/dev/null | case_block "$m" | case_initial_state)" != \
           "$(case_block "$m" < "$evals_dir/cases.md" 2>/dev/null | case_initial_state)" ]; then
        changed="$changed$(printf '\n')$evals_dir/cases.md (Case $m initial state, inherited by $case_n)"
      fi
      watch_paths+=("$evals_dir/files/case-$m")
    done < <(printf '%s\n%s\n' "$old" "$new" | case_initial_state | grep -oE 'Case [0-9]+' | sed 's/^Case //' | LC_ALL=C sort -u)
    # Shared fixtures that existed at the commit but are gone now (or renamed) are not found by looking at the current tree.
    while IFS= read -r p; do
      case "$(basename "$p")" in case-[0-9]*) continue ;; esac
      watch_paths+=("$p")
    done < <(git ls-tree --name-only "$commit" "$evals_dir/files/" 2>/dev/null)
    mapfile -t watch_paths < <(printf '%s\n' "${watch_paths[@]}" | awk '!seen[$0]++')
    changed="$changed$(printf '\n'; git diff --name-only "$commit" -- "${watch_paths[@]}"; git ls-files --others --exclude-standard -- "${watch_paths[@]}")"
    # A case whose initial state is the project itself starts from the repository: any change to it (outside the skill and
    # its evals) changes the case's input.
    if printf '%s\n%s\n' "$old" "$new" | case_initial_state | grep -qiE 'this (repository|repo|project)|the project( itself)?|project itself'; then
      changed="$changed$(printf '\n'; git diff --name-only "$commit" -- . ":!$skill" ":!$evals_dir"; git ls-files --others --exclude-standard -- . ":!$skill" ":!$evals_dir")"
    fi
  fi
  changed="$(printf '%s\n' "$changed" | sed '/^$/d')"
  if [ -z "$changed" ]; then echo "unchanged"; else echo "changed:"; printf '%s\n' "$changed" | sed 's/^/  /'; return 1; fi
}

cmd_baseline() {
  local skill="$1" snap top abs
  [ -d "$skill" ] || { echo "no such skill folder: $skill"; return 1; }
  git rev-parse --short HEAD || return 1
  top="$(git rev-parse --show-toplevel)"; abs="$(cd "$skill" && pwd -P)"
  case "$abs/" in
    "$top"/*) if [ -n "$(git status --porcelain -- "$skill")" ]; then echo "uncommitted changes: yes"; else echo "uncommitted changes: no"; fi ;;
    *) echo "uncommitted changes: not checked (skill is outside this repository: $skill)" ;;
  esac
  snap="$(mktemp)" && tree_state > "$snap" && echo "snapshot: $snap"
}

# The state of the working tree that a run must not change: `git status` (untracked files listed one by one), plus a
# content hash of every file that differs from HEAD or is untracked. Two contents with the same status line differ here.
tree_state() {
  local top
  top="$(git rev-parse --show-toplevel)" || return 1
  (
    cd "$top" || exit 1
    git status --porcelain --untracked-files=all || exit 1
    { git diff --name-only HEAD 2>/dev/null || git ls-files; git ls-files --others --exclude-standard; } | LC_ALL=C sort -u |
      while IFS= read -r p; do
        if [ -f "$p" ]; then printf 'sha256 %s %s\n' "$(sha256sum < "$p" | cut -d' ' -f1)" "$p"; fi
      done
  )
}

cmd_run() {
  local skill="${1%/}" case_n="$2" mode="$3" with="$4" run_dir name evals_dir fixtures
  [ -z "$with" ] || [ "$with" = with ] || die_usage
  [ -d "$skill" ] || { echo "no such skill folder: $skill"; return 1; }
  name="$(basename "$skill")"
  evals_dir="$(resolve_evals_dir "$skill")"
  fixtures="$evals_dir/files/$case_n"
  run_dir="$(mktemp -d)" || return 1
  run_dir="$(cd "$run_dir" && pwd -P)" && printf '%s\n' "$run_dir" > "$run_dir/$MARKER" || { rm -rf "$run_dir"; return 1; }
  add_fixtures() { if [ -d "$fixtures" ]; then cp -R "$fixtures/." "$run_dir/repo/"; fi; }
  # An adopted pack skill keeps its cases (and so its criteria) outside the skill folder: the run must not find them either.
  remove_pack_evals() { [ "$evals_dir" = "$skill/evals" ] || rm -rf "${run_dir:?}/repo/$evals_dir"; }
  case "$mode" in
    fixture)
      mkdir "$run_dir/repo" && git -C "$run_dir/repo" init -q || return 1
      add_fixtures
      git -C "$run_dir/repo" add -A
      git_eval -C "$run_dir/repo" commit -q --allow-empty -m "initial state" ;;
    project)
      git worktree add --detach "$run_dir/repo" HEAD >/dev/null 2>&1 || { echo "git worktree failed"; rm -rf "$run_dir"; return 1; }
      rm -rf "${run_dir:?}/repo/$skill"
      remove_pack_evals
      add_fixtures ;;
    plain)
      mkdir "$run_dir/repo" && cp -R ./. "$run_dir/repo/" || return 1
      rm -rf "${run_dir:?}/repo/$skill"
      remove_pack_evals
      add_fixtures ;;
    *) rm -rf "$run_dir"; die_usage ;;
  esac || { echo "could not build the run folder"; cmd_cleanup "$run_dir" >/dev/null; return 1; }
  if [ "$with" = with ]; then
    mkdir -p "$run_dir/skill" && cp -R "$skill" "$run_dir/skill/" && rm -rf "${run_dir:?}/skill/$name/evals" \
      || { echo "could not copy the skill"; cmd_cleanup "$run_dir" >/dev/null; return 1; }
  fi
  echo "run dir: $run_dir"
}

cmd_check() {
  local snap="$1"
  [ -f "$snap" ] || { echo "no such snapshot: $snap"; return 1; }
  # If the tree cannot be read, its state differs from the snapshot: reported as changed, never as unchanged.
  if tree_state | diff -q "$snap" - >/dev/null; then echo "unchanged"; else echo "changed: a run wrote outside its copy"; tree_state | diff "$snap" -; return 1; fi
}

# Remove only a folder that `run` made: it holds the marker, and the marker names this exact folder.
cmd_cleanup() {
  local run_dir="$1" abs
  abs="$(cd "$run_dir" 2>/dev/null && pwd -P)" && [ -f "$abs/$MARKER" ] && [ "$(cat "$abs/$MARKER")" = "$abs" ] \
    || { echo "not a run folder made by isolate.sh run: $run_dir"; return 1; }
  if [ -e "$abs/repo/.git" ] && [ ! -d "$abs/repo/.git" ]; then
    git worktree remove --force "$abs/repo" 2>/dev/null || echo "worktree not removed; isolate.sh finish prunes it: $abs/repo"
  fi
  rm -rf "${abs:?}" && echo "removed: $abs"
}

cmd_finish() { git worktree prune && git worktree list; }

[ $# -ge 1 ] || die_usage
cmd="$1"; shift
case "$cmd" in
  preflight) [ $# -eq 0 ] || die_usage; cmd_preflight ;;
  unchanged) [ $# -ge 2 ] && [ $# -le 3 ] || die_usage; cmd_unchanged "$@" ;;
  baseline) [ $# -eq 1 ] || die_usage; cmd_baseline "$@" ;;
  run) [ $# -ge 3 ] && [ $# -le 4 ] || die_usage; cmd_run "$1" "$2" "$3" "${4:-}" ;;
  check) [ $# -eq 1 ] || die_usage; cmd_check "$@" ;;
  cleanup) [ $# -eq 1 ] || die_usage; cmd_cleanup "$@" ;;
  finish) [ $# -eq 0 ] || die_usage; cmd_finish ;;
  *) die_usage ;;
esac
