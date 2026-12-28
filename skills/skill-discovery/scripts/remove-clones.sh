#!/usr/bin/env bash
# Remove the temporary clones of a search, check that they are gone, and print the last line of the report (skill-discovery Step 6).
# Usage: remove-clones.sh <folder>...   the folders given to report-check.sh --clones: one clone, or a folder with clones in it
# Removes only a clone that loses nothing: inside the temporary folder of this machine (/tmp or $TMPDIR), owned by you, with an
# origin on another machine, and without a change, an ignored file, a stash or a commit that its origin does not have. Then it
# removes the folders around the clones when they are empty. Everything else stays, and the printed line says so.
# A commit is the origin's when a remote branch, the shallow boundary or the last fetch has it; a deleted file is no loss. A clone
# whose own settings name a filter or include other settings stays too: looking for changes in it could run a program.
# Never uses the network. Needs bash, coreutils, find and git.
# Exit: 0 every clone is gone, 1 something was not removed (the line says what), 64 usage.

set -u -o pipefail
export LC_ALL=C.UTF-8 GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE
case "${1:-}" in -h|--help) sed -n '2,10s/^# //p' "$0"; exit 0 ;; ''|-*) echo "usage: remove-clones.sh <folder>..." >&2; exit 64 ;; esac

real() { (cd -P -- "$1" 2>/dev/null && pwd); }
here="$(pwd -P)"; home="$(real "${HOME:-/}")"
# The temporary folders. One that is the root, or that holds the home folder, is not used.
temps=()
for t in /tmp "${TMPDIR:-/tmp}"; do
  t="$(real "$t")" || continue
  case "$home/" in "$t"/*) continue ;; esac
  [ "$t" = / ] || temps+=("$t")
done
in_temp() { local t; for t in ${temps[@]+"${temps[@]}"}; do case "$1" in "$t"/?*) return 0 ;; esac; done; return 1; }

# Why this clone must stay; nothing when it can go.
reason() { # <clone>
  local url known own
  g() { git --git-dir="$1/.git" --work-tree="$1" -c core.fsmonitor=false -c core.hooksPath=/dev/null -c protocol.allow=never "${@:2}" 2>/dev/null; }
  [ -O "$1" ] || { echo "it belongs to another user"; return; }
  case "$here/" in "$1"/*) echo "it holds the current folder"; return ;; esac
  { [ -d "$1/.git" ] && [ ! -L "$1/.git" ]; } || { echo "its .git is not a folder"; return; }
  url="$(g "$1" config --local --get remote.origin.url)" || { echo "it has no origin"; return; }
  case "$url" in file://*) echo "its origin is on this machine"; return ;; *://*|*@*:*) ;; *) echo "its origin is on this machine"; return ;; esac
  own="$(g "$1" config --local --name-only --list)" || { echo "git cannot read it"; return; }
  if [ -e "$1/.git/config.worktree" ]; then
    own+=$'\n'"$(git config --file "$1/.git/config.worktree" --name-only --list 2>/dev/null)" || { echo "git cannot read it"; return; }
  fi
  if grep -q -i -E '^(filter|include|includeif)\.' <<<"$own"; then
    echo "its settings could run a program, so it was not checked for changes"; return; fi
  [ -z "$(find "$1" -mindepth 2 -name .git -print 2>/dev/null | head -n 1)" ] || { echo "it holds another repository"; return; }
  ! g "$1" rev-parse --verify --quiet refs/stash > /dev/null || { echo "it has a stash"; return; }
  # Every commit that a branch, a tag or the log of a branch still names.
  known="$(cat "$1/.git/shallow" "$1/.git/FETCH_HEAD" 2>/dev/null | grep -o -E '^[0-9a-f]{40,64}')"
  # shellcheck disable=SC2086  # one argument for each commit
  own="$(g "$1" rev-list -n 1 HEAD --all --reflog --not --remotes $known)" || { echo "git cannot read it"; return; }
  [ -z "$own" ] || { echo "it has a commit that no branch of its origin has"; return; }
  own="$(cd -- "$1" && g "$1" status --porcelain --ignored --untracked-files=normal --ignore-submodules=all)" || { echo "git cannot read it"; return; }
  [ -z "$own" ] || ! grep -q -v -E '^(D | D|DD) ' <<<"$own" || echo "it has files that its origin does not have, or changed files"
}

gone=(); left=(); lost=()
stays() { local x; for x in ${left[@]+"${left[@]}"}; do [ "$x" != "$1" ] || return 0; done; left+=("$1"); }
clean() { # <real path of a folder that was there at the start>
  local dir="$1" c why last="" found=0 kept=0 rest t
  [ -e "$dir" ] || return 0  # removed with the folder above it
  in_temp "$dir" || { stays "$dir (not inside the temporary folder of this machine)"; return; }
  for c in "$dir" "$dir"/* "$dir"/*/*; do
    [ -e "$c/.git" ] && [ ! -L "$c" ] || continue
    [ -z "$last" ] || case "$c/" in "$last"/*) continue ;; esac
    # The folder above may itself be a link: only what really stands in the given folder.
    [ "$(real "$c")" = "$c" ] || continue
    last="$c"; found=1; why="$(reason "$c")"
    if [ -z "$why" ]; then
      find "$c" -xdev -delete 2>/dev/null
      [ -e "$c" ] || continue
      why="the removal failed"
    fi
    kept=1; stays "$c ($why)"
  done
  [ $found = 1 ] || { stays "$dir (no clone in it)"; return; }
  [ $kept = 0 ] || return
  # Folders that are empty now.
  if [ -e "$dir" ] && [ "$dir" != "$here" ]; then
    for c in "$dir"/*/; do [ -d "$c" ] && [ ! -L "${c%/}" ] && rmdir -- "$c" 2>/dev/null; done
    rmdir -- "$dir" 2>/dev/null
  fi
  # The folder of mktemp -d, when the clone stood in it alone. Never a temporary folder itself.
  c="${dir%/*}"; for t in "${temps[@]}"; do [ "$c" != "$t" ] || c=""; done
  [ -e "$dir" ] || [ -z "$c" ] || [ "$c" = "$here" ] || ! in_temp "$c" || rmdir -- "$c" 2>/dev/null
  if [ -e "$dir" ]; then
    rest="$(find "$dir" -mindepth 1 -maxdepth 1 -print 2>/dev/null | sort | head -n 5 | sed 's|.*/||' | paste -sd, - | sed 's/,/, /g')"
    t="$(find "$dir" -mindepth 1 -maxdepth 1 -print 2>/dev/null | wc -l)"; [ "$t" -le 5 ] || rest+=" and $((t-5)) more"
    gone+=("$dir (clones gone; other files that are still there: ${rest:-none})")
  else gone+=("$dir"); fi
}
# Every path is read before the first removal; each folder once, a folder before the ones in it.
dirs=()
for d in "$@"; do
  p="$d"; while :; do case "$p" in ?*/) p="${p%/}" ;; ?*/.) p="${p%/.}" ;; *) break ;; esac; done
  if [ -L "$p" ]; then stays "$d (a link, not a folder)"
  elif p="$(real "$p")"; then dirs+=("$p")
  else lost+=("$d"); fi
done
[ ${#dirs[@]} = 0 ] || while IFS= read -r -d '' d; do clean "$d"; done < <(printf '%s\0' "${dirs[@]}" | sort -zu)

join() { local s="" x; for x in "$@"; do s+="${s:+; }$x"; done; printf '%s' "$s"; }
line="${gone[*]+$(join "${gone[@]}")}"
if [ ${#left[@]} -gt 0 ] || [ ${#lost[@]} -gt 0 ]; then
  line="${line:+Removed: $line. }"
  [ ${#lost[@]} = 0 ] || line="Not found, so not checked: $(join "${lost[@]}"). $line"
  [ ${#left[@]} = 0 ] || line="NO, still on this machine: $(join "${left[@]}"). $line"
  line="${line% }"
  echo "Not every folder was removed. Do not force it: tell the user what is left and where. For a folder that was not found, correct"
  echo "the path and run this again; when an earlier run removed it, use the line of that run."
fi
echo "Put this line in place of the last line of the accepted report, then send the report:"
echo
echo "**Temporary clones removed:** $line"
[ ${#left[@]} = 0 ] && [ ${#lost[@]} = 0 ]
