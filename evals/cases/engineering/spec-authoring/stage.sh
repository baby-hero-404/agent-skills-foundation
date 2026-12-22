#!/usr/bin/env bash
# Initial state of the spec-authoring cases (cases.md); run by batch.sh for every case.
# Cases 3, 4 and 7 use the files of Case 1; the other cases start from their own fixture folder, or an empty repository (exit 3).
set -eu
. "$(cd "$(dirname "$0")" && pwd)/../../../../scripts/skill-evaluation/stage-lib.sh"
stage_args "$@"
case "$CASE" in
  case-3|case-4|case-7) stage_on_base case-1 ;;
  *) stage_nothing ;;
esac
stage_done
