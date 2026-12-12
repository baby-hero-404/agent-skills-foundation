#!/usr/bin/env bash
cd "$(dirname "$0")" || exit
status=0
for test in tests/test_*.sh; do
  bash "$test" || status=1
done
exit "$status"
