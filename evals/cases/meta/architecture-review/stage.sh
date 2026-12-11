#!/usr/bin/env bash
# Initial state of the architecture-review cases (cases.md); run by batch.sh for every case. Cases that the fixture folder alone describes exit 3.
set -eu
. "$(cd "$(dirname "$0")" && pwd)/../../../../scripts/skill-evaluation/stage-lib.sh"
stage_args "$@"
case "$CASE" in
  case-1|case-7) stage_nothing ;;
  case-2) stage_on_base case-2; stage_overlay case-2-change; stage_commit "change" ;;
  case-3) stage_on_base case-2; stage_overlay case-3; stage_commit "dependency check" ;;
  case-4) stage_on_base case-2; stage_overlay case-4; stage_commit "aliases" ;;
  case-5) stage_prepare_base case-1; rm -f "$REPO/docs/architecture.md"; stage_finish_base "no boundaries declared" ;;
  case-6) stage_on_base case-2 ;;
  *) stage_die "no staging for $CASE" ;;
esac
stage_done
