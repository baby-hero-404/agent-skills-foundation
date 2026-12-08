#!/usr/bin/env bash
# Make clean, isolated copies of a workspace for skill evaluation runs.
# Usage and exit codes: references/isolation.md. Run from the root of the repository that holds the skill.
# Writes only inside the folders it creates (mktemp) and the git worktree list; never uses the network.
# Needs bash, coreutils and git.

set -o pipefail

usage() {
  cat <<'EOF2'
isolate.sh <command> [arguments]
  baseline <skill-path>                         print commit, "uncommitted changes: yes|no" for the skill, and the snapshot file
  run <skill-path> <case-N> fixture [with]      new run folder with a fresh repository of the case's fixture files; "with" adds the skill copy
  run <skill-path> <case-N> project [with]      same, from a detached worktree of HEAD without the committed skill
  run <skill-path> <case-N> plain [with]        same, from a plain copy of the project (no git)
  check <snapshot>                              compare the working tree with the snapshot
  cleanup <run-dir>                             remove a run folder (and its worktree)
  finish                                        prune worktrees and list them
Exit: 0 ok, 1 refused or differs, 64 usage.
EOF2
}
die_usage() { usage >&2; exit 64; }
git_eval() { git -c user.name=eval -c user.email=eval@localhost "$@"; }

cmd_baseline() {
  local skill="$1" snap top abs
  [ -d "$skill" ] || { echo "no such skill folder: $skill"; return 1; }
  git rev-parse --short HEAD || return 1
  top="$(git rev-parse --show-toplevel)"; abs="$(cd "$skill" && pwd -P)"
  case "$abs/" in
    "$top"/*) if [ -n "$(git status --porcelain -- "$skill")" ]; then echo "uncommitted changes: yes"; else echo "uncommitted changes: no"; fi ;;
    *) echo "uncommitted changes: not checked (skill is outside this repository: $skill)" ;;
  esac
  snap="$(mktemp)" && git status --porcelain > "$snap" && echo "snapshot: $snap"
}

cmd_run() {
  local skill="$1" case_n="$2" mode="$3" with="$4" run_dir name fixtures
  [ -z "$with" ] || [ "$with" = with ] || die_usage
  [ -d "$skill" ] || { echo "no such skill folder: $skill"; return 1; }
  name="$(basename "$skill")"
  fixtures="$skill/evals/files/$case_n"
  run_dir="$(mktemp -d)" || return 1
  add_fixtures() { if [ -d "$fixtures" ]; then cp -R "$fixtures/." "$run_dir/repo/"; fi; }
  case "$mode" in
    fixture)
      mkdir "$run_dir/repo" && git -C "$run_dir/repo" init -q || return 1
      add_fixtures
      git -C "$run_dir/repo" add -A
      git_eval -C "$run_dir/repo" commit -q --allow-empty -m "initial state" ;;
    project)
      git worktree add --detach "$run_dir/repo" HEAD >/dev/null 2>&1 || { echo "git worktree failed"; rm -rf "$run_dir"; return 1; }
      rm -rf "${run_dir:?}/repo/$skill"
      add_fixtures ;;
    plain)
      mkdir "$run_dir/repo" && cp -R ./. "$run_dir/repo/" || return 1
      rm -rf "${run_dir:?}/repo/$skill"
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
  if git status --porcelain | diff -q "$snap" - >/dev/null; then echo "unchanged"; else echo "changed: a run wrote outside its copy"; git status --porcelain | diff "$snap" -; return 1; fi
}

cmd_cleanup() {
  local run_dir="$1"
  [ -d "$run_dir" ] && { [ -d "$run_dir/repo" ] || [ -d "$run_dir/skill" ] || [ -z "$(ls -A "$run_dir")" ]; } || { echo "not a run folder: $run_dir"; return 1; }
  git worktree remove --force "$run_dir/repo" 2>/dev/null
  rm -rf "${run_dir:?}" && echo "removed: $run_dir"
}

cmd_finish() { git worktree prune && git worktree list; }

[ $# -ge 1 ] || die_usage
cmd="$1"; shift
case "$cmd" in
  baseline) [ $# -eq 1 ] || die_usage; cmd_baseline "$@" ;;
  run) [ $# -ge 3 ] && [ $# -le 4 ] || die_usage; cmd_run "$1" "$2" "$3" "${4:-}" ;;
  check) [ $# -eq 1 ] || die_usage; cmd_check "$@" ;;
  cleanup) [ $# -eq 1 ] || die_usage; cmd_cleanup "$@" ;;
  finish) [ $# -eq 0 ] || die_usage; cmd_finish ;;
  *) die_usage ;;
esac
