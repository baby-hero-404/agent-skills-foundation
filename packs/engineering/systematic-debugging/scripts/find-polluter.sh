#!/usr/bin/env bash
# Find which test file creates an unwanted file or folder by running the test files one at a time.
# Usage: find-polluter.sh <path> <test-file-pattern> <runner> [args...]
#   <path>     the file or folder that appears (must NOT exist before the run)
#   <pattern>  a find -path pattern relative to the current directory, for example 'tests/test_*.sh' or 'src/**/*.test.ts'
#   <runner>   approved executable and separate arguments, e.g. bash or npm test --; the test file is appended
# Needs bash, find and sort -z. Inspect the tests first; the runner executes project code.
# Exit: 0 found (prints the test file), 1 every test ran and none created the path,
#       2 not conclusive (the path already existed, no test file matched, or no test run succeeded), 64 usage.

set -o pipefail
[ $# -ge 3 ] || { echo "usage: find-polluter.sh <path> <test-file-pattern> <runner> [args...]" >&2; exit 64; }
target="$1"; pattern="${2#./}"; shift 2

occupied() { [ -e "$target" ] || [ -L "$target" ]; }
if occupied; then
  echo "NOT CONCLUSIVE: $target already exists. Leave it in place and use a clean workspace." >&2
  exit 2
fi

# find -path cannot match '**/' against zero levels, so also try the pattern with '**/' collapsed.
files=()
while IFS= read -r -d '' f; do files+=("$f"); done < <(
  find . \( -path "./$pattern" -o -path "./${pattern//\*\*\//}" \) -type f -print0 | sort -zu
)
total=${#files[@]}
if [ "$total" -eq 0 ]; then
  echo "NOT CONCLUSIVE: no test file matches '$2'." >&2
  exit 2
fi

count=0; succeeded=0
for f in "${files[@]}"; do
  count=$((count + 1))
  echo "[$count/$total] $f"
  if "$@" "$f" >/dev/null 2>&1; then succeeded=$((succeeded + 1)); fi
  if occupied; then
    echo "FOUND: $f creates $target"
    exit 0
  fi
done

if [ "$succeeded" -eq 0 ]; then
  echo "NOT CONCLUSIVE: $total test files ran and none exited with success, so the command may not be running the tests." >&2
  exit 2
fi
echo "No test file created $target ($succeeded of $total exited with success)."
echo "Skipped tests still exit with success, so check the command really ran them."
exit 1
