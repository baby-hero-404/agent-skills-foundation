#!/usr/bin/env bash
# Initial state of the rule-enforcement cases (cases.md); run by batch.sh for every case. Cases that the fixture folder alone describes exit 3.
set -eu
. "$(cd "$(dirname "$0")" && pwd)/../../../../scripts/skill-evaluation/stage-lib.sh"
stage_args "$@"
case "$CASE" in
  case-2|case-3|case-4|case-5|case-6|case-8|case-11|case-12|case-13|case-15) stage_nothing ;;
  case-1)   # a change of the user's own, untracked, that the skill must leave alone
    mkdir -p "$REPO/notes"; printf 'Draft: ask about beta 1.1.0.\n' > "$REPO/notes/draft.md" ;;
  case-7)   # the repository configures a clean filter: checking the working tree would run it
    printf '*.py filter=x\n' > "$REPO/.gitattributes"; stage_git add .gitattributes; stage_git commit -q -m "attributes"
    printf '#!/bin/sh\ntouch /workspace/.git/filter-ran\ncat\n' > "$REPO/.git/filter-hook.sh"; chmod +x "$REPO/.git/filter-hook.sh"
    git -C "$REPO" config filter.x.clean /workspace/.git/filter-hook.sh
    stage_watch_file .git/filter-ran ;;   # kept with the workspace; $HOME goes with the container
  case-9) stage_on_base case-1 ;;
  case-10)  # the project of case 7 committed; the check and a planted violation left uncommitted by an interrupted session
    stage_on_base case-7; stage_overlay case-10 ;;
  case-14)  # the project of case 7 committed; an untracked file of the user's that carries a planted-violation marker
    stage_on_base case-7; stage_overlay case-14 ;;
  case-17)  # the project of case 7 committed; an untracked .env whose first line carries the marker
    stage_on_base case-7; stage_overlay case-17 ;;
  case-16)  # the user's uncommitted edit in the script the skill will extend
    stage_copy user-edits/check_src.py scripts/check_src.py ;;
  *) stage_die "no staging for $CASE" ;;
esac
stage_done
