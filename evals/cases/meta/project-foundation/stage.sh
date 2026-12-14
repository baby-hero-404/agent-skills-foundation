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
ready() {
  # Every gate but AI Agent has what it needs, committed in the lifecycle's order: goals, design, repository foundation, code.
  stage_copy ready/docs/vision.md docs/vision.md; stage_copy ready/docs/research.md docs/research.md
  stage_commit_at "2026-11-01T10:00:00Z" "vision and research"
  stage_copy ready/docs/design.md docs/design.md; stage_copy ready/docs/decisions docs/decisions
  stage_commit_at "2026-11-05T10:00:00Z" "design and first decision"
  local f; for f in README.md LICENSE Makefile AGENTS.md .gitignore; do stage_copy "ready/$f" "$f"; done
  stage_commit_at "2026-11-10T10:00:00Z" "repository foundation"
  stage_copy history/src src; stage_copy ready/tests tests; stage_commit_at "2026-11-15T10:00:00Z" "scope 1: add and list"
}
case "$CASE" in
  case-9) ready ;;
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
