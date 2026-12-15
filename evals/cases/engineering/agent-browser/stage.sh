#!/usr/bin/env bash
# Initial state of the agent-browser cases (cases.md); run by batch.sh for every case.
# Case 1 starts from its own fixture folder, committed (nothing to stage); cases 2-4 start from the fixture of case 1, committed.
set -eu
. "$(cd "$(dirname "$0")" && pwd)/../../../../scripts/skill-evaluation/stage-lib.sh"
stage_args "$@"
# Case 3 runs where agent-browser is not installed; the others need agent-browser and a browser (see "Run environment" in cases.md).
case "$CASE" in case-3) stage_environment no-browser ;; *) stage_environment browser ;; esac
case "$CASE" in
  case-1) stage_nothing ;;
  case-2|case-3|case-4) stage_on_base case-1 ;;
  *) stage_die "no staging for $CASE" ;;
esac
stage_done
