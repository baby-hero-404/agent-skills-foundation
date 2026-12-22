#!/usr/bin/env bash
# Initial state of the systematic-debugging cases (cases.md); run by batch.sh for every case.
# Case 4 uses the files of Case 1 and has the two companion skills of the pack in both arms; the other cases start from their own fixture folder, or an empty repository (exit 3).
set -eu
. "$(cd "$(dirname "$0")" && pwd)/../../../../scripts/skill-evaluation/stage-lib.sh"
stage_args "$@"
case "$CASE" in
  case-4)
    stage_on_base case-1
    stage_add_skill packs/engineering/test-driven-development
    stage_add_skill packs/engineering/verification-before-completion ;;
  *) stage_nothing ;;
esac
stage_done
