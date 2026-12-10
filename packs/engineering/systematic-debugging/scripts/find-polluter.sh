#!/usr/bin/env bash
# Find which test file creates an unwanted file or folder by running the test files one at a time.
# Usage: find-polluter.sh <path> <test-file-pattern> <command>
#   <path>     the file or folder that appears (must NOT exist before the run)
#   <pattern>  a find -path pattern relative to the current directory, for example 'tests/test_*.sh' or 'src/**/*.test.ts'
#   <command>  runs one test file; the file path is added as its last argument, for example 'bash' or 'npm test --'
# Needs bash, find and sort. Runs the given command, so run it only on a project you trust.
# Exit: 0 found (prints the test file), 1 every test ran and none created the path,
#       2 not conclusive (the path already existed, no test file matched, or no test run succeeded), 64 usage.

set -o pipefail
[ $# -eq 3 ] || { echo "usage: find-polluter.sh <path> <test-file-pattern> <command>" >&2; exit 64; }
target="$1"; pattern="${2#./}"; cmd="$3"

if [ -e "$target" ]; then
  echo "NOT CONCLUSIVE: $target already exists. Remove it first, then run again." >&2
  exit 2
fi

# find -path cannot match '**/' against zero levels, so also try the pattern with '**/' collapsed.
files="$(find . \( -path "./$pattern" -o -path "./${pattern//\*\*\//}" \) -type f | sort -u)"
if [ -z "$files" ]; then
  echo "NOT CONCLUSIVE: no test file matches '$2'." >&2
  exit 2
fi

total="$(printf '%s\n' "$files" | wc -l | tr -d ' ')"
count=0; succeeded=0
while IFS= read -r f; do
  count=$((count + 1))
  echo "[$count/$total] $f"
  if bash -c "$cmd \"\$1\"" _ "$f" >/dev/null 2>&1; then succeeded=$((succeeded + 1)); fi
  if [ -e "$target" ]; then
    echo "FOUND: $f creates $target"
    exit 0
  fi
done <<<"$files"

if [ "$succeeded" -eq 0 ]; then
  echo "NOT CONCLUSIVE: $total test files ran and none exited with success, so the command may not be running the tests." >&2
  exit 2
fi
echo "No test file created $target ($succeeded of $total exited with success)."
echo "Skipped tests still exit with success, so check the command really ran them."
exit 1
