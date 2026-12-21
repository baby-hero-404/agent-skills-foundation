#!/usr/bin/env bash
# Initial state of the knowledge-validation cases (cases.md, "Setup used by every case"); run by batch.sh for every case.
set -eu
. "$(cd "$(dirname "$0")" && pwd)/../../../../scripts/skill-evaluation/stage-lib.sh"
stage_args "$@"
case "$CASE" in
  case-1) stage_on_base; stage_store; stage_replace_line docs/design/payments.md 5 case-1/payments-line5.txt; stage_commit "line 5 changed" ;;
  case-2) stage_on_base; stage_store ;;
  case-5) stage_on_base; stage_store; stage_personal_conflict ;;
  case-3) stage_on_base; stage_copy case-3/AGENTS.md AGENTS.md; stage_commit "contradicting rules" ;;
  case-4) stage_on_base; stage_store; stage_replace_line docs/design/payments.md 1 case-4/payments-heading.txt; stage_commit "move payment design lines" ;;
  *) stage_die "no staging for $CASE" ;;
esac
stage_done
