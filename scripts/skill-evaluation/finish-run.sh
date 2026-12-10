#!/usr/bin/env bash
# Clean up after one turn, or after a batch. Replaces the hand-typed "Step 8" of the evaluation guide.
# Exit: 0 ok, 2 refused, 64 usage.

set -u -o pipefail
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

usage() {
  cat <<'EOF2'
finish-run.sh run --run-dir DIR [--save-out DIR2]    keep DIR/out in DIR2 (if given), then remove the run folder (isolate.sh cleanup)
finish-run.sh session [--session-file F]             end of a batch: remove the runs, snapshots, Codex login folder and state files of
                                                     THIS session only (other sessions in the same temp folder stay), then prune worktrees
finish-run.sh all                                    remove the whole evaluation temp folder (every session), then prune worktrees
Not touched: the login on the host, and DIR/session of an aicli run (it holds the conversation: delete it yourself).
EOF2
}
die_usage() { usage >&2; exit 64; }

[ $# -ge 1 ] || die_usage
sub="$1"; shift
run_dir="" save="" session_file="$EVAL_SESSION_FILE"
while [ $# -gt 0 ]; do
  case "$1" in
    --run-dir) [ $# -ge 2 ] || die_usage; run_dir="${2%/}"; shift 2 ;;
    --save-out) [ $# -ge 2 ] || die_usage; save="$2"; shift 2 ;;
    --session-file) [ $# -ge 2 ] || die_usage; session_file="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) die_usage ;;
  esac
done

# Is $1 a path inside the evaluation temp folder of the current repository?
inside_tmp() { case "$(cd "$(dirname "$1")" 2>/dev/null && pwd -P)/$(basename "$1")" in "$(pwd -P)/$EVAL_TMP_DIR"/*) return 0 ;; *) return 1 ;; esac; }

cleanup_session_file() {
  local sf="$1" mode="${2:-strict}" r snap_dir repo_snap auth_home
  if [ -f "$sf.runs" ]; then
    while IFS= read -r r; do
      [ -f "$r/.isolate-run-dir" ] && "$ISOLATE" cleanup "$r" >/dev/null
    done < "$sf.runs"
    rm -f "$sf.runs"
  fi
  snap_dir="$(kv_get skill_snapshot "$sf")"
  if [ -n "$snap_dir" ] && inside_tmp "$snap_dir"; then rm -rf "$(dirname "$snap_dir")"; fi
  repo_snap="$(kv_get repo_snapshot "$sf")"
  if [ -n "$repo_snap" ] && inside_tmp "$repo_snap"; then rm -f "$repo_snap"; fi
  auth_home="$(kv_get auth_home "$sf")"
  if [ -n "$auth_home" ]; then
    case "$(basename "$auth_home")" in
      codex-auth.*) [ ! -d "$auth_home" ] || rm -rf "${auth_home:?}" ;;
      *)
        if [ "$mode" = strict ]; then
          die "refused to remove a folder that is not a login folder of this tool: $auth_home"
        else
          echo "warning: refused to remove non-login folder: $auth_home" >&2
        fi ;;
    esac
  fi
  rm -f "$sf"
}

case "$sub" in
  run)
    [ -n "$run_dir" ] || die_usage
    require_run_dir "$run_dir"
    if [ -n "$save" ]; then
      [ -d "$run_dir/out" ] || die "no out/ to save in $run_dir"
      mkdir -p "$save" && cp -R "$run_dir/out/." "$save/" || die "could not save out/ to $save"
      echo "saved: $save"
    fi
    "$ISOLATE" cleanup "$run_dir" ;;
  session)
    [ -z "$run_dir$save" ] || die_usage
    [ -f "$session_file" ] || die "no session: $session_file"
    # Only what THIS session made: its runs, snapshots, login folder and state files. Another session's files stay.
    cleanup_session_file "$session_file" strict
    rmdir "$EVAL_RUNS_DIR" "$EVAL_TMP_DIR" 2>/dev/null   # only when nothing else is left in them
    "$ISOLATE" finish >/dev/null                         # prune the worktrees of the runs just removed
    echo "session finished" ;;
  all)
    [ -z "$run_dir$save" ] || die_usage
    # Clean every registered session (including its external codex-auth.* login folder) before deleting the shared temp folder.
    if [ -d "$EVAL_TMP_DIR" ]; then
      for sf in "$EVAL_TMP_DIR"/*.env; do
        [ -f "$sf" ] && cleanup_session_file "$sf" warn
      done
      chmod -R u+rwX "$EVAL_TMP_DIR" 2>/dev/null || true; rm -rf "${EVAL_TMP_DIR:?}"
    fi
    "$ISOLATE" finish >/dev/null
    echo "all evaluation artifacts removed" ;;
  *) die_usage ;;
esac
