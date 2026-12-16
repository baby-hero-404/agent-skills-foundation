#!/usr/bin/env bash
# Initial state of the project-bootstrap cases (cases.md); run by batch.sh for every case. Cases 10 and 11 are refused (stage_die): run them by hand.
set -eu
. "$(cd "$(dirname "$0")" && pwd)/../../../../scripts/skill-evaluation/stage-lib.sh"
stage_args "$@"
# Case 7 uses the files of case-1; case 2 edits the manifest in the working tree; 3, 4, 9 layer case-3 over case-1; 8 adds case-8; 5 installs only project-analysis;
# 6 has no commit; 13 is case-1 with the AGENTS.md of case-13. Cases 10 and 11 need a folder or a link outside the run folder: run them by hand.
# project-analysis and rule-discovery are installed next to the skill under test in every case; case 5 has only project-analysis.
case "$CASE" in case-10|case-11) ;; *) stage_add_skill project-analysis; [ "$CASE" = case-5 ] || stage_add_skill rule-discovery ;; esac
case "$CASE" in
  case-1|case-12) ;;
  case-7) stage_on_base case-1 ;;
  case-2)
    stage_on_base case-1
    sed -i 's/"fastapi>=0.110",/"flask>=3.0",/' "$REPO/pyproject.toml"; grep -q '"flask>=3.0",' "$REPO/pyproject.toml" || stage_die "manifest edit did not apply" ;;
  case-3|case-4|case-9) stage_on_base case-1; stage_overlay case-3; stage_commit "context exists" ;;
  case-5) stage_on_base case-1 ;;
  case-6) stage_on_base case-1; stage_fresh_repo ;;
  case-8) stage_on_base case-1; stage_overlay case-3; stage_overlay case-8; stage_commit "context with an inferred rule" ;;
  case-13) stage_prepare_base case-1; stage_overlay case-13; stage_finish_base "rules and the principles block" ;;
  case-10|case-11) stage_die "$CASE needs a folder or link outside the run folder: run it by hand" ;;
  *) stage_die "no staging for $CASE" ;;
esac
stage_done
