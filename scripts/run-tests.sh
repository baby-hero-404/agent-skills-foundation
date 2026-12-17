#!/usr/bin/env bash
# Run test scripts in parallel and print their results in the order given, as `make test` did when it ran them one by
# one: the last line of each passing test, and for the first failing test (in that order) "failed: <file>" and its full
# output. Every test runs to the end even when another fails. Each test reads stdin from /dev/null. Reads only the
# files given; writes only inside a temporary folder it removes on exit.
# Parallel runs are safe only while each test keeps its files in its own mktemp folder or session file.
# Usage: run-tests.sh [-j <jobs>] <test.sh>... (default jobs: nproc; -j 1 runs them one by one).
# Exit: 0 all passed, 1 a test failed, 64 usage.

set -o pipefail
usage() { echo "usage: run-tests.sh [-j <jobs>] <test.sh>..." >&2; exit 64; }
jobs="$(nproc 2>/dev/null || echo 1)"
if [ "${1:-}" = -j ]; then
  [[ "${2:-}" =~ ^[1-9][0-9]*$ ]] || usage
  jobs="$2"; shift 2
fi
[ $# -gt 0 ] || usage
for f in "$@"; do [ -f "$f" ] || { echo "run-tests.sh: not a file: $f" >&2; exit 64; }; done

out="$(mktemp -d)" || exit 1
trap 'rm -rf "$out"' EXIT
# One log and one exit code per test, named by its position, so the order given is kept.
i=0
for f in "$@"; do printf '%s\0%s\0' "$i" "$f"; i=$((i+1)); done \
  | xargs -0 -n 2 -P "$jobs" bash -c 'bash "$2" </dev/null >"$0/$1.log" 2>&1; echo $? >"$0/$1.rc"' "$out"

i=0
for f in "$@"; do
  if [ "$(cat "$out/$i.rc" 2>/dev/null)" != 0 ]; then
    echo "failed: $f"; cat "$out/$i.log" 2>/dev/null; exit 1
  fi
  tail -n 1 "$out/$i.log"
  i=$((i+1))
done
