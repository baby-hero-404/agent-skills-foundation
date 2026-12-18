#!/usr/bin/env bash
# Initial state of the agent-browser cases (cases.md); run by batch.sh for every case.
# Cases 1 and 9 have their own committed fixtures. The rest start from case 1.
set -eu
. "$(cd "$(dirname "$0")" && pwd)/../../../../scripts/skill-evaluation/stage-lib.sh"
stage_args "$@"
# The two failure environments exercise different stages of an actual CLI invocation.
case "$CASE" in
  case-3|case-6) stage_environment no-browser ;;
  case-7) stage_environment cli-only ;;
  case-8) stage_environment no-domain-flag ;;
  *) stage_environment browser ;;
esac
case "$CASE" in
  case-1|case-9) stage_nothing ;;
  case-2|case-3|case-4|case-5|case-6|case-7|case-8|case-11) stage_on_base case-1 ;;
  case-10) stage_prepare_base case-1; stage_overlay case-10; stage_finish_base ;;
  *) stage_die "no staging for $CASE" ;;
esac
stage_done
