# shellcheck shell=bash disable=SC2034
# Shared by the scripts in this folder. Source it; it defines values and helpers and runs nothing.
# Spec: AGENTS.md rule 9. Every path or command the evaluation guide used to spell out lives here or in a script
# next to this file, so a layout change is a change to scripts (and their tests), never to the guide or to new reports.
# The skill's own paths (skill id, cases directory, reports directory) come from `isolate.sh paths`, not from here.

ASF_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
ISOLATE="${ASF_ISOLATE:-$ASF_ROOT/skills/skill-evaluator/scripts/isolate.sh}"
CODEX_CONFIG_TEMPLATE="$ASF_ROOT/scripts/skill-evaluation/codex-config.toml.tmpl"
# Temporary evaluation artifacts, relative to the repository being evaluated (the current folder). Also read by the
# Makefile (eval-clean, eval-smoke) and listed in .gitignore: keep this line as plain NAME=value for the Makefile's sed.
EVAL_TMP_DIR=.evals
EVAL_RUNS_DIR="$EVAL_TMP_DIR/runs"
EVAL_SESSION_FILE="$EVAL_TMP_DIR/session.env"
# aicli-run mounts the case workspace, not the run folder. The with-skill arm stages its skill inside the workspace.
AICLI_WORKSPACE_MOUNT=/workspace
EVAL_SKILL_DIR=.eval-skill
# The pinned aicli Codex profile mounts this child of --session-dir as the container's Codex home.
AICLI_CODEX_STATE_DIR=.codex
AICLI_CODEX_STATE_MOUNT="/home/agent/$AICLI_CODEX_STATE_DIR"
PERSONAL_STORE_SUBDIR=asf-personal

# Keep Docker as the filesystem boundary. Restricting the filesystem again would require
# nested bubblewrap; the network-only profile can deny sockets without a user namespace.
OFFLINE_TOOL_CONFIG=('default_permissions="offline"' 'permissions.offline.filesystem={":root"="write"}'
  'permissions.offline.network.enabled=false' 'web_search="disabled"')

# Docker --network none removes routes but permits socket creation. Require an explicit
# permission denial in the real CLI sandbox without mounting the login, workspace or session.
probe_offline_tools() {
  local image="$1" payload="$2" cfg
  local -a args=()
  for cfg in "${OFFLINE_TOOL_CONFIG[@]}"; do args+=(-c "$cfg"); done
  docker run --rm --pull=never --network none --cap-drop ALL --security-opt no-new-privileges --pids-limit 512 \
    --mount "type=bind,src=$payload,dst=/probe,readonly" --entrypoint /probe/bin/codex "$image" \
    sandbox "${args[@]}" -- python3 -I -c '
import socket, sys
for family in (socket.AF_INET, socket.AF_INET6):
    for kind in (socket.SOCK_STREAM, socket.SOCK_DGRAM):
        try:
            with socket.socket(family, kind):
                sys.exit("socket creation permitted")
        except PermissionError:
            pass
print("ASF_TOOL_NETWORK_DENIED")'
}

# Print "env: <value>" (or "env: <unset>") for one environment variable as the agent's shell sees it under the given Codex
# settings, without a model call: same image and Codex payload as the turn, no network. The full-access sandbox mode is the one
# the turn uses (the container is the boundary); with it, `codex sandbox` applies shell_environment_policy (checked on 0.175.0).
probe_shell_env() { # <image> <payload> <NAME> [<key=value>...]
  local image="$1" payload="$2" name="$3" cfg
  shift 3
  local -a args=(-c 'sandbox_mode="danger-full-access"')
  for cfg in "$@"; do args+=(-c "$cfg"); done
  docker run --rm --pull=never --network none --cap-drop ALL --security-opt no-new-privileges --pids-limit 512 \
    --mount "type=bind,src=$payload,dst=/probe,readonly" --entrypoint /probe/bin/codex "$image" \
    sandbox "${args[@]}" -- python3 -I -c '
import os, sys
v = os.environ.get(sys.argv[1])
print("env: " + ("<unset>" if v is None else v))' "$name"
}

die() { echo "$*" >&2; exit 2; }

# Private files of the turns: the login of a running turn (run-turn.sh) and one session folder per run (prepare-turn.sh).
# Usually memory-backed and small. finish-run.sh leaves the session folders (they hold the conversations), so they add up.
eval_private_root() { printf '%s\n' "${ASF_EVAL_TMP_ROOT:-${XDG_RUNTIME_DIR:-/tmp}/asf-eval-$(id -u)}"; }
EVAL_SESSIONS_SUBDIR=sessions
# Refuse (return 2, with the reason) when the disk of the session folders has less than <mb> MB free. A turn on a full disk
# goes on and answers from failed commands, so this comes before any model call.
need_session_space() { # <mb> <what for>
  local root dir free
  root="$(eval_private_root)"; dir="$root"
  while [ ! -d "$dir" ]; do dir="$(dirname "$dir")"; done
  free="$(df -Pm -- "$dir" 2>/dev/null | awk 'NR == 2 { print $4 }')"
  [[ "$free" =~ ^[0-9]+$ ]] || { echo "note: could not read the free space of $dir" >&2; return 0; }
  [ "$free" -lt "$1" ] || return 0
  echo "not enough space for the session folders: $free MB free in $dir, $2 needs about $1 MB." \
    "Free some first: $root/$EVAL_SESSIONS_SUBDIR keeps one folder per run until someone removes it; move or delete those of batches that are graded" >&2
  return 2
}

# The Git folder that holds the evidence of a workspace: out/evidence.git when the case starts outside Git (hide_git), else the
# workspace's own .git. Never one found further up: a run folder lies inside this repository, and git would climb to it.
evidence_git_dir() { # <repo>
  local repo hidden
  repo="$(cd "$1" 2>/dev/null && pwd -P)" || { echo "no such workspace: $1" >&2; return 1; }
  hidden="${repo%/*}/out/evidence.git"
  if [ -d "$hidden" ]; then printf '%s\n' "$hidden"
  elif [ -e "$repo/.git" ]; then printf '%s\n' "$repo/.git"
  else echo "no Git data for the workspace: $repo" >&2; return 1; fi
}

# Make the workspace of run folder <1> a plain folder: its Git data moves to out/evidence.git, which the container does not
# mount, so status and diff can still be collected. A workspace without .git (plain mode) gets its present files as the start.
hide_git() { # <run dir>
  local repo="$1/repo" hidden="$1/out/evidence.git"
  [ ! -e "$hidden" ] || { [ ! -e "$repo/.git" ]; return; }
  if [ ! -e "$repo/.git" ]; then
    git -C "$repo" init -q && git -C "$repo" add -A -- . ":(exclude)$EVAL_SKILL_DIR" &&
      git -C "$repo" -c user.name=eval -c user.email=eval@localhost commit -q --allow-empty -m "initial state" || return 1
  fi
  [ -d "$repo/.git" ] && [ ! -L "$repo/.git" ] && mv -- "$repo/.git" "$hidden"
}

# Porcelain status of a workspace. When the case starts outside Git, a .git the run created is listed too: git never names it.
evidence_status() { # <repo> [status args...]
  local repo="$1" gd; shift
  gd="$(evidence_git_dir "$repo")" || return 1
  evidence_git "$repo" status --porcelain=v1 "$@" || return
  case "$gd" in */out/evidence.git) [ ! -e "$repo/.git" ] || echo '?? .git/' ;; esac
}

# evidence_git <repo> <git args...>: git for host-side evidence that runs no program the repository configures. Hooks and
# fsmonitor are off, and every filter.<name> the configuration names gets an empty clean, smudge and process (git then
# runs none) and required=false. Add --no-ext-diff --no-textconv to diff yourself. Returns 2 on a filter name git -c cannot carry.
evidence_git() {
  local repo="$1" name gd args=(); shift
  gd="$(evidence_git_dir "$repo")" || return 1
  args=(-C "$repo" --git-dir="$gd" --work-tree=. -c core.fsmonitor=false -c core.hooksPath=/dev/null)
  while IFS= read -r name; do
    [ -n "$name" ] || continue
    case "$name" in *=*) echo "refused: a filter name in $repo contains '='" >&2; return 2 ;; esac
    args+=(-c "filter.$name.clean=" -c "filter.$name.smudge=" -c "filter.$name.process=" -c "filter.$name.required=false")
  done < <(git --git-dir="$gd" config --name-only --get-regexp '^filter\.' 2>/dev/null | sed -e 's/^filter\.//' -e 's/\.[^.]*$//' | LC_ALL=C sort -u)
  git "${args[@]}" "$@"
}

# A new session file must be a *.env directly in the evaluation temp folder: that is the only place `finish-run.sh all`
# looks, and a session elsewhere would keep its login folder (outside the repository) after "all evaluation artifacts removed".
require_session_file_location() {
  local rel="${1#"$PWD"/}"
  rel="${rel#./}"
  case "$rel" in
    "$EVAL_TMP_DIR"/*.env) [[ "${rel#"$EVAL_TMP_DIR"/}" != */* ]] && return 0 ;;
  esac
  die "the session file must be a *.env file directly in $EVAL_TMP_DIR/ (got: $1)"
}

# Read KEY from a KEY=value file (last one wins); empty if missing. Values never contain a newline.
kv_get() { sed -n "s/^$1=//p" "$2" 2>/dev/null | tail -n 1; }

# Set KEY=value in a KEY=value file: replace the line if present, else append. Needs the file's folder to exist.
kv_set() {
  local key="$1" value="$2" file="$3" tmp
  tmp="$(mktemp)" || return 1
  { grep -v "^$key=" "$file" 2>/dev/null; printf '%s=%s\n' "$key" "$value"; } > "$tmp"
  cat "$tmp" > "$file"; rm -f "$tmp"
}

# A `run` folder made by isolate.sh holds its marker, which names the folder's real path. Refuse any other folder, a link,
# or a repo/ that is a link or lies elsewhere, before deleting or rewriting anything in it: a wrong --run-dir must never
# reach an unrelated repository. run_dir_ok prints the reason and returns 1; require_run_dir dies with it.
run_dir_ok() {
  local real
  { [ -L "${1%/}" ] || [ -L "${1%/}/repo" ] || [ -L "${1%/}/repo/.git" ]; } && { echo "not a run folder (a link): $1"; return 1; }
  real="$(cd "$1" 2>/dev/null && pwd -P)" || { echo "not a run folder: $1"; return 1; }
  [ -f "$real/.isolate-run-dir" ] && [ "$(cat "$real/.isolate-run-dir")" = "$real" ] || { echo "not a run folder made by isolate.sh run (no marker naming it): $1"; return 1; }
  [ -d "$real/repo" ] && [ "$(cd "$real/repo" && pwd -P)" = "$real/repo" ] || { echo "not a run folder (no repo/ inside it): $1"; return 1; }
}
require_run_dir() { local m; m="$(run_dir_ok "$1")" || die "$m"; }

# Only the disposable workspace's Git metadata may hide the harness's skill directory.
exclude_eval_skill() {
  local repo="$1" gd exclude pattern="/$EVAL_SKILL_DIR/"
  [ -d "$repo/$EVAL_SKILL_DIR" ] || return 0
  gd="$(evidence_git_dir "$repo")" || return 1
  exclude="$gd/info/exclude"
  [ ! -L "$gd" ] && [ ! -L "$gd/info" ] && [ ! -L "$exclude" ] || return 1
  grep -qxF -- "$pattern" "$exclude" 2>/dev/null && return 0
  (umask 077; mkdir -p "$gd/info" && printf '\n%s\n' "$pattern" >> "$exclude")
}

# Use the pinned host resolver with cwd inside the staged workspace; never execute
# a script from the fixture on the host. Members are relative to its resolved directories.
fixture_eval_paths() (
  local repo="$1" target="$2" paths member dir
  shift 2
  cd "$repo" || exit 1
  [ -f "$target/SKILL.md" ] || { echo "missing fixture: $target/SKILL.md" >&2; exit 1; }
  paths="$("$ISOLATE" paths "$target")" || { echo "$paths" >&2; exit 1; }
  for member in "$@"; do
    dir="$(sed -n "s/^${member%%:*} dir: //p" <<<"$paths")"
    [ -n "$dir" ] && [ -f "$dir/${member#*:}" ] ||
      { echo "$target: missing fixture ${member#*:} in ${member%%:*} dir ($dir)" >&2; exit 1; }
  done
  printf '%s\n' "$paths"
)

# Make mktemp (and so isolate.sh run) create run folders under the evaluation temp folder.
use_runs_tmpdir() { mkdir -p "$EVAL_RUNS_DIR" && TMPDIR="$(cd "$EVAL_RUNS_DIR" && pwd)" && export TMPDIR; }

# Copy a skill folder to <dest> (which must not exist) without following links; with "strip", drop evals/ and tests/ from
# the copy. Refuses a source that is a symbolic link: `cp -R` keeps it as a link, and removing evals/ from such a "copy"
# removes the original's. Removes only inside <dest>, after checking that the copy is a real folder.
copy_skill_tree() { # <src> <dest> [strip]
  local src="${1%/}" dest="${2%/}" d
  [ ! -L "$src" ] || { echo "refused: the skill folder is a symbolic link: $src" >&2; return 1; }
  [ -d "$src" ] || { echo "no such skill folder: $src" >&2; return 1; }
  [ ! -e "$dest" ] && [ ! -L "$dest" ] || { echo "refused: the copy target exists: $dest" >&2; return 1; }
  cp -RP -- "$src" "$dest" || return 1
  [ -d "$dest" ] && [ ! -L "$dest" ] || { echo "refused: the copy is not a real folder: $dest" >&2; return 1; }
  [ "${3:-}" = strip ] || return 0
  for d in evals tests; do rm -rf -- "${dest:?}/$d"; done
}

# sha256 over a skill folder's files (paths and contents), without evals/ and tests/: what a run receives of a companion skill.
tree_sha256() { (cd "$1" && find . -type f ! -path './evals/*' ! -path './tests/*' -print0 | LC_ALL=C sort -z | xargs -0 -r sha256sum) | sha256sum | cut -d' ' -f1; }

# The inputs a run reads from the working tree (the case prompt, the skill's description, the cases' stage.sh and fixtures) must
# be the ones session-start.sh froze. Compares the skill folder and the cases folder with skill_sha256 and cases_sha256 of the
# session file; prints what differs on stderr and returns 1. A session from before these fingerprints is refused too: it
# cannot show that both arms read the same input. Call it before every model call.
session_inputs_check() { # <session file>
  local sf="$1" sp cdir want got bad=""
  sp="$(kv_get skill_path "$sf")"; cdir="$(kv_get cases_dir "$sf")"
  want="$(kv_get skill_sha256 "$sf")"
  [ -n "$want" ] || { echo "the session has no input fingerprints: start a new session (session-start.sh)" >&2; return 1; }
  got="$(tree_sha256 "$sp" 2>/dev/null)"; [ "$got" = "$want" ] || bad="$bad skill ($sp)"
  want="$(kv_get cases_sha256 "$sf")"
  if [ "$want" = none ]; then [ ! -d "$cdir" ] || bad="$bad cases ($cdir)"
  else got="$(tree_sha256 "$cdir" 2>/dev/null)"; [ "$got" = "$want" ] || bad="$bad cases ($cdir)"; fi
  [ -z "$bad" ] || { echo "changed since the session started:$bad. Run session-start.sh again, or restore the files" >&2; return 1; }
}

# Print harness_commit, harness_dirty (yes|no|unknown), and harness_sha256 over scripts/skill-evaluation/.
harness_state() {
  local dir="$ASF_ROOT/scripts/skill-evaluation" commit="" dirty="unknown" sha="unknown"
  if git -C "$ASF_ROOT" rev-parse --git-dir >/dev/null 2>&1; then
    commit="$(git -C "$ASF_ROOT" log -1 --format=%H -- scripts/skill-evaluation 2>/dev/null || true)"
    if [ -n "$(git -C "$ASF_ROOT" status --porcelain --untracked-files=all -- scripts/skill-evaluation 2>/dev/null)" ]; then
      dirty="yes"
    else
      dirty="no"
    fi
  fi
  if [ -d "$dir" ]; then
    sha="$( (cd "$dir" && find . -type f -print0 | LC_ALL=C sort -z | xargs -0 -r sha256sum) | sha256sum | cut -d' ' -f1 )"
  fi
  printf 'harness_commit=%s\nharness_dirty=%s\nharness_sha256=%s\n' "${commit:-unknown}" "$dirty" "${sha:-unknown}"
}
