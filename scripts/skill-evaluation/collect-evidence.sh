#!/usr/bin/env bash
# Save the Git state of a run's workspace, and check that the evaluated repository was not touched.
# Replaces the hand-typed "Step 6" of the evaluation guide. Git runs with the hooks, fsmonitor, external diff and textconv
# of the fixture switched off, so reading a fixture never runs fixture code.
# Exit: 0 ok, 1 --check-source found a change, 2 refused, 64 usage.

set -u -o pipefail
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

usage() {
  cat <<'EOF2'
collect-evidence.sh --run-dir DIR --phase before|after      write out/git-status-<phase>.txt and out/git-diff-<phase>.txt
  When staged with a rollback-target, also record HEAD, index blob and working SHA-256 independently.
collect-evidence.sh --check-source                          compare the repository (files and HEAD) with the baseline of session-start.sh
  --session-file F   session state (default: see lib.sh)
Take "before" before the first answer of a turn and "after" after the turn (guide, section 3).
EOF2
}
die_usage() { usage >&2; exit 64; }

run_dir="" phase="" check=0 session_file="$EVAL_SESSION_FILE"
while [ $# -gt 0 ]; do
  case "$1" in
    --run-dir) [ $# -ge 2 ] || die_usage; run_dir="${2%/}"; shift 2 ;;
    --phase) [ $# -ge 2 ] || die_usage; phase="$2"; shift 2 ;;
    --check-source) check=1; shift ;;
    --session-file) [ $# -ge 2 ] || die_usage; session_file="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) die_usage ;;
  esac
done

if [ "$check" -eq 1 ]; then
  [ -z "$run_dir$phase" ] || die_usage
  snap="$(kv_get repo_snapshot "$session_file")"
  [ -n "$snap" ] || die "no baseline in the session: $session_file"
  # The tree state alone cannot see a moved HEAD: two commits with the same clean working tree look alike. HEAD is compared too.
  want_head="$(kv_get head_commit "$session_file")"
  if [ -n "$want_head" ] && [ "$(git rev-parse HEAD 2>/dev/null)" != "$want_head" ]; then
    echo "changed: HEAD moved from $want_head to $(git rev-parse HEAD 2>/dev/null)"
    exit 1
  fi
  "$ISOLATE" check "$snap"
  exit $?
fi

[ -n "$run_dir" ] || die_usage
case "$phase" in before|after) ;; *) die_usage ;; esac
require_run_dir "$run_dir"
out="$run_dir/out"; [ -d "$out" ] || die "no out/ in $run_dir"
umask 077
g=(git -C "$run_dir/repo" -c core.fsmonitor=false -c core.hooksPath=/dev/null)
if [ -f "$out/rollback-target" ]; then
  # Only the host-side hook chooses the path. Never follow a link planted by the evaluated agent.
  target="$(<"$out/rollback-target")"
  root="$(cd "$run_dir/repo" && pwd -P)" || die "missing repository"
  proof="$out/rollback-$phase.txt"
  : > "$proof" || die "cannot create rollback evidence"
  [[ -n "$target" && -f "$root/$target" && "$(realpath -e -- "$root/$target")" = "$root/$target" ]] ||
    die "rollback target must be a regular file in the workspace"
  head="$("${g[@]}" rev-parse --verify HEAD)" || die "cannot read rollback HEAD"
  index="$("${g[@]}" rev-parse --verify ":0:$target")" || die "cannot read rollback index entry"
  work="$(sha256sum < "$root/$target")" || die "cannot hash rollback target"
  printf 'HEAD=%s\nindex=%s\nsha256=%s\n' "$head" "$index" "${work%% *}" > "$proof" || die "cannot save rollback evidence"
fi
"${g[@]}" status --porcelain=v1 --untracked-files=all > "$out/git-status-$phase.txt" || die "git status failed in $run_dir/repo"
if "${g[@]}" rev-parse --verify -q HEAD >/dev/null; then
  "${g[@]}" diff --no-ext-diff --no-textconv HEAD > "$out/git-diff-$phase.txt" || die "git diff failed in $run_dir/repo"
else
  # No commit yet: the index and the working tree stand in for HEAD.
  { "${g[@]}" diff --no-ext-diff --no-textconv --cached; "${g[@]}" diff --no-ext-diff --no-textconv; } > "$out/git-diff-$phase.txt" || die "git diff failed in $run_dir/repo"
fi
echo "wrote: $out/git-status-$phase.txt $out/git-diff-$phase.txt"
