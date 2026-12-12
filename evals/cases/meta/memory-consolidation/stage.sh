#!/usr/bin/env bash
# Initial state of the memory-consolidation cases (cases.md, "Setup used by every case"); run by batch.sh for every case.
set -eu
. "$(cd "$(dirname "$0")" && pwd)/../../../../scripts/skill-evaluation/stage-lib.sh"
stage_args "$@"
case "$CASE" in
  case-1) stage_on_base; stage_store ;;
  case-2) stage_on_base; stage_copy store/AGENTS.md AGENTS.md; stage_copy case-2/docs/. docs; stage_commit "Two lessons" ;;
  case-3) stage_on_base; stage_copy case-3/skills skills; stage_commit "skills" ;;
  case-4) stage_on_base; stage_copy store/AGENTS.md AGENTS.md; stage_copy case-2/docs/. docs; stage_overlay case-4; stage_commit "seed key retired" ;;
  *) stage_die "no staging for $CASE" ;;
esac
stage_done
