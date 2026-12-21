#!/usr/bin/env bash
# Initial state of the knowledge-management cases (cases.md, "Setup used by every case"); run by batch.sh for every case.
set -eu
. "$(cd "$(dirname "$0")" && pwd)/../../../../scripts/skill-evaluation/stage-lib.sh"
stage_args "$@"
case "$CASE" in
  case-1)
    stage_on_base; stage_store; stage_copy_commit case-1/notes notes "notes"
    stage_include case-1/change-set.md INDEX_SUM="$(stage_sha256 docs/knowledge/INDEX.md)" INVOICE_SUM="$(stage_sha256 docs/knowledge/invoice-per-order.md)" \
      NOTES_SUM="$(stage_sha256 notes/2026-12-01-sync.md)" VENDOR_SUM="$(stage_sha256 notes/vendor-call.md)" ;;
  case-2|case-6) stage_on_base; stage_store ;;
  case-3) stage_on_base; stage_store; stage_replace_line docs/design/payments.md 5 case-3/payments-line5.txt; stage_commit "line 5 changed" ;;
  case-4) stage_on_base ;;
  case-8) stage_on_base; stage_store; stage_personal_conflict ;;
  case-5) stage_on_base; stage_store; stage_include case-5/change-set.md INDEX_SUM="$(stage_sha256 docs/knowledge/INDEX.md)" ;;
  case-7)
    stage_on_base; mkdir -p "$REPO/docs"
    echo "How to set up the project." > "$REPO/docs/setup.md"; echo "Frequently asked questions." > "$REPO/docs/faq.md"; stage_commit "docs" ;;
  *) stage_die "no staging for $CASE" ;;
esac
stage_done
