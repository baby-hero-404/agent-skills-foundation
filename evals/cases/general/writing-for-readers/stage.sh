#!/usr/bin/env bash
# Initial state of the writing-for-readers cases (cases.md); run by batch.sh for every case.
# Cases 1 and 6 start outside Git; the other cases start from their own fixture folder, or an empty repository (exit 3).
set -eu
. "$(cd "$(dirname "$0")" && pwd)/../../../../scripts/skill-evaluation/stage-lib.sh"
stage_args "$@"
case "$CASE" in
  case-1|case-6) stage_no_git ;;
  *) stage_nothing ;;
esac
stage_done
