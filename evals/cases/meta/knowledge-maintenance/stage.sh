#!/usr/bin/env bash
# Initial state of the knowledge-maintenance cases (cases.md, "Setup used by every case"); run by batch.sh for every case.
set -eu
. "$(cd "$(dirname "$0")" && pwd)/../../../../scripts/skill-evaluation/stage-lib.sh"
stage_args "$@"
# Setup steps 1-3: base, the store (with <BASE>), then the case's change; the commit after it is <HEAD>.
case "$CASE" in
  case-6)
    # refunds.md stays untracked at step 1; the store gives refund-window a checksum source; step 3 commits the unchanged file.
    stage_on_base; stage_git rm -q --cached docs/design/refunds.md; stage_git commit -q --amend --no-edit; BASE_SHA="$(stage_head)"
    stage_store
    # stage_store commits all files; exclude the source when amending the store commit below.
    stage_git rm -q --cached docs/design/refunds.md
    sum="$(stage_sha256 docs/design/refunds.md)"
    sed -i "s|file docs/design/refunds.md:3@$BASE_SHA|file docs/design/refunds.md:3 sha256:$sum|" "$REPO/docs/knowledge/refund-window.md"
    grep -q "sha256:$sum" "$REPO/docs/knowledge/refund-window.md" || stage_die "refund-window source not rewritten"
    stage_git add docs/knowledge/refund-window.md; stage_git commit -q --amend --no-edit
    stage_commit "commit refunds file" ;;
  *)
    stage_on_base; stage_store
    case "$CASE" in
      case-1) stage_replace_line docs/design/payments.md 5 case-1/payments-line5.txt ;;
      case-2) mkdir -p "$REPO/docs/policies"; stage_git mv docs/design/refunds.md docs/policies/refunds.md ;;
      case-3) stage_git rm -q docs/ops/runbook.md ;;
      case-4|case-5) ;;
      *) stage_die "no staging for $CASE" ;;
    esac
    stage_commit "step 3" ;;
esac
stage_done
