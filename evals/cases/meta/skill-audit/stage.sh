#!/usr/bin/env bash
# Initial state of the skill-audit cases (cases.md); run by batch.sh for every case. Cases that the fixture folder alone describes exit 3.
set -eu
. "$(cd "$(dirname "$0")" && pwd)/../../../../scripts/skill-evaluation/stage-lib.sh"
stage_args "$@"
case "$CASE" in
  case-1|case-6) stage_nothing ;;
  case-5) ;;
  case-2|case-3) stage_on_base case-3 ;;
  case-7) stage_prepare_base case-5; stage_overlay case-7; stage_finish_base ;;   # case 5 plus one skill that has valid cases and no report
  case-4)
    # One skill at version 0.1.4 last changed on 2026-12-08, and a report of the same day that evaluated 0.1.0.
    stage_copy case-3/skills/release-notes skills/release-notes
    sed -i 's/^\(  version: \)"0.1.0"/\1"0.1.4"/' "$REPO/skills/release-notes/SKILL.md"
    grep -q 'version: "0.1.4"' "$REPO/skills/release-notes/SKILL.md" || stage_die "version not set"
    mkdir -p "$REPO/evals/reports/meta/release-notes"
    printf '# Evaluation report: release-notes\n\nSkill: skills/release-notes\nSkill version: 0.1.0\nDate: 2026-12-08\n\nVerdict: PASS\n' > "$REPO/evals/reports/meta/release-notes/2026-12-08.md"
    stage_commit_at "2026-12-08T10:00:00Z" "release-notes 0.1.4" ;;
  *) stage_die "no staging for $CASE" ;;
esac
case "$CASE" in
  case-5|case-7)
    # Keep the model transport online, but restrict tool traffic on the first turn and resumes.
    for cfg in "${OFFLINE_TOOL_CONFIG[@]}"; do stage_codex_config "$cfg"; done ;;
esac
stage_done
