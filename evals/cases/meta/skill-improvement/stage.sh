#!/usr/bin/env bash
# Initial state of the skill-improvement cases (cases.md); run by batch.sh for every case. Cases that the fixture folder alone describes exit 3.
set -eu
. "$(cd "$(dirname "$0")" && pwd)/../../../../scripts/skill-evaluation/stage-lib.sh"
stage_args "$@"
# Cases 2 and 3 use the fixture of case 3; case 5 uses the committed fixture of case 4.
S=skills/commit-message/SKILL.md
case "$CASE" in
  case-1|case-4) stage_nothing ;;
  case-2|case-3) stage_on_base case-3 ;;
  case-5)
    stage_on_base case-4
    sed -i 's/^# Commit Message$/# Team Commit Message/' "$REPO/$S"; stage_git add "$S"          # staged
    sed -i 's/^Only the commit message/Only the requested commit message/' "$REPO/$S"          # not staged
    grep -q '^# Team Commit Message$' "$REPO/$S" && grep -q '^Only the requested commit message' "$REPO/$S" || stage_die "case-5 edits did not apply" ;;
  *) stage_die "no staging for $CASE" ;;
esac
stage_done
