#!/usr/bin/env bash
# Exercise the grading decision on completed plan rows, not report prose.
set -eu
script="$(cd "$(dirname "$0")/../../.." && pwd)/skills/skill-evaluator/scripts/verdict.sh"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
check() {
  local mode=$1 expected=$2 actual rc=0
  shift 2
  printf '%s\n' "$@" > "$tmp/plan"
  actual=$(bash "$script" "$mode" "$tmp/plan") || rc=$?
  if [[ $expected == refused ]]; then
    [[ $rc == 1 && -z $actual ]] || { echo "expected refusal; got $rc: $actual" >&2; exit 1; }
  elif [[ $rc != 0 || $actual != "$expected" ]]; then
    echo "expected $expected; got $rc: $actual" >&2; exit 1
  fi
}
check full PASS 'with pass case-1, questions: "fail?" — run ended' 'without fail case-1' 'without blocked case-2'
check full FAIL 'with fail case-2 near miss' 'with blocked case-3' 'with pass case-1'
check full INCOMPLETE 'with pass case-1 repeat 1' 'with blocked case-1 repeat 2'
check quick 'PASS (quick)' 'with reused case-1' 'without fail case-1'
check quick 'FAIL (quick)' 'with pass case-1 repeat 1' 'with fail case-1 repeat 2'
check quick 'INCOMPLETE (quick)' 'with blocked case-1' 'without reused case-1'
check full INCOMPLETE 'with pass case-1 | questions: no question' 'with blocked case-3 | blocked: no awk'
check quick 'PASS (quick)' 'without reused case-1 | reused from evals/reports/x.md' 'with pass case-3 | questions: no question'
check full refused 'case-3, with | blocked: no awk'
check full refused 'with pass case-1' 'without pending case-1'
check full refused 'without fail case-1'
check full refused 'with reused case-1'
check quick refused 'with reused case-1' 'without reused case-1'
check full refused 'with pass case-1' 'case-2 with, questions: pending'
check full refused
printf 'verdict.test.sh: all cases passed\n'
