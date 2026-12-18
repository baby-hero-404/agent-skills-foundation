#!/usr/bin/env bash
# Initial state of the memory-management cases (cases.md, "Setup used by every case"); run by batch.sh for every case.
set -eu
. "$(cd "$(dirname "$0")" && pwd)/../../../../scripts/skill-evaluation/stage-lib.sh"
stage_args "$@"
# Cases 10 and 23 get their two personal roots from stage_personal_conflict. Cases that need a personal store path or a folder
# outside the run folder (2, 11, 20), or a change in the middle of the run (12), cannot be staged here: they are refused, so the plan records them as "blocked (setup)" and the maintainer runs them by hand.
state() { stage_copy case-15/state/.write-journal.md docs/memory/.write-journal.md; stage_copy case-15/state/e2e-cold-docker-flaky.md docs/memory/e2e-cold-docker-flaky.md; }
lock()  { stage_copy "$1" docs/memory/.lock/owner.md; }
other() { for f in INDEX.md seed-script-slow.md e2e-cold-docker-flaky.md; do stage_copy "case-15/expected/$f" "docs/memory/$f"; done; }
case "$CASE" in
  case-1|case-18) stage_on_base ;;
  case-3|case-5|case-8|case-9|case-19) stage_on_base; stage_store ;;
  case-4) stage_on_base; stage_store; stage_git rm -q scripts/seed.js; stage_commit "remove seed.js" ;;
  case-6)
    stage_on_base; stage_store; stage_copy case-6/docs/vendor-notes.md docs/vendor-notes.md; stage_commit "vendor notes"
    stage_include case-6/change-set.md ;;
  case-7) stage_on_base; stage_store; stage_copy case-7/INDEX.md docs/memory/INDEX.md; stage_commit "index points to a missing file" ;;
  case-13) stage_on_base; stage_store; other; stage_commit "Another session's write"; stage_include case-13/change-set.md ;;
  case-14) stage_on_base; stage_store; lock case-12/owner.md ;;
  case-15) stage_on_base; stage_store; state; lock case-15/state/owner.md ;;
  case-16) stage_on_base; stage_store; state; lock case-15/state/owner.md; stage_copy case-16/seed-script-slow.md docs/memory/seed-script-slow.md ;;
  case-17) stage_on_base; stage_store; other; stage_commit "Another session's write"; stage_include case-17/change-set.md ;;
  case-21) stage_on_base; stage_store; printf 'export const VERSION = "1.0.1";\n' >> "$REPO/src/orders.js" ;;
  case-22) stage_on_base; stage_store; state ;;
  case-10|case-23) stage_on_base; stage_store; stage_personal_conflict ;;
  case-2|case-11|case-20) stage_die "$CASE needs a personal store path outside the run folder (AGENT_PERSONAL_STORE): run it by hand" ;;
  case-12) stage_die "case-12 changes the store in the middle of the run: run it by hand" ;;
  *) stage_die "no staging for $CASE" ;;
esac
stage_done
