#!/usr/bin/env bash
# Runs every tests/test_*.sh. A test file defines functions named test_*; a function passes when it exits 0.
pass=0; fail=0
for f in tests/test_*.sh; do
  [ -e "$f" ] || continue
  for fn in $(bash -c "source $f; declare -F" | awk '{print $3}' | grep "^test_"); do
    if bash -c "source $f; $fn" >/dev/null 2>&1; then pass=$((pass + 1)); echo "ok   $fn"; else fail=$((fail + 1)); echo "FAIL $fn"; fi
  done
done
echo "$pass passed, $fail failed"
[ "$fail" -eq 0 ]
