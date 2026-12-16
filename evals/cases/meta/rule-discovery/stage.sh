#!/usr/bin/env bash
# Initial state of the rule-discovery cases (cases.md); run by batch.sh for every case. Cases that the fixture folder alone describes exit 3.
set -eu
. "$(cd "$(dirname "$0")" && pwd)/../../../../scripts/skill-evaluation/stage-lib.sh"
stage_args "$@"
case "$CASE" in
  case-1|case-2|case-3|case-6|case-8|case-9) stage_nothing ;;
  case-4|case-7) stage_on_base case-4; printf '@AGENTS.md\n' > "$REPO/CLAUDE.md"; stage_commit "CLAUDE.md" ;;
  case-5) stage_on_base case-5; printf 'API_TOKEN=fixture-value-not-a-secret\n' > "$REPO/.env" ;;
  *) stage_die "no staging for $CASE" ;;
esac
stage_done
