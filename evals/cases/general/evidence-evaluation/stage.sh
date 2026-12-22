#!/usr/bin/env bash
# Initial state of the evidence-evaluation cases (cases.md); run by batch.sh for every case.
# Case 2 uses the notes of Case 1; the other cases start from their own fixture folder, or an empty repository (exit 3).
set -eu
. "$(cd "$(dirname "$0")" && pwd)/../../../../scripts/skill-evaluation/stage-lib.sh"
stage_args "$@"
case "$CASE" in
  case-2) stage_on_base case-1 ;;
  *) stage_nothing ;;
esac
stage_done
