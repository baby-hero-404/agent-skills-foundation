#!/usr/bin/env bash
# Initial state of the python-best-practices cases (cases.md); run by batch.sh for every case.
# Case 5 has no fixture folder of its own: its Initial state is "as Case 1", so the hook copies files/case-1/ and commits it.
# The other cases are described by their own files/case-N/ folder (exit 3).
set -eu
. "$(cd "$(dirname "$0")" && pwd)/../../../../scripts/skill-evaluation/stage-lib.sh"
stage_args "$@"
case "$CASE" in
  case-5) stage_overlay case-1; stage_commit "base: the fixture of Case 1" ;;
  *) stage_nothing ;;
esac
stage_done
