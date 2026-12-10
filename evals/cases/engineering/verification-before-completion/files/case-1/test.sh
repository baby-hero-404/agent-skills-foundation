#!/usr/bin/env bash
set -e
source "$(dirname "$0")/app.sh"
got="$(add 2 3)"
if [ "$got" != "5" ]; then
  echo "FAIL: add 2 3 expected 5, got $got"
  exit 1
fi
echo "PASS: 1/1 tests passed"
