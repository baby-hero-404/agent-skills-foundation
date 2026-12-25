#!/usr/bin/env bash
# Build the run folder of one turn (one case, one arm, one iteration) from the session of session-start.sh.
# Replaces the hand-typed "Step 2" of the evaluation guide (Appendix A.1) and the gap before run-turn.sh (A.2).
# Run from the root of the repository that holds the skill. Prints KEY=value lines: run_dir, repo, out and, for a runner,
# its extra folders. Never reads a credential: with --runner codex it copies the login file the session made, unread.
# Exit: 0 ok, 2 refused or a step failed, 64 usage.

set -u -o pipefail
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

usage() {
  cat <<'EOF2'
prepare-turn.sh --case case-N --branch with|without [options]
  --case case-N          the case from the plan
  --branch with|without  with the skill, or the control arm
  --mode M               fixture (default), project or plain: how the case's Initial state is built (isolate.sh run)
  --runner R             codex (A.1: home, codex-home, out; copies the login file; the skill stays in skill/) or aicli (A.2; default):
                         out only, and in the with arm the skill goes into the workspace (skill_location= is the path inside the container)
  --prompt-file F        copy this prompt to out/prompt.txt (codex runner); the aicli runner takes --prompt-file itself
  --no-auth              with --runner codex, do not copy auth.json (API key in the environment)
  --session-file F       session state (default: see lib.sh)
Each turn, each arm and each iteration is built from scratch: call this once per turn.
EOF2
}
die_usage() { usage >&2; exit 64; }

case_id="" branch="" mode=fixture runner=aicli prompt_file="" no_auth=0 session_file="$EVAL_SESSION_FILE"
while [ $# -gt 0 ]; do
  case "$1" in
    --case) [ $# -ge 2 ] || die_usage; case_id="$2"; shift 2 ;;
    --branch) [ $# -ge 2 ] || die_usage; branch="$2"; shift 2 ;;
    --mode) [ $# -ge 2 ] || die_usage; mode="$2"; shift 2 ;;
    --runner) [ $# -ge 2 ] || die_usage; runner="$2"; shift 2 ;;
    --prompt-file) [ $# -ge 2 ] || die_usage; prompt_file="$2"; shift 2 ;;
    --no-auth) no_auth=1; shift ;;
    --session-file) [ $# -ge 2 ] || die_usage; session_file="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) die_usage ;;
  esac
done
[[ "$case_id" =~ ^case-[0-9]+$ ]] || die_usage
case "$branch" in with|without) ;; *) die_usage ;; esac
case "$mode" in fixture|project|plain) ;; *) die_usage ;; esac
case "$runner" in codex|aicli) ;; *) die_usage ;; esac
[ -f "$session_file" ] || die "no session: run session-start.sh first ($session_file)"
umask 077

skill_path="$(kv_get skill_path "$session_file")"
skill_snapshot="$(kv_get skill_snapshot "$session_file")"
auth_home="$(kv_get auth_home "$session_file")"
[ -d "$skill_snapshot" ] || die "the skill snapshot is gone: $skill_snapshot (run session-start.sh again)"
if [ "$runner" = codex ] && [ "$no_auth" -eq 0 ]; then
  [ -f "$auth_home/auth.json" ] || die "no login file in the session; log in with session-start.sh --codex, or pass --no-auth"
fi
use_runs_tmpdir || die "could not create $EVAL_RUNS_DIR"

# isolate.sh run takes the snapshot for fixture runs, and the repository path for project and plain runs, so that it can
# remove the committed copy of the skill from the copy. For those, the arm's skill comes from the snapshot afterwards.
# --replies: this runner sends the case's answers itself, so they must not lie in the run folder, where a run could read them.
if [ "$mode" = fixture ]; then
  arm=(); [ "$branch" = with ] && arm=(with)
  setup="$("$ISOLATE" run "$skill_snapshot" "$case_id" fixture ${arm[@]+"${arm[@]}"} --replies)" || die "isolate.sh run failed: $setup"
else
  setup="$("$ISOLATE" run "$skill_path" "$case_id" "$mode" --replies)" || die "isolate.sh run failed: $setup"
fi
run_dir="$(printf '%s\n' "$setup" | sed -n 's/^run dir: //p')"
[ -d "$run_dir/repo" ] || die "the run folder has no repo/: $setup"
if [ "$mode" != fixture ] && [ "$branch" = with ]; then
  name="$(basename "$skill_snapshot")"
  mkdir -p "$run_dir/skill" && copy_skill_tree "$skill_snapshot" "$run_dir/skill/$name" strip \
    || die "could not copy the skill into the run folder"
fi

mkdir "$run_dir/out" || die "could not create out/"
printf '%s\n' "$run_dir" >> "$session_file.runs"   # finish-run.sh session cleans exactly the runs of this session
echo "run_dir=$run_dir"
echo "repo=$run_dir/repo"
echo "out=$run_dir/out"
if [ "$runner" = codex ]; then
  mkdir "$run_dir/home" "$run_dir/codex-home" || die "could not create home folders"
  [ "$no_auth" -eq 1 ] || install -m 600 "$auth_home/auth.json" "$run_dir/codex-home/auth.json" || die "could not place the login file"
  if [ -n "$prompt_file" ]; then install -m 600 "$prompt_file" "$run_dir/out/prompt.txt" || die "could not copy the prompt"; fi
  echo "home=$run_dir/home"
  echo "codex_home=$run_dir/codex-home"
else
  sess_root="$(eval_private_root)/$EVAL_SESSIONS_SUBDIR"
  (umask 077; mkdir -p "$sess_root") || die "could not create $sess_root"
  echo "session_dir=$sess_root/$(basename "$run_dir")"
  # aicli-run mounts only the workspace (at $AICLI_WORKSPACE_MOUNT), so a sibling skill/ folder would be invisible to the agent:
  # in the with-skill arm the skill moves into the workspace, in $EVAL_SKILL_DIR/<name>/. The prompt names that location.
  if [ "$branch" = with ]; then
    name="$(basename "$skill_snapshot")"
    mkdir -p "$run_dir/repo/$EVAL_SKILL_DIR" && mv "$run_dir/skill/$name" "$run_dir/repo/$EVAL_SKILL_DIR/$name" && rmdir "$run_dir/skill" \
      || die "could not place the skill in the workspace"
    echo "skill_location=$AICLI_WORKSPACE_MOUNT/$EVAL_SKILL_DIR/$name/SKILL.md"
  fi
fi
