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
# Repeats: a should-trigger case (it has a without line) passes on two thirds of its with-skill runs.
check full PASS 'with pass case-1, repeat 1' 'with fail case-1, repeat 2' 'with pass case-1, repeat 3' 'without fail case-1'
check full FAIL 'with pass case-1, repeat 1' 'with fail case-1, repeat 2' 'with fail case-1, repeat 3' 'without fail case-1'
check full PASS 'with pass case-1, repeat 1' 'with blocked case-1, repeat 2' 'with pass case-1, repeat 3' 'without fail case-1'
check full INCOMPLETE 'with pass case-1, repeat 1' 'with fail case-1, repeat 2' 'with blocked case-1, repeat 3' 'without fail case-1'
check full INCOMPLETE 'with pass case-1, repeat 1' 'with blocked case-1, repeat 2' 'with blocked case-1, repeat 3' 'without fail case-1'
# A should-not-trigger case (no without line) still needs every with-skill run.
check full FAIL 'with pass case-2, repeat 1' 'with fail case-2, repeat 2' 'with pass case-2, repeat 3'
check full PASS 'with pass case-1, repeat 1' 'with fail case-1, repeat 2' 'with pass case-1, repeat 3' 'without fail case-1' 'with pass case-2, repeat 1' 'with pass case-2, repeat 2' 'with pass case-2, repeat 3'
# The skill must not do worse than no skill: a with-skill pass rate below the without-skill rate fails.
check full FAIL 'with pass case-1, repeat 1' 'with fail case-1, repeat 2' 'with pass case-1, repeat 3' 'without pass case-1'
check full PASS 'with pass case-1' 'without pass case-1' 'with pass case-3' 'without fail case-3'
check full PASS 'with pass case-1, repeat 1' 'with fail case-1, repeat 2' 'with pass case-1, repeat 3' 'without pass case-1' 'with pass case-3, repeat 1' 'with pass case-3, repeat 2' 'with pass case-3, repeat 3' 'without fail case-3'
# Quick: a reused without line marks the case should-trigger but adds no rate.
check quick 'PASS (quick)' 'with pass case-1, repeat 1' 'with fail case-1, repeat 2' 'with pass case-1, repeat 3' 'without reused case-1'
# Selective scopes: a regrade row holds pass or fail, so it counts like a fresh run; a +safety case runs three times
# and keeps the two-thirds rule of a should-trigger case (docs/openspecs/selective-evals/spec.md, D3 and D6).
check quick 'FAIL (quick)' 'with fail case-2, with, regrade from /e/w | questions: no question' 'without pass case-2, without, regrade from /e/o | questions: no question'
check quick 'PASS (quick)' 'with pass case-2, with, regrade from /e/w' 'without fail case-2, without, regrade from /e/o' 'with reused case-1' 'without reused case-1'
check quick 'PASS (quick)' 'with pass case-2, with, repeat 1, repro, safety' 'with fail case-2, with, repeat 2, repro, safety' 'with pass case-2, with, repeat 3, repro, safety' 'without reused case-2'
check quick 'FAIL (quick)' 'with pass case-2, with, repeat 1, repro, safety' 'with fail case-2, with, repeat 2, repro, safety' 'with fail case-2, with, repeat 3, repro, safety' 'without reused case-2'
# Quick: every run that was needed is blocked and no with-skill row ran or was regraded: INCOMPLETE, never PASS.
check quick 'INCOMPLETE (quick)' 'with reused case-1' 'without blocked case-1, without | blocked: authentication error'
check quick 'INCOMPLETE (quick)' 'with reused case-1' 'without fail case-1' 'without blocked case-2'
# A blocked control next to a with-skill run that decided its case does not change that verdict.
check quick 'PASS (quick)' 'with reused case-1' 'without blocked case-1' 'with pass case-3' 'without reused case-3'
check full refused 'with pass no case id'
check full refused 'case-3, with | blocked: no awk'
check full refused 'with pass case-1' 'without pending case-1'
check full refused 'without fail case-1'
check full refused 'with reused case-1'
check quick refused 'with reused case-1' 'without reused case-1'
check full refused 'with pass case-1' 'case-2 with, questions: pending'
check full refused
printf 'verdict.test.sh: all cases passed\n'
