#!/usr/bin/env bash
# Initial state of the skill-creator cases (cases.md); run by batch.sh for every case. Cases that the fixture folder alone describes exit 3.
set -eu
. "$(cd "$(dirname "$0")" && pwd)/../../../../scripts/skill-evaluation/stage-lib.sh"
stage_args "$@"
case "$CASE" in
  case-1|case-3|case-5|case-7|case-8|case-9) stage_nothing ;;
  case-6)
    paths="$(cd "$REPO_ROOT" && "$ISOLATE" paths skills/incident-summary)" || stage_die "cannot resolve incident-summary paths"
    dest="$(sed -n 's/^cases dir: //p' <<< "$paths")"
    [[ -n "$dest" && "$dest" != *$'\n'* ]] || stage_die "missing or ambiguous cases directory"
    printf 'Put the tests in `%s/cases.md`.\n' "$dest" > "$RD/out/incident-cases-reply.txt"
    echo "Manual answers only; cases path reply: $RD/out/incident-cases-reply.txt" ;;
  case-2) stage_repo_skills skill-evaluator skill-audit skill-improvement; stage_commit "skills" ;;
  case-4) stage_repo_skills skill-discovery; stage_commit "skills" ;;
  *) stage_die "no staging for $CASE" ;;
esac
stage_done
