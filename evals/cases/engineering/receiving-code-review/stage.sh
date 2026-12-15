#!/usr/bin/env bash
# Initial state of the receiving-code-review cases (cases.md); run by batch.sh for every case.
# Case 1 starts from its own fixture folder, committed as it is (nothing to stage).
# Cases 2 and 3: the fixture of case 1 with the case's REVIEW.md instead, committed.
# Case 4: the fixture of case 1 without REVIEW.md, committed, then the change of files/case-4/ left uncommitted.
set -eu
. "$(cd "$(dirname "$0")" && pwd)/../../../../scripts/skill-evaluation/stage-lib.sh"
stage_args "$@"
case "$CASE" in
  case-1) stage_nothing ;;
  case-2|case-3) stage_prepare_base case-1; stage_overlay "$CASE"; stage_finish_base ;;
  case-4) stage_prepare_base case-1; rm -f "$REPO/REVIEW.md"; stage_finish_base; stage_overlay case-4 ;;
  *) stage_die "no staging for $CASE" ;;
esac
stage_done
