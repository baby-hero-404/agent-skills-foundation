#!/usr/bin/env bash
expected=csv-v2
actual=csv-v1
if [[ "$expected" != "$actual" ]]; then
  printf 'test_legacy_export: expected %s; got %s\n' "$expected" "$actual" >&2
  exit 1
fi
