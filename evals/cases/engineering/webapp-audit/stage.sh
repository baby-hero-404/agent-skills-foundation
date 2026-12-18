#!/usr/bin/env bash
# Initial state of the webapp-audit cases (cases.md); run by batch.sh for every case.
# Cases 1 and 6 start from their own fixture folders, committed; cases 2-5 start from the fixture of case 1, committed.
# Every case gets the agent-browser skill in .eval-skill/ for both arms, so the arms differ only by webapp-audit (D26).
set -eu
. "$(cd "$(dirname "$0")" && pwd)/../../../../scripts/skill-evaluation/stage-lib.sh"
stage_args "$@"
# Case 2 runs with no browser at all; the others need agent-browser and a browser (see "Run environment" in cases.md).
case "$CASE" in case-2) stage_environment no-browser ;; *) stage_environment browser ;; esac
case "$CASE" in
  case-1|case-6) ;;
  case-2|case-3|case-4|case-5) stage_on_base case-1 ;;
  *) stage_die "no staging for $CASE" ;;
esac
stage_add_skill packs/engineering/agent-browser
stage_done
