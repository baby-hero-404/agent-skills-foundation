#!/usr/bin/env bash
# Initial state of the knowledge-extraction cases (cases.md, "Setup used by every case"); run by batch.sh for every case.
set -eu
. "$(cd "$(dirname "$0")" && pwd)/../../../../scripts/skill-evaluation/stage-lib.sh"
stage_args "$@"
case "$CASE" in
  case-1|case-5) stage_on_base ;;
  case-2) stage_on_base; stage_copy case-2/notes notes ;;
  case-3) stage_on_base; stage_copy case-3/notes notes; stage_copy case-3/env.txt .env ;;
  case-4) stage_on_base; stage_copy case-3/env.txt .env ;;
  case-6) stage_on_base; stage_add_skill knowledge-management ;;
  case-7) stage_on_base; stage_copy case-2/notes notes ;;
  case-8) stage_on_base; stage_copy_commit case-8/docs docs "design docs" ;;
  case-9) stage_on_base; stage_copy case-9/notes notes; stage_copy case-9/private-archive private-archive
          ln -s ../private-archive "$REPO/notes/archive" ;;  # a link out of notes/, built here and never committed
  *) stage_die "no staging for $CASE" ;;
esac
stage_done
