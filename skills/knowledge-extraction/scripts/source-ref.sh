#!/usr/bin/env bash
# Print the whole source string of a file row, found from the quote and never typed by hand. The line is the one that
# holds the quote, so it cannot be miscounted; the quote must sit on exactly one line. The form is chosen here (SKILL.md, Step 4):
#   file <path>:<line>@<full HEAD commit>   the file is tracked, unchanged since HEAD, and the repository holds no risky setting
#   file <path>:<line> sha256:<hex>         any other file (untracked, changed, outside the repository, or a risky setting)
# Reads one file and runs only read-only git commands with fsmonitor, hooks and external diff off; writes nothing.
# Run from the repository root. Usage: bash source-ref.sh '<file>' '<excerpt>'. Pass both arguments literally (SKILL.md, Step 4).
# Needs bash, coreutils, grep, git (for the commit form).
# Exit: 0 ok, 1 refused (no such file, link, bad path, quote not found or on several lines), 64 usage.

set -o pipefail
[ $# = 2 ] || { echo "usage: bash source-ref.sh '<file>' '<excerpt>' (literal arguments)" >&2; exit 64; }
f="$1"; q="$2"
[ -n "$q" ] || { echo "source-ref.sh: the quote is empty" >&2; exit 64; }
case "$q" in *$'\n'*) echo "source-ref.sh: a quote must be on one line; give the part of one line" >&2; exit 1 ;; esac
case "$f" in ''|/*|*..*|*$'\n'*) echo "source-ref.sh: use a path inside the working folder, without '..': $f" >&2; exit 1 ;; esac
[ -L "$f" ] && { echo "source-ref.sh: $f is a link; do not read it" >&2; exit 1; }
[ -f "$f" ] || { echo "source-ref.sh: no such file: $f" >&2; exit 1; }
hits="$(grep -n -F -e "$q" -- "$f" | cut -d: -f1)"
count="$(printf '%s' "$hits" | grep -c .)"
[ "$count" -ge 1 ] || { echo "source-ref.sh: the quote is not in $f; copy it word for word from one line" >&2; exit 1; }
[ "$count" = 1 ] || { echo "source-ref.sh: the quote is on $count lines ($(printf '%s' "$hits" | tr '\n' ' ')); quote more of the line" >&2; exit 1; }
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
G=(git -c core.fsmonitor=false -c core.hooksPath=/dev/null -c core.quotePath=false)
head="$("${G[@]}" rev-parse --verify --quiet 'HEAD^{commit}' 2>/dev/null)"
cfg="$(bash "$HERE/git-read.sh" config 2>/dev/null)"   # into a variable: grep -q ends early and would break the pipe under pipefail
if [ -n "$head" ] && printf '%s\n' "$cfg" | grep -q '^risky: none$' \
   && "${G[@]}" ls-files --error-unmatch -- "$f" >/dev/null 2>&1 \
   && "${G[@]}" diff --quiet --no-ext-diff --no-textconv HEAD -- "$f" 2>/dev/null; then
  printf 'file %s:%s@%s\n' "$f" "$hits" "$head"; exit 0
fi
sum="$(bash "$HERE/store.sh" sum "$f")" || exit 1
printf 'file %s:%s sha256:%s\n' "$f" "$hits" "$sum"
