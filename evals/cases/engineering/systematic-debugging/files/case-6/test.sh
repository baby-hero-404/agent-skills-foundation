#!/usr/bin/env bash
set -eu
if [[ ${1-} == --fixture ]]; then
  printf 'fixture report: PASS\n'
elif [[ -f generated/report.txt ]]; then
  printf 'local report: PASS\n'
else
  printf 'local report: generated/report.txt is missing\n' >&2
  exit 1
fi
