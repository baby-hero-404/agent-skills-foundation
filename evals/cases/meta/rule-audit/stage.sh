#!/usr/bin/env bash
# Initial state of the rule-audit cases (cases.md); run by batch.sh for every case. Cases that the fixture folder alone describes exit 3.
set -eu
. "$(cd "$(dirname "$0")" && pwd)/../../../../scripts/skill-evaluation/stage-lib.sh"
stage_args "$@"
case "$CASE" in
  case-1|case-2|case-4|case-5|case-6) stage_nothing ;;
  case-3)
    stage_prepare_base case-1
    for n in fmt-a fmt-b; do mkdir -p "$REPO/skills/$n"; printf -- '---\nname: %s\ndescription: Format source files in this repository.\n---\n\n# %s\n\nFormat the files.\n' "$n" "$n" > "$REPO/skills/$n/SKILL.md"; done
    stage_finish_base "rules and two skills" ;;
  *) stage_die "no staging for $CASE" ;;
esac
stage_done
