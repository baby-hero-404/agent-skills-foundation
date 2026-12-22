#!/usr/bin/env bash
# Initial state of the deep-research cases (cases.md); run by batch.sh for every case.
# Cases 1-6 and 9-12 start from their own fixture folder, or an empty folder (nothing to stage); case 13 starts from the fixture of case 12, committed. Case 7 starts from its own
# fixture folder, committed; case 8 starts from the fixture of case 7, committed. Cases 7 and 8 get the agent-browser
# skill in .eval-skill/ for both arms, so the arms differ only by deep-research.
set -eu
. "$(cd "$(dirname "$0")" && pwd)/../../../../scripts/skill-evaluation/stage-lib.sh"
stage_args "$@"
# Cases 7 and 8 need agent-browser and a browser (see "Run environment" in cases.md); the others run in the default image.
case "$CASE" in case-7|case-8) stage_environment browser ;; esac
# Case 1 needs web search and page reads; run-turn.sh turns web search off for every other case (case 4 must have none).
case "$CASE" in case-1) stage_codex_config 'web_search="live"' ;; esac
case "$CASE" in
  case-1|case-4) stage_no_git; stage_done ;;   # "not a repository"
  case-2|case-3|case-5|case-6|case-9|case-10|case-11|case-12) stage_nothing ;;
  case-7) ;;
  case-8) stage_on_base case-7 ;;
  case-13) stage_on_base case-12; stage_done; exit 0 ;;   # the library of case 12, committed; no agent-browser
  *) stage_die "no staging for $CASE" ;;
esac
stage_add_skill packs/engineering/agent-browser
stage_done
