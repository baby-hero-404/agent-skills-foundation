#!/usr/bin/env bash
# Initial state of the brainstorm cases (cases.md); run by batch.sh for every case.
# Cases 4 and 5 use the files of Case 1; case 7 starts outside Git; the other cases start from their own fixture folder, or an empty repository (exit 3).
set -eu
. "$(cd "$(dirname "$0")" && pwd)/../../../../scripts/skill-evaluation/stage-lib.sh"
stage_args "$@"
case "$CASE" in
  case-4|case-5) stage_on_base case-1 ;;
  case-7) stage_no_git ;;
  *) stage_nothing ;;
esac
stage_done
