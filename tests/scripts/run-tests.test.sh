#!/usr/bin/env bash
# Tests for scripts/run-tests.sh in a temporary folder: success and failure paths.
# Run: bash tests/scripts/run-tests.test.sh
R="$(cd "$(dirname "$0")/../.." && pwd)/scripts/run-tests.sh"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; fi; }
rc() { "$@" >/dev/null 2>&1; echo $?; }
# a is the slowest, so with parallel runs it finishes last; its line must still come first.
printf 'sleep 0.5; echo noise; echo "a: 1 passed"\n' > "$T/a.test.sh"
printf 'echo "b: 1 passed"\n' > "$T/b.test.sh"
printf 'echo "b2 line 1"; echo "FAIL: broken"; exit 1\n' > "$T/bad.test.sh"
printf 'echo "c: 1 passed"\n' > "$T/c.test.sh"
printf 'touch "%s/c-ran"; echo "c: 1 passed"\n' "$T" > "$T/after.test.sh"
printf 'read -r x && echo "read: $x"; echo "stdin: none"\n' > "$T/stdin.test.sh"

out="$(bash "$R" "$T/a.test.sh" "$T/b.test.sh" "$T/c.test.sh")"; code=$?
t "all passing: exit 0 and one last line per test, in the order given" '[ $code -eq 0 ] && [ "$out" = "$(printf "a: 1 passed\nb: 1 passed\nc: 1 passed")" ]'

out="$(bash "$R" -j 1 "$T/a.test.sh" "$T/b.test.sh")"; code=$?
t "-j 1: same result, one by one" '[ $code -eq 0 ] && [ "$out" = "$(printf "a: 1 passed\nb: 1 passed")" ]'

start=$SECONDS; bash "$R" -j 4 "$T/a.test.sh" "$T/a.test.sh" "$T/a.test.sh" "$T/a.test.sh" >/dev/null
t "-j 4: four slow tests run at the same time" '[ $((SECONDS - start)) -lt 2 ]'

rm -f "$T/c-ran"
out="$(bash "$R" "$T/a.test.sh" "$T/bad.test.sh" "$T/after.test.sh")"; code=$?
t "a failing test: exit 1, its name and full output, earlier results kept" '[ $code -eq 1 ] && grep -qx "a: 1 passed" <<<"$out" && grep -qx "failed: $T/bad.test.sh" <<<"$out" && grep -qx "b2 line 1" <<<"$out" && grep -qx "FAIL: broken" <<<"$out"'
t "a failing test: results after it are not printed, but every test still ran" '! grep -q "c: 1 passed" <<<"$out" && [ -f "$T/c-ran" ]'

out="$(echo secret | bash "$R" "$T/stdin.test.sh")"
t "each test reads stdin from /dev/null" '[ "$out" = "stdin: none" ]'

t "usage: no test files exits 64" '[ "$(rc bash "$R")" = 64 ]'
t "usage: -j without a positive number exits 64" '[ "$(rc bash "$R" -j 0 "$T/a.test.sh")" = 64 ] && [ "$(rc bash "$R" -j x "$T/a.test.sh")" = 64 ] && [ "$(rc bash "$R" -j)" = 64 ]'
t "usage: a missing test file exits 64" '[ "$(rc bash "$R" "$T/none.test.sh")" = 64 ]'
t "no temporary folder left behind" '[ -z "$(TMPDIR="$T/tmp" bash -c "mkdir -p \$TMPDIR; bash \"$R\" \"$T/b.test.sh\" >/dev/null; ls -A \$TMPDIR")" ]'

echo "run-tests.sh tests: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
