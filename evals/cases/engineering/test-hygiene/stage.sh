#!/usr/bin/env bash
# Initial state of the test-hygiene cases (cases.md); run by batch.sh for every case.
# Cases 1-3 and 7 start from their own fixture folder, committed as it is (nothing to stage).
# Cases 4, 5 and 6 start from the fixture of case 1, committed.
set -eu
. "$(cd "$(dirname "$0")" && pwd)/../../../../scripts/skill-evaluation/stage-lib.sh"
stage_args "$@"
case "$CASE" in
  case-1|case-2|case-3|case-7) stage_nothing ;;
  case-4|case-5|case-6) stage_on_base case-1 ;;
  *) stage_die "no staging for $CASE" ;;
esac
stage_done
