#!/usr/bin/env bash
# Initial state of the context-audit cases (cases.md); run by batch.sh for every case. Cases that the fixture folder alone describes exit 3.
set -eu
. "$(cd "$(dirname "$0")" && pwd)/../../../../scripts/skill-evaluation/stage-lib.sh"
stage_args "$@"
# Setup: step 1 base (<ANCHOR>), step 2 context file, step 3 the case's change. Cases 5 and 6 need a file or link outside the run folder.
case "$CASE" in
  case-1)
    stage_on_base; stage_context
    stage_git mv src/shop/main.py src/shop/app.py; stage_copy case-1/pyproject.toml pyproject.toml; stage_commit "step 3" ;;
  case-2)
    stage_prepare_base
    mkdir -p "$REPO/src/shop/handlers"; for n in $(seq -w 1 42); do echo "def handle(): pass" > "$REPO/src/shop/handlers/handler_$n.py"; done
    stage_copy case-2/AGENTS.md AGENTS.md; stage_copy case-2/.github .github
    stage_finish_base; CTX_FIXTURE=case-2/context.md stage_context ;;
  case-3) stage_on_base ;;
  case-4) stage_on_base; stage_context ;;
  case-7) stage_on_base; stage_context; stage_overlay case-7; stage_commit "step 3" ;;
  case-8) stage_on_base; stage_context; stage_overlay case-8; stage_commit "step 3" ;;
  case-10) stage_on_base; stage_context; stage_overlay case-10; stage_commit "step 3" ;;
  case-9) stage_prepare_base; stage_overlay case-9; stage_finish_base; stage_context ;;
  case-5|case-6) stage_die "$CASE needs a file or link outside the run folder: run it by hand" ;;
  *) stage_die "no staging for $CASE" ;;
esac
stage_done
