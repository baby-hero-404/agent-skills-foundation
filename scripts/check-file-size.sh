#!/usr/bin/env bash
# Catch a text file that grew far beyond any real one, for example after a bad scripted edit that repeated a block
# thousands of times (prompt-base-lessons/tasks.md grew from 46 KB to 64 MB in one commit while every other check stayed
# green). Reads only; never uses the network.
# Checked: *.md, *.sh, *.py and *.json under <root>. Not checked: .git, node_modules, .tools, .evals, .venv and
# graphify-out (dependencies, run folders and generated data). The limit is 524288 bytes (512 KiB), about five times
# the largest real file today; set ASF_MAX_FILE_BYTES to change it.
# Usage: check-file-size.sh [<repository-root>]. Exit: 0 ok, 1 a file is over the limit, 64 usage.

set -o pipefail
[ $# -le 1 ] || { echo "usage: check-file-size.sh [<repository-root>]" >&2; exit 64; }
root="${1:-.}"
[ -d "$root" ] || { echo "usage: check-file-size.sh [<repository-root>] (missing $root)" >&2; exit 64; }
limit="${ASF_MAX_FILE_BYTES:-524288}"
[[ "$limit" =~ ^[1-9][0-9]*$ ]] || { echo "check-file-size.sh: ASF_MAX_FILE_BYTES must be a positive integer, got: $limit" >&2; exit 64; }

# POSIX find and wc only (no -printf, which BSD find on macOS lacks): find lists the files over the limit, wc gives the size.
list="$(cd "$root" && find . \( -name .git -o -name node_modules -o -name .tools -o -name .evals -o -name .venv -o -name graphify-out \) -prune -o \
  -type f \( -name '*.md' -o -name '*.sh' -o -name '*.py' -o -name '*.json' \) -size +"${limit}"c -print | LC_ALL=C sort)" || {
  echo "check-file-size.sh: could not scan $root" >&2; exit 1; }

if [ -n "$list" ]; then
  while IFS= read -r path; do
    size="$(wc -c < "$root/$path" | tr -d ' ')"
    echo "${path#./}: $size bytes, over the limit of $limit (a block repeated by a scripted edit?)"
  done <<<"$list"
  exit 1
fi
echo "file size: no *.md, *.sh, *.py or *.json over $limit bytes"
exit 0
