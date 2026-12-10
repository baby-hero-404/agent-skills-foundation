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
  layout [<root>]                               list every skill and namespace folder under <root> (default .): the one place that says where skills live
  paths <skill-path>                            print the skill id, its cases directory and its reports directory (the one place these paths are defined)
  paths --workflow <name>                       the same two directories for a multi-skill workflow
  paths --roots                                 print the evaluation root folders (evals, cases, workflows, reports, fixtures)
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
# Single source of truth for the evaluation directory layout (AGENTS.md rule 9).
# Every script and checker reads these roots from `isolate.sh layout` / `isolate.sh paths`.
EVALS_ROOT="evals"
CASES_ROOT="$EVALS_ROOT/cases"
WORKFLOWS_ROOT="$EVALS_ROOT/workflows"
REPORTS_ROOT="$EVALS_ROOT/reports"
FIXTURES_SUB="files"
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

# Resolve the skill namespace/name (<ns>/<name>) and evals directory from <skill-path> (E10).
# Single source of truth for path-to-ID mapping. Supports both the new layout (evals/cases/<ns>/<name>)
# and the legacy layout ($skill/evals or <parent>/evals/<name>) during the Phase 2 -> Phase 3 transition.
resolve_skill_id() {
  local s="${1%/}" rel ns name
  rel="$(repo_rel "$s" 2>/dev/null || printf '%s\n' "${s#./}")"
  case "$rel" in
    skills/*)
      name="${rel#skills/}"
      case "$name" in */*) ;; *) printf 'meta/%s\n' "$name"; return 0 ;; esac ;;
    packs/*/*)
      ns="${rel#packs/}"; ns="${ns%%/*}"; name="${rel#packs/"$ns"/}"
      case "$name" in */*) ;; *) printf '%s/%s\n' "$ns" "$name"; return 0 ;; esac ;;
    extensions/*/skills/*)
      ns="${rel#extensions/}"; ns="${ns%%/*}"; name="${rel#extensions/"$ns"/skills/}"
      case "$name" in */*) ;; *) printf '%s/%s\n' "$ns" "$name"; return 0 ;; esac ;;
    examples/*/skills/*)
      ns="${rel#examples/}"; ns="${ns%%/*}"; name="${rel#examples/"$ns"/skills/}"
      case "$name" in */*) ;; *) printf '%s/%s\n' "$ns" "$name"; return 0 ;; esac ;;
  esac
  return 1
}

resolve_evals_dir() {
  local s="${1%/}" rel id n pack_evals new_dir
  rel="$(repo_rel "$s" 2>/dev/null || printf '%s\n' "${s#./}")"
  n="$(basename "$rel")"
  if id="$(resolve_skill_id "$s")"; then
    new_dir="$CASES_ROOT/$id"
    if [ -f "$new_dir/cases.md" ] || [ -d "$new_dir" ]; then
      printf '%s\n' "$new_dir"
      return 0
    fi
    if [ -f "$rel/evals/cases.md" ]; then
      printf '%s/evals\n' "$rel"
      return 0
    fi
    pack_evals="$(dirname "$rel")/evals/$n"
    if [ -d "$pack_evals" ]; then
      printf '%s\n' "$pack_evals"
      return 0
    fi
    printf '%s\n' "$new_dir"
    return 0
  fi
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
    [[ "$case_n" =~ ^case-[0-9]+$ ]] || die_usage
    n="${case_n#case-}"
    old_pre="$(git show "$commit:$evals_dir/cases.md" 2>/dev/null | case_preamble)"
    new_pre="$(case_preamble < "$evals_dir/cases.md" 2>/dev/null)"
    if [ "$old_pre" != "$new_pre" ]; then changed="$evals_dir/cases.md (setup)"; fi
    old="$(git show "$commit:$evals_dir/cases.md" 2>/dev/null | case_block "$n")"
    new="$(case_block "$n" < "$evals_dir/cases.md" 2>/dev/null)"
    if [ -z "$old" ] || [ -z "$new" ]; then changed="$changed"$'\n'"$evals_dir/cases.md ($case_n missing at the commit or now)"
    elif [ "$old" != "$new" ]; then changed="$changed"$'\n'"$evals_dir/cases.md ($case_n text)"; fi
    watch_paths+=("$evals_dir/$FIXTURES_SUB/$case_n")
    if [ -d "$evals_dir/$FIXTURES_SUB" ]; then
      while IFS= read -r p; do
        case "$(basename "$p")" in case-[0-9]*) continue ;; esac
        watch_paths+=("$p")
      done < <(find "$evals_dir/$FIXTURES_SUB" -mindepth 1 -maxdepth 1 | LC_ALL=C sort)
    fi
    while IFS= read -r ref; do
      [ -n "$ref" ] && watch_paths+=("$evals_dir/$FIXTURES_SUB/$ref")
    done < <(printf '%s\n%s\n' "$old_pre" "$new_pre" | grep -oE 'case-[0-9]+(/[A-Za-z0-9._-]+)*' | LC_ALL=C sort -u)
    # The case's inputs, followed through every level: the fixture paths its initial state names ("case-1/..."), and the
    # initial state and fixtures of each case it names ("same as Case 4"), then of each case those name, and so on.
    # A named case missing at the commit or now cannot be shown unchanged, so it counts as a change.
    local -a queue=("$n") seen_cases=("$n")
    local cur old_is new_is k all_old
    all_old="$(git show "$commit:$evals_dir/cases.md" 2>/dev/null)"
    while [ "${#queue[@]}" -gt 0 ]; do
      cur="${queue[0]}"; queue=("${queue[@]:1}")
      if [ "$cur" = "$n" ]; then
        old_is="$(printf '%s\n' "$old" | case_initial_state)"; new_is="$(printf '%s\n' "$new" | case_initial_state)"
      else
        old_is="$(printf '%s\n' "$all_old" | case_block "$cur" | case_initial_state)"
        new_is="$(case_block "$cur" < "$evals_dir/cases.md" 2>/dev/null | case_initial_state)"
        if [ -z "$old_is" ] || [ -z "$new_is" ]; then changed="$changed"$'\n'"$evals_dir/cases.md (Case $cur, inherited by $case_n, missing at the commit or now)"
        elif [ "$old_is" != "$new_is" ]; then changed="$changed"$'\n'"$evals_dir/cases.md (Case $cur initial state, inherited by $case_n)"; fi
        watch_paths+=("$evals_dir/$FIXTURES_SUB/case-$cur")
      fi
      while IFS= read -r ref; do
        [ -n "$ref" ] && watch_paths+=("$evals_dir/$FIXTURES_SUB/$ref")
      done < <(printf '%s\n%s\n' "$old_is" "$new_is" | grep -oE 'case-[0-9]+(/[A-Za-z0-9._-]+)*' | LC_ALL=C sort -u)
      while IFS= read -r k; do
        [ -n "$k" ] || continue
        case " ${seen_cases[*]} " in *" $k "*) continue ;; esac
        seen_cases+=("$k"); queue+=("$k")
      done < <(printf '%s\n%s\n' "$old_is" "$new_is" | grep -oE 'Case [0-9]+' | sed 's/^Case //' | LC_ALL=C sort -u)
    done
    # Shared fixtures that existed at the commit but are gone now (or renamed) are not found by looking at the current tree.
    while IFS= read -r p; do
      case "$(basename "$p")" in case-[0-9]*) continue ;; esac
      watch_paths+=("$p")
    done < <(git ls-tree --name-only "$commit" "$evals_dir/$FIXTURES_SUB/" 2>/dev/null)
    mapfile -t watch_paths < <(printf '%s\n' "${watch_paths[@]}" | awk '!seen[$0]++')
    changed="$changed$(printf '\n'; git diff --name-only "$commit" -- "${watch_paths[@]}"; git ls-files --others --exclude-standard -- "${watch_paths[@]}")"
    # A case whose initial state is the project itself starts from the repository: any change to it (outside the skill and
    # its evals) changes the case's input.
    if printf '%s\n%s\n' "$old" "$new" | case_initial_state | grep -qiE 'this (repository|repo|project)|the project( itself)?|project itself'; then
      changed="$changed$(printf '\n'; git diff --name-only "$commit" -- . ":!$skill" ":!$evals_dir" ":!$EVALS_ROOT" ":!$CASES_ROOT" ":!$WORKFLOWS_ROOT" ":!$REPORTS_ROOT"; git ls-files --others --exclude-standard -- . ":!$skill" ":!$evals_dir" ":!$EVALS_ROOT" ":!$CASES_ROOT" ":!$WORKFLOWS_ROOT" ":!$REPORTS_ROOT")"
    fi
  fi
  changed="$(printf '%s\n' "$changed" | sed '/^$/d')"
  if [ -z "$changed" ]; then echo "unchanged"; else echo "changed:"; printf '%s\n' "$changed" | sed 's/^/  /'; return 1; fi
}

# Reports of skill <id> live in $REPORTS_ROOT/<id>/ (E1, E10): defined here, like the cases directory.
reports_dir_for() { printf '%s/%s\n' "$REPORTS_ROOT" "$1"; }

# Where skills and namespaces live (the same table as resolve_skill_id, in the other direction). Prints, paths relative to <root>:
#   skill <ns>/<name> <path>            skills/<name> is meta; packs/<pack>/<name>; extensions/<ext>/skills/<name>; examples/<profile>/skills/<name>
#   namespace <kind> <ns> <path>        kind is pack, extension or example
cmd_layout() {
  local root="${1:-.}"
  [ -d "$root" ] || { echo "no such folder: $root"; return 1; }
  (
    cd "$root" || exit 1
    export LC_ALL=C
    local d nsd kind base sub ns
    for d in skills/*/; do [ -f "${d}SKILL.md" ] && printf 'skill meta/%s %s\n' "$(basename "$d")" "${d%/}"; done
    for kind in pack extension example; do
      case "$kind" in pack) base=packs ;; extension) base=extensions ;; *) base=examples ;; esac
      for nsd in "$base"/*/; do
        [ -d "$nsd" ] || continue
        ns="$(basename "$nsd")"
        printf 'namespace %s %s %s\n' "$kind" "$ns" "${nsd%/}"
        if [ "$kind" = pack ]; then sub="$nsd"; else sub="${nsd}skills/"; fi
        for d in "$sub"*/; do [ -f "${d}SKILL.md" ] && printf 'skill %s/%s %s\n' "$ns" "$(basename "$d")" "${d%/}"; done
      done
    done
    exit 0
  )
}

cmd_paths() {
  if [ "${1:-}" = "--roots" ]; then
    echo "evals root: $EVALS_ROOT"
    echo "cases root: $CASES_ROOT"
    echo "workflows root: $WORKFLOWS_ROOT"
    echo "reports root: $REPORTS_ROOT"
    echo "fixtures sub: $FIXTURES_SUB"
    return 0
  fi
  if [ "${1:-}" = "--workflow" ]; then
    [[ "${2:-}" =~ ^[A-Za-z0-9][A-Za-z0-9._-]*$ ]] || die_usage
    echo "cases dir: $WORKFLOWS_ROOT/$2"
    echo "reports dir: $(reports_dir_for "workflows/$2")"
    return 0
  fi
  local skill="${1%/}" id
  id="$(resolve_skill_id "$skill")" || { echo "not a skill path of this layout: $skill"; return 1; }
  echo "skill id: $id"
  echo "cases dir: $(resolve_evals_dir "$skill")"
  echo "reports dir: $(reports_dir_for "$id")"
}

cmd_baseline() {
  local skill="${1%/}" snap top abs evals_dir id tree_id="" cases_commit=""
  [ -d "$skill" ] || { echo "no such skill folder: $skill"; return 1; }
  git rev-parse --short HEAD || return 1
  top="$(git rev-parse --show-toplevel)"; abs="$(cd "$skill" && pwd -P)"
  case "$abs/" in
    "$top"/*)
      if [ -n "$(git status --porcelain -- "$skill")" ]; then echo "uncommitted changes: yes"; else echo "uncommitted changes: no"; fi
      if id="$(resolve_skill_id "$skill")"; then echo "skill id: $id"; echo "reports dir: $(reports_dir_for "$id")"; fi
      evals_dir="$(resolve_evals_dir "$skill")"
      echo "cases dir: $evals_dir"
      if [ ! -d "$evals_dir" ]; then
        echo "cases tree: missing"
      elif [ -n "$(git status --porcelain -- "$evals_dir")" ]; then
        echo "cases tree: uncommitted"
      elif tree_id="$(git rev-parse --verify -q "HEAD:$evals_dir" 2>/dev/null)"; then
        cases_commit="$(git log -1 --format=%H -- "$evals_dir" 2>/dev/null || true)"
        [ -n "$cases_commit" ] && echo "cases commit: $cases_commit"
        echo "cases tree: $tree_id"
      else
        echo "cases tree: uncommitted"
      fi ;;
    *) echo "uncommitted changes: not checked (skill is outside this repository: $skill)" ;;
  esac
  snap="$(mktemp)" && tree_state > "$snap" && echo "snapshot: $snap"
}

# The state of the working tree that a run must not change: `git status` (untracked files listed one by one), plus a
# content hash of every file that differs from HEAD or is untracked. Two contents with the same status line differ here.
# File names are read NUL-separated, never from quoted text: Git quotes non-ASCII names ("t\341\273\207p.txt"), and a
# quoted name is not a path on disk, so its file would go unhashed.
tree_state() {
  local top
  top="$(git rev-parse --show-toplevel)" || return 1
  (
    cd "$top" || exit 1
    git status --porcelain --untracked-files=all || exit 1
    { git diff --name-only -z HEAD 2>/dev/null || git ls-files -z; git ls-files -z --others --exclude-standard; } | LC_ALL=C sort -zu |
      while IFS= read -r -d '' p; do
        if [ -f "$p" ]; then printf 'sha256 %s %q\n' "$(sha256sum < "$p" | cut -d' ' -f1)" "$p"; fi
      done
  )
}

# The path of $1 relative to the top of this repository, or fail if it is not inside it.
repo_rel() {
  local top abs
  top="$(cd "$(git rev-parse --show-toplevel)" && pwd -P)" && abs="$(cd "$1" 2>/dev/null && pwd -P)" || return 1
  case "$abs" in "$top"/?*) printf '%s\n' "${abs#"$top"/}" ;; *) return 1 ;; esac
}

# Remove <rel> inside the run folder $1, only if the real path of its parent is inside that folder.
rm_inside() {
  local base="$1" rel="$2" parent
  case "/$rel/" in //|*/../*|*/./*) echo "refused to remove: $rel" >&2; return 1 ;; esac
  [ -e "$base/$rel" ] || [ -L "$base/$rel" ] || return 0
  parent="$(cd "$base/$(dirname "$rel")" 2>/dev/null && pwd -P)" || return 1
  case "$parent/" in
    "$base"/*) rm -rf -- "${parent:?}/$(basename "$rel")" ;;
    *) echo "refused to remove outside the run folder: $rel" >&2; return 1 ;;
  esac
}

cmd_run() {
  local skill="${1%/}" case_n="$2" mode="$3" with="$4" run_dir name evals_dir fixtures skill_rel evals_rel="" legacy_pack_evals=""
  [ -z "$with" ] || [ "$with" = with ] || die_usage
  case "$mode" in fixture|project|plain) ;; *) die_usage ;; esac
  [[ "$case_n" =~ ^case-[0-9]+$ ]] || die_usage
  [ -d "$skill" ] || { echo "no such skill folder: $skill"; return 1; }
  name="$(basename "$skill")"
  case "$name" in .|..|'') echo "not a skill folder: $skill"; return 1 ;; esac
  evals_dir="$(resolve_evals_dir "$skill")"
  fixtures="$evals_dir/$FIXTURES_SUB/$case_n"
  # project and plain copy the repository and then remove the skill from the copy: that path must be inside the repository.
  if [ "$mode" != fixture ]; then
    skill_rel="$(repo_rel "$skill")" || { echo "the skill must be inside this repository for a $mode run: $skill"; return 1; }
    legacy_pack_evals="$(dirname "$skill_rel")/evals/$name"
    evals_rel="$(repo_rel "$evals_dir" 2>/dev/null || true)"
  fi
  run_dir="$(mktemp -d)" || return 1
  run_dir="$(cd "$run_dir" && pwd -P)" && printf '%s\n' "$run_dir" > "$run_dir/$MARKER" || { rm -rf "$run_dir"; return 1; }
  add_fixtures() { if [ -d "$fixtures" ]; then cp -R "$fixtures/." "$run_dir/repo/"; fi; }
  strip_evals() {
    rm_inside "$run_dir" "repo/$skill_rel" && rm_inside "$run_dir" "repo/$EVALS_ROOT" \
      && rm_inside "$run_dir" "repo/$CASES_ROOT" && rm_inside "$run_dir" "repo/$WORKFLOWS_ROOT" && rm_inside "$run_dir" "repo/$REPORTS_ROOT" \
      && rm_inside "$run_dir" "repo/.evals" \
      && rm_inside "$run_dir" "repo/$legacy_pack_evals" \
      && { [ -z "$evals_rel" ] || rm_inside "$run_dir" "repo/$evals_rel"; }
  }
  case "$mode" in
    fixture)
      mkdir "$run_dir/repo" && git -C "$run_dir/repo" init -q || return 1
      add_fixtures
      git -C "$run_dir/repo" add -A
      git_eval -C "$run_dir/repo" commit -q --allow-empty -m "initial state" ;;
    project)
      git worktree add --detach "$run_dir/repo" HEAD >/dev/null 2>&1 || { echo "git worktree failed"; rm -rf "$run_dir"; return 1; }
      strip_evals && add_fixtures ;;
    plain)
      # The run folder may sit inside the project (a temp folder under the repository): copying it into itself fails, so
      # the top-level entry that holds it is left out. It holds only run folders and scratch files, which the run never needs.
      mkdir "$run_dir/repo" || return 1
      plain_skip="$(pwd -P)"; plain_skip="${run_dir#"$plain_skip"/}"; [ "$plain_skip" = "$run_dir" ] && plain_skip="" || plain_skip="${plain_skip%%/*}"
      find . -mindepth 1 -maxdepth 1 ${plain_skip:+! -name "$plain_skip"} -exec cp -R {} "$run_dir/repo/" \; || return 1
      strip_evals && add_fixtures ;;
  esac || { echo "could not build the run folder"; cmd_cleanup "$run_dir" >/dev/null; return 1; }
  if [ "$with" = with ]; then
    mkdir -p "$run_dir/skill" && cp -R "$skill" "$run_dir/skill/" && rm_inside "$run_dir" "skill/$name/evals" && rm_inside "$run_dir" "skill/$name/tests" \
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
  layout) [ $# -le 1 ] || die_usage; cmd_layout "$@" ;;
  paths) if [ "${1:-}" = "--roots" ]; then [ $# -eq 1 ] || die_usage; elif [ "${1:-}" = "--workflow" ]; then [ $# -eq 2 ] || die_usage; else [ $# -eq 1 ] || die_usage; fi; cmd_paths "$@" ;;
  baseline) [ $# -eq 1 ] || die_usage; cmd_baseline "$@" ;;
  run) [ $# -ge 3 ] && [ $# -le 4 ] || die_usage; cmd_run "$1" "$2" "$3" "${4:-}" ;;
  check) [ $# -eq 1 ] || die_usage; cmd_check "$@" ;;
  cleanup) [ $# -eq 1 ] || die_usage; cmd_cleanup "$@" ;;
  finish) [ $# -eq 0 ] || die_usage; cmd_finish ;;
  *) die_usage ;;
esac
