#!/usr/bin/env bash
# Initial state of the session-reflection cases (cases.md, "Setup used by every case"); run by batch.sh for every case.
set -eu
. "$(cd "$(dirname "$0")" && pwd)/../../../../scripts/skill-evaluation/stage-lib.sh"
stage_args "$@"
case "$CASE" in
  case-1|case-2|case-3|case-8|case-9) stage_on_base; stage_include "$CASE/transcript.md" ;;
  case-4) stage_on_base; stage_store; stage_include case-4/transcript.md ;;
  case-5)
    stage_on_base; stage_store; stage_copy case-5/migrate-needs-db.md docs/memory/migrate-needs-db.md; stage_commit "sess-B source"
    stage_include case-4/transcript.md ;;
  case-6|case-7) stage_on_base; stage_store; stage_include case-6/transcript.md ;;
  *) stage_die "no staging for $CASE" ;;
esac
stage_done
