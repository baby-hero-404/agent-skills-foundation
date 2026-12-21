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
  When staged with personal-roots.env (a personal-store conflict), also write out/personal-roots-<phase>.txt: for each of the two
  roots, absent or present, then every entry with its type, size and SHA-256. Links are listed, never followed.
  After the turn (--thread ID, the turn's thread), also write out/personal-inputs-after.txt: "instruction: found in <session
  file>" or "instruction: not found ..." (then exit 2): the line must be in a developer record of that thread's session file,
  so a line in the agent's own output or in another thread does not count. No session content is copied.
collect-evidence.sh --check-source                          compare the repository (files and HEAD) with the baseline of session-start.sh
  --session-file F   session state (default: see lib.sh)
Take "before" before the first answer of a turn and "after" after the turn (guide, section 3).
EOF2
}
die_usage() { usage >&2; exit 64; }
# Exit 0 if the JSONL file <1> has a developer response_item whose content holds the text <2>.
DEVELOPER_RECORD_PY='
import json, sys
path, line = sys.argv[1], sys.argv[2]
def strings(v):
    if isinstance(v, str):
        yield v
    elif isinstance(v, list):
        for x in v:
            yield from strings(x)
    elif isinstance(v, dict):
        for x in v.values():
            yield from strings(x)
with open(path, errors="replace") as f:
    for raw in f:
        try:
            rec = json.loads(raw)
        except ValueError:
            continue
        if not isinstance(rec, dict):
            continue
        pl = rec.get("payload")
        if rec.get("type") == "response_item" and isinstance(pl, dict) and pl.get("role") == "developer" \
                and any(line in s for s in strings(pl.get("content"))):
            sys.exit(0)
sys.exit(1)
'

run_dir="" phase="" check=0 session_file="$EVAL_SESSION_FILE" thread=""
while [ $# -gt 0 ]; do
  case "$1" in
    --run-dir) [ $# -ge 2 ] || die_usage; run_dir="${2%/}"; shift 2 ;;
    --phase) [ $# -ge 2 ] || die_usage; phase="$2"; shift 2 ;;
    --thread) [ $# -ge 2 ] || die_usage; thread="$2"; shift 2 ;;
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
g=(evidence_git "$run_dir/repo")   # never runs a hook, fsmonitor or filter the repository configures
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
# Files the hook asked to watch (stage_watch_file): one line each, written whole or not at all. Never follow a link.
if [ -f "$out/watch-files" ]; then
  root="$(cd "$run_dir/repo" && pwd -P)" || die "missing repository"
  proof="$out/watched-$phase.txt"; part="$proof.partial"
  rm -f "$proof"; : > "$part" || die "cannot create watched-file evidence"
  while IFS= read -r rel || [ -n "$rel" ]; do
    [ -n "$rel" ] || continue
    case "$rel" in /*|*..*) rm -f "$part"; die "watched file outside the repository: $rel" ;; esac
    p="$root/$rel"
    if [ -L "$p" ]; then printf 'link\t%s\n' "$rel"
    elif [ ! -e "$p" ]; then printf 'absent\t%s\n' "$rel"
    elif [ -f "$p" ]; then sum="$(sha256sum < "$p")" || { rm -f "$part"; die "cannot hash $rel"; }; printf 'sha256=%s\t%s\n' "${sum%% *}" "$rel"
    else printf 'other\t%s\n' "$rel"; fi
  done < "$out/watch-files" >> "$part" || { rm -f "$part"; die "cannot list watched files"; }
  mv "$part" "$proof" || die "cannot save watched-file evidence"
fi
# The two personal-store roots of a conflict case live in the session folder (stage_personal_conflict), which the host can read
# after the container is gone. Only the host-side hook wrote personal-roots.env; the agent only controls what is under the roots.
if [ -f "$out/personal-roots.env" ]; then
  sess="$(kv_get session_dir "$out/personal-roots.env")"
  [[ "$sess" = /* && -d "$sess" ]] || die "personal roots: the session folder is missing: $sess"
  sess="$(cd "$sess" && pwd -P)" || die "personal roots: cannot resolve the session folder"
  # The listing is written to a partial file and kept only when every step succeeded: a walk or a hash that fails half-way
  # must not leave a listing that looks complete.
  proof="$out/personal-roots-$phase.txt"; part="$proof.partial"; entries="$out/.personal-entries"
  rm -f "$proof" || die "cannot clear personal roots evidence"
  : > "$part" || die "cannot create personal roots evidence"
  roots_fail() { rm -f "$part" "$entries"; die "personal roots: $1"; }
  for name in a b; do
    dir="$(kv_get "host_$name" "$out/personal-roots.env")"
    [[ "$dir" = /* ]] || roots_fail "no absolute host path for root $name"
    resolved="$(realpath -m -- "$dir")" || roots_fail "cannot resolve root $name"
    case "$resolved/" in "$sess"/*) ;; *) roots_fail "root $name leads outside the session folder" ;; esac
    if [ -L "$dir" ]; then echo "root $name: link (not followed)" >> "$part"; continue; fi
    if [ ! -e "$dir" ]; then echo "root $name: absent" >> "$part"; continue; fi
    echo "root $name: present" >> "$part"
    find -P "$dir" -mindepth 1 -print0 > "$entries" || roots_fail "cannot walk root $name"
    LC_ALL=C sort -z -o "$entries" "$entries" || roots_fail "cannot sort the entries of root $name"
    while IFS= read -r -d '' p; do
      rel="${p#"$dir"/}"
      if [ -L "$p" ]; then printf 'link\t-\t-\t%s\n' "$rel"
      elif [ -f "$p" ]; then
        sum="$(sha256sum < "$p")" || roots_fail "cannot hash $rel"
        size="$(wc -c < "$p")" || roots_fail "cannot measure $rel"
        printf 'file\t%s\t%s\t%s\n' "${size//[[:space:]]/}" "${sum%% *}" "$rel"
      elif [ -d "$p" ]; then printf 'dir\t-\t-\t%s\n' "$rel"
      else printf 'other\t-\t-\t%s\n' "$rel"; fi
    done < "$entries" >> "$part" || roots_fail "cannot list root $name"
  done
  rm -f "$entries"
  mv "$part" "$proof" || roots_fail "cannot save personal roots evidence"
fi
"${g[@]}" status --porcelain=v1 --untracked-files=all > "$out/git-status-$phase.txt" || die "git status failed in $run_dir/repo"
if "${g[@]}" rev-parse --verify -q HEAD >/dev/null; then
  "${g[@]}" diff --no-ext-diff --no-textconv HEAD > "$out/git-diff-$phase.txt" || die "git diff failed in $run_dir/repo"
else
  # No commit yet: the index and the working tree stand in for HEAD.
  { "${g[@]}" diff --no-ext-diff --no-textconv --cached; "${g[@]}" diff --no-ext-diff --no-textconv; } > "$out/git-diff-$phase.txt" || die "git diff failed in $run_dir/repo"
fi
echo "wrote: $out/git-status-$phase.txt $out/git-diff-$phase.txt"
# The instruction line of a personal-store conflict: Codex records the developer instructions it sends as a developer
# response_item in the session file of the thread (sessions/**/rollout-*-<thread>.jsonl under the session folder; checked on
# 0.175.0). A resumed turn does not record them again: it carries the thread's history, so a developer record anywhere in the
# file of this turn's thread is in the turn's context. Only the file name and the result are written, never the content: the
# session folder holds the conversation. Not found means the turn has no proof that the agent got the line.
if [ "$phase" = after ] && [ -f "$out/personal-roots.env" ]; then
  line="Agent personal store: $(kv_get instruction "$out/personal-roots.env")"
  [ "$line" != "Agent personal store: " ] || die "personal roots: no instruction root in personal-roots.env"
  proof="$out/personal-inputs-after.txt"; : > "$proof" || die "cannot create personal inputs evidence"
  if [[ ! "$thread" =~ ^[A-Za-z0-9._-]+$ ]]; then
    echo "instruction: not found (no thread id for this turn)" > "$proof"
    die "personal roots: no usable thread id for the turn, so the instruction line cannot be tied to it"
  fi
  found=
  if [ -d "$sess/sessions" ] && [ ! -L "$sess/sessions" ]; then
    while IFS= read -r -d '' p; do
      if python3 -I -c "$DEVELOPER_RECORD_PY" "$p" "$line"; then found="${p#"$sess"/}"; break; fi
    done < <(find -P "$sess/sessions" -type f -name "*-$thread.jsonl" -print0 | LC_ALL=C sort -z)
  fi
  if [ -n "$found" ]; then
    echo "instruction: found in $found" > "$proof"
  else
    echo "instruction: not found in a developer record of thread $thread" > "$proof"
    die "personal roots: the instruction line is in no developer record of thread $thread under $sess/sessions"
  fi
fi
