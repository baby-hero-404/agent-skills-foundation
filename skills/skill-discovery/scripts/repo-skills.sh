#!/usr/bin/env bash
# List the published skills of a repository clone (test fixtures under evals/files/ are skipped), and the commit that was read.
# Usage: repo-skills.sh <clone-dir>. Reads only; never runs anything inside the clone, never uses the network.
# Needs bash, coreutils and git. Exit: 0 ok, 1 not a clone, 64 usage.

[ $# -eq 1 ] || { echo "usage: repo-skills.sh <clone-dir>" >&2; exit 64; }
dir="$1"
commit="$(git -C "$dir" rev-parse HEAD 2>/dev/null)" || { echo "not a git clone: $dir"; exit 1; }
echo "commit: $commit"
find "$dir" -name SKILL.md -not -path '*/node_modules/*' -not -path '*/.git/*' -not -path '*/evals/files/*' | sort
