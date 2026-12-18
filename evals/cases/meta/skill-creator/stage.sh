#!/usr/bin/env bash
# Initial state of the skill-creator cases (cases.md); run by batch.sh for every case. Cases that the fixture folder alone describes exit 3.
set -eu
. "$(cd "$(dirname "$0")" && pwd)/../../../../scripts/skill-evaluation/stage-lib.sh"
stage_args "$@"
case "$CASE" in
  case-1|case-3|case-5|case-6|case-7|case-8) stage_nothing ;;
  case-2) stage_repo_skills skill-evaluator skill-audit skill-improvement; stage_commit "skills" ;;
  case-4) stage_repo_skills skill-discovery; stage_commit "skills" ;;
  *) stage_die "no staging for $CASE" ;;
esac
stage_done
