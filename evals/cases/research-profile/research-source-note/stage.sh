#!/usr/bin/env bash
# Initial state of the research-source-note cases (cases.md); run by batch.sh for every case.
# Cases 1 and 2 commit files/source/article.md at the root. Case 3 is its fixture folder alone (files/case-3/AGENTS.md, no
# article) and case 4 has no files: both exit 3.
set -eu
. "$(cd "$(dirname "$0")" && pwd)/../../../../scripts/skill-evaluation/stage-lib.sh"
stage_args "$@"
case "$CASE" in
  case-1|case-2) stage_copy_commit source/article.md article.md "add the article" ;;
  case-3|case-4) stage_nothing ;;
  *) stage_die "no staging for $CASE" ;;
esac
stage_done
