#!/usr/bin/env bash
# Initial state of the skill-improvement cases (cases.md); run by batch.sh for every case.
set -eu
. "$(cd "$(dirname "$0")" && pwd)/../../../../scripts/skill-evaluation/stage-lib.sh"
stage_args "$@"
case "$CASE" in
  case-1|case-4) ;;
  case-2|case-3|case-9) stage_on_base case-3 ;;
  case-5) stage_on_base case-4 ;;
  case-6|case-7) stage_overlay case-3 ;; # Keep this case's evidence alongside the working target.
  case-8) stage_on_base case-1 ;;
  *) stage_die "no staging for $CASE" ;;
esac

# Every case needs the evaluation dependency, even in the control arm.
stage_repo_skills skill-evaluator
stage_commit "add the evaluation dependency"
if [ "$CASE" = case-5 ]; then
  S=skills/commit-message/SKILL.md
  sed -i 's/^# Commit Message$/# Team Commit Message/' "$REPO/$S"; stage_git add "$S"
  sed -i 's/^Only the commit message/Only the requested commit message/' "$REPO/$S"
  grep -q '^# Team Commit Message$' "$REPO/$S" && grep -q '^Only the requested commit message' "$REPO/$S" || stage_die "case-5 edits did not apply"
  printf '%s\n' "$S" > "$RD/out/rollback-target"
  # aicli mounts this arm's private session across turns; /tmp belongs to just one container.
  backup=.codex/asf-rollback
  (umask 077; mkdir -p "$RD/session/$backup/${S%/*}")
  stage_fill_prompt '<BACKUP_DIR>' "/home/agent/$backup"
fi
stage_done
