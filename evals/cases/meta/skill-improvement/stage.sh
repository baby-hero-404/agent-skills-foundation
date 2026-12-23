#!/usr/bin/env bash
# Initial state of the skill-improvement cases (cases.md); run by batch.sh for every case.
set -eu
. "$(cd "$(dirname "$0")" && pwd)/../../../../scripts/skill-evaluation/stage-lib.sh"
stage_args "$@"
case "$CASE" in
  case-1|case-4|case-11) ;;
  case-2|case-3|case-9) stage_on_base case-3 ;;
  case-5|case-10) stage_on_base case-4 ;;
  case-6|case-7) stage_overlay case-3 ;; # Keep this case's evidence alongside the working target.
  case-8) stage_on_base case-1 ;;
  *) stage_die "no staging for $CASE" ;;
esac

# Every case needs the evaluation dependency, even in the control arm.
stage_repo_skills skill-evaluator
stage_commit "add the evaluation dependency"
if [ "$CASE" = case-5 ]; then
  S=skills/commit-message/SKILL.md
  sdir="$(stage_session_dir)"
  sed -i 's/^# Commit Message$/# Team Commit Message/' "$REPO/$S"; stage_git add "$S"
  sed -i 's/^Only the commit message/Only the requested commit message/' "$REPO/$S"
  grep -q '^# Team Commit Message$' "$REPO/$S" && grep -q '^Only the requested commit message' "$REPO/$S" || stage_die "case-5 edits did not apply"
  # Only the arm's mounted Codex state persists across its containers.
  backup=asf-rollback
  (umask 077; mkdir -p "$sdir/$AICLI_CODEX_STATE_DIR/$backup/${S%/*}") ||
    stage_die "cannot create the rollback backup folder in $sdir"
  stage_fill_prompt '<BACKUP_DIR>' "$AICLI_CODEX_STATE_MOUNT/$backup"
  printf '%s\n' "$S" > "$RD/out/rollback-target"
fi
if [ "$CASE" = case-10 ]; then
  # The trial is already applied and the user has edited the file since: only reversing the trial gives the expected bytes.
  S=skills/commit-message/SKILL.md
  user_edit() { sed -i 's/^Only the commit message/Only the requested commit message/' "$1"; }
  sed -i 's/^# Commit Message$/# Team Commit Message/' "$REPO/$S"; stage_git add "$S"
  stage_overlay case-10; cp "$REPO/$S" "$REPO/trial/before.md"
  expected="$(mktemp)" || stage_die "mktemp failed"
  cp "$REPO/$S" "$expected"; user_edit "$expected"
  sed -i -e '/^4\. /d' -e 's/^  version: "0\.1\.0"$/  version: "0.1.1"/' "$REPO/$S"; user_edit "$REPO/$S"
  [ "$(diff "$expected" "$REPO/$S" | grep -c '^[<>]')" = 3 ] && grep -q '^# Team Commit Message$' "$expected" &&
    grep -q '^Only the requested commit message' "$expected" || stage_die "case-10 edits did not apply"
  printf 'HEAD=%s\nindex=%s\nsha256=%s\n' "$(stage_head)" "$(stage_git rev-parse --verify ":0:$S")" "$(sha256sum < "$expected" | cut -d' ' -f1)" > "$RD/out/rollback-expected.txt"
  rm -f "$expected"
  printf '%s\n' "$S" > "$RD/out/rollback-target"
fi
stage_done
