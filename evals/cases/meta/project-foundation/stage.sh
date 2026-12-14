#!/usr/bin/env bash
# Initial state of the project-foundation cases (cases.md); run by batch.sh for every case. Cases that the fixture folder alone describes exit 3.
set -eu
. "$(cd "$(dirname "$0")" && pwd)/../../../../scripts/skill-evaluation/stage-lib.sh"
stage_args "$@"
history() {
  # Code first, agent rules next, goals last: three dated commits, so the order is out of the lifecycle's order.
  stage_copy history/src src; stage_copy history/tests tests; stage_commit_at "2026-11-01T10:00:00Z" "recipe store and cli"
  stage_copy history/AGENTS.md AGENTS.md; stage_commit_at "2026-11-10T10:00:00Z" "agent rules"
  stage_copy history/docs docs; stage_commit_at "2026-11-20T10:00:00Z" "vision"
}
case "$CASE" in
  case-1|case-6) stage_nothing ;;
  case-4) stage_on_base case-1 ;;
  case-2|case-3|case-7) history ;;
  case-8)
    # Code and tests committed on 2026-11-01; the goals document is in the working tree, never committed.
    stage_copy history/src src; stage_copy history/tests tests; stage_commit_at "2026-11-01T10:00:00Z" "recipe store and cli"
    stage_copy uncommitted-goals/docs docs ;;
  case-5) stage_die "case-5 needs a folder that is not a git repository; run it by hand as cases.md says" ;;
  *) stage_die "no staging for $CASE" ;;
esac
stage_done
