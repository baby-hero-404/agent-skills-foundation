#!/usr/bin/env bash
# List the published skills of repository clones (root evals/ and legacy */evals/files/* fixtures are skipped), and the commit that was read.
# Usage: repo-skills.sh [--exclude <relpath>]... <folder>...
#   <folder> is a clone, or a folder that holds clones, directly or one level deeper: every clone in it is listed.
# For each clone it prints "clone: <path>", "commit: <hash>" and its SKILL.md files. The last lines say which clones were listed, and
# which were not and why. A clone that git is still writing, or that failed, is not listed: its files are not complete.
# Reads only; never runs anything inside the clone, never uses the network.
# Needs bash, coreutils and git. Exit: 0 every clone listed, 1 a clone not listed or no clone in a folder, 64 usage.

usage() { echo "usage: repo-skills.sh [--exclude <relpath>]... <clone, or folder with clones>..." >&2; exit 64; }
excludes=()
while [ $# -gt 0 ]; do
  case "$1" in
    --exclude) [ $# -ge 2 ] || usage; excludes+=("${2%/}"); shift 2 ;;
    -*) usage ;;
    *) break ;;
  esac
done
[ $# -ge 1 ] || usage
if [ -n "${ASF_ISOLATE:-}" ] && [ -f "$ASF_ISOLATE" ]; then
  while IFS= read -r ln; do
    case "$ln" in
      "evals root: "*|"cases root: "*|"workflows root: "*|"reports root: "*)
        v="${ln#*: }"; [ -n "$v" ] && excludes+=("${v%/}") ;;
    esac
  done < <(bash "$ASF_ISOLATE" paths --roots 2>/dev/null)
fi

listed=(); problems=()
list() { # <clone>
  local dir="$1" commit index ex extra_args=()
  # git is given the .git of the clone itself: without it, a broken clone inside another repository would show the commit of that one.
  commit="$(git --git-dir="$dir/.git" rev-parse --verify --quiet HEAD 2>/dev/null)" ||
    { problems+=("$dir: it has no commit. git clone is still running, or it failed"); return; }
  # git clone sets HEAD first, then writes the files, and writes the index last.
  index="$(git --git-dir="$dir/.git" rev-parse --git-path index 2>/dev/null)"
  [ -f "$index" ] || { problems+=("$dir: its files are not all written. git clone is still running, or it was stopped"); return; }
  for ex in ${excludes[@]+"${excludes[@]}"}; do
    [ -n "$ex" ] && extra_args+=(-not -path "$dir/$ex/*")
  done
  echo "clone: $dir"
  echo "commit: $commit"
  find "$dir" -name SKILL.md -not -path '*/node_modules/*' -not -path '*/.git/*' -not -path "$dir/evals/*" -not -path "$dir/.evals/*" -not -path '*/evals/files/*' ${extra_args[@]+"${extra_args[@]}"} | sort
  listed+=("$dir")
}
seen=()
for arg in "$@"; do
  arg="${arg%/}"; found=0
  for c in "$arg" "$arg"/* "$arg"/*/*; do
    [ -e "$c/.git" ] || continue
    found=1
    # Not twice, and not a repository inside a clone.
    for s in ${seen[@]+"${seen[@]}"}; do case "$c/" in "$s"/*) continue 2 ;; esac; done
    seen+=("$c"); list "$c"
  done
  [ $found = 1 ] || problems+=("$arg: not a git clone, and no clone in it")
done
echo "listed: ${#listed[@]} clone(s)"
for c in ${listed[@]+"${listed[@]}"}; do echo "  $c"; done
[ ${#problems[@]} -gt 0 ] || exit 0
for p in "${problems[@]}"; do echo "NOT LISTED: $p"; done
echo "NEXT: wait until every git clone has ended, clone again what failed, then run this command again. A repository that is not listed was not searched: do not name it under Searched."
exit 1
