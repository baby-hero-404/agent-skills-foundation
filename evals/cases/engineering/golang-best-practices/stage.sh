#!/usr/bin/env bash
# Initial state of the golang-best-practices cases (cases.md); run by batch.sh for every case.
# Case 5 has no fixture folder of its own: its Initial state is "as Case 4", so the hook copies files/case-4/ and commits it.
# The other cases are described by their own files/case-N/ folder (exit 3).
set -eu
. "$(cd "$(dirname "$0")" && pwd)/../../../../scripts/skill-evaluation/stage-lib.sh"
stage_args "$@"
case "$CASE" in
  case-5) stage_overlay case-4; stage_commit "base: the fixture of Case 4" ;;
  case-12)   # an uncommitted diff, with the review skill available in both arms
    stage_prepare_base case-12; rm -f "$REPO/change.patch"; stage_finish_base
    git -C "$REPO" apply "$FILES/case-12/change.patch" || stage_die "change.patch did not apply: $CASE"
    stage_add_skill packs/engineering/code-review ;;
  *) stage_nothing ;;
esac
stage_done
