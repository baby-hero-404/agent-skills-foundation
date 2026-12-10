#!/usr/bin/env bash
# List the published skills of a repository clone (root evals/ and legacy */evals/files/* fixtures are skipped), and the commit that was read.
# Usage: repo-skills.sh [--exclude <relpath>]... <clone-dir>. Reads only; never runs anything inside the clone, never uses the network.
# Needs bash, coreutils and git. Exit: 0 ok, 1 not a clone, 64 usage.

excludes=()
while [ $# -gt 0 ]; do
  case "$1" in
    --exclude) [ $# -ge 2 ] || { echo "usage: repo-skills.sh [--exclude <relpath>]... <clone-dir>" >&2; exit 64; }; excludes+=("${2%/}"); shift 2 ;;
    -*) echo "usage: repo-skills.sh [--exclude <relpath>]... <clone-dir>" >&2; exit 64 ;;
    *) break ;;
  esac
done
[ $# -eq 1 ] || { echo "usage: repo-skills.sh [--exclude <relpath>]... <clone-dir>" >&2; exit 64; }
dir="${1%/}"
commit="$(git -C "$dir" rev-parse HEAD 2>/dev/null)" || { echo "not a git clone: $dir"; exit 1; }
echo "commit: $commit"
extra_args=()
if [ -n "${ASF_ISOLATE:-}" ] && [ -f "$ASF_ISOLATE" ]; then
  while IFS= read -r ln; do
    case "$ln" in
      "evals root: "*|"cases root: "*|"workflows root: "*|"reports root: "*)
        v="${ln#*: }"; [ -n "$v" ] && excludes+=("${v%/}") ;;
    esac
  done < <(bash "$ASF_ISOLATE" paths --roots 2>/dev/null)
fi
for ex in ${excludes[@]+"${excludes[@]}"}; do
  [ -n "$ex" ] && extra_args+=(-not -path "$dir/$ex/*")
done
find "$dir" -name SKILL.md -not -path '*/node_modules/*' -not -path '*/.git/*' -not -path "$dir/evals/*" -not -path "$dir/.evals/*" -not -path '*/evals/files/*' ${extra_args[@]+"${extra_args[@]}"} | sort
