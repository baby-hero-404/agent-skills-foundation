#!/usr/bin/env bash
# Make the temporary copy of a rule-enforcement proof: a new private folder <folder> (mode 700) holding <folder>/repo, an
# isolated copy of the working tree:
# - files and folders whose names say they may hold secrets (.env*, *.pem, *.key, id_rsa*, *credential*, *secret*, in any
#   case) are left out, never opened, and listed by path;
# - no .git is copied, at any depth: its history, configuration and hooks stay behind, and a linked worktree's .git file
#   cannot lead back to the original. If the project is a git work tree, <folder>/repo gets a new repository whose one
#   commit holds the files the project tracks (minus those left out), so a check that lists tracked files still works;
# - a symbolic link is copied as a link only if it points inside the project; a link that leaves it is left out and listed.
#   After the copy, a link that does not resolve inside <folder>/repo (such as an absolute link to a project file, which
#   would still point at the original) is removed and listed, so no command in the copy can write through it to the original.
# Usage: proof-copy.sh <folder>   (run from the project root; <folder> is absolute, outside the project, and must not exist)
# Writes only inside <folder>, never uses the network. Every file and folder of the copy is writable by its owner, so that
# rm -r can remove it. Needs bash, coreutils (readlink -f), find, tar and git.
# Output: "left out: <path>", "left out (link outside the project): <path>" and "left out (link outside the copy): <path>", then "copy: <folder>/repo (<N> files)".
# Exit: 0 copied, 1 refused (not at a project root, a GIT_DIR-like variable is set, <folder> exists or is inside the project,
# copy failed), 64 usage.
set -o pipefail

usage() { echo "usage: proof-copy.sh <folder>   (an absolute path that does not exist yet, outside the project)" >&2; exit 64; }
[ $# = 1 ] || usage
case "$1" in -*) usage ;; /*) dest="${1%/}" ;; *) usage ;; esac
[ -n "$dest" ] || usage

[ -d .git ] || [ -f .git ] || { echo "refused: run from the project root (no .git here)"; exit 1; }
# These variables make git use another repository, work tree or index than the folder it runs in (-C does not undo them),
# so the commands below could write to a repository that is not the copy.
for v in GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_OBJECT_DIRECTORY GIT_ALTERNATE_OBJECT_DIRECTORIES GIT_COMMON_DIR GIT_NAMESPACE; do
  [ -z "${!v+x}" ] || { echo "refused: $v is set in the environment; unset it so git works on the folder it runs in"; exit 1; }
done
root="$(pwd -P)"
parent="$(cd "$(dirname "$dest")" 2>/dev/null && pwd -P)" || { echo "refused: the parent of $dest does not exist"; exit 1; }
case "$parent/" in "$root"/*) echo "refused: $dest is inside the project"; exit 1 ;; esac

# No -p: an existing folder may hold another session's data, so it is never reused.
if ! mkdir -m 700 "$dest" 2>/dev/null; then
  if [ -e "$dest" ] || [ -L "$dest" ]; then echo "refused: $dest already exists; it may hold another session's data"; else echo "refused: cannot create $dest"; fi
  exit 1
fi
mkdir "$dest/repo" || { rmdir "$dest"; echo "refused: cannot create $dest/repo"; exit 1; }
failed() { chmod -R u+w "$dest" 2>/dev/null; echo "refused: $1; $dest holds a partial copy, remove that folder"; exit 1; }

secret=( \( -iname '.env' -o -iname '.env.*' -o -iname '*.pem' -o -iname '*.key' -o -iname 'id_rsa*' -o -iname '*credential*' -o -iname '*secret*' \) )
find . -mindepth 1 -name .git -prune -o "${secret[@]}" -prune -print | LC_ALL=C sort | sed 's#^\./#left out: #'

# Every entry to copy, NUL-separated; links whose real target leaves the project are reported and dropped.
list="$(mktemp)" || failed "cannot make a temporary file"
trap 'rm -f "$list"' EXIT
find . -mindepth 1 \( -name .git -o "${secret[@]}" \) -prune -o \( -type f -o -type l -o -type d \) -print0 \
  | while IFS= read -r -d '' p; do
      if [ -L "$p" ]; then
        t="$(readlink -f -- "$p" 2>/dev/null)"
        case "$t" in "$root"/*) ;; *) printf 'left out (link outside the project): %s\n' "${p#./}"; continue ;; esac
      fi
      printf '%s\0' "$p" >> "$list"
    done | LC_ALL=C sort
tar --null --no-recursion -T "$list" -cf - | (cd "$dest/repo" && tar -xpf -) || failed "the copy failed"
chmod -R u+w "$dest/repo" || failed "cannot make $dest/repo writable"

# A kept link must still resolve inside the copy: an absolute link (or a relative one that climbs out and back) would
# lead to the original. Such links are removed before the new repository is made.
copy="$(cd "$dest/repo" && pwd -P)" || failed "cannot resolve $dest/repo"
find "$copy" -type l -print0 | LC_ALL=C sort -z | while IFS= read -r -d '' l; do
  t="$(readlink -f -- "$l" 2>/dev/null)"
  case "$t" in "$copy"/*) ;; *) rm -f -- "$l" || exit 1; printf 'left out (link outside the copy): %s\n' "${l#"$copy"/}" ;; esac
done || failed "cannot remove a link that leads outside the copy"

# A new repository: the project's tracked files that were copied, in one commit. The project's git configuration (filters,
# hooks, fsmonitor) is not used, and the user's hooks and signing settings are switched off for this commit.
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  g() { git -C "$dest/repo" -c core.hooksPath=/dev/null -c commit.gpgsign=false -c advice.addEmptyPathspec=false -c user.name=proof -c user.email=proof@localhost "$@"; }
  g init -q || failed "git init failed"
  [ "$(g rev-parse --absolute-git-dir 2>/dev/null)" = "$copy/.git" ] && [ "$(g rev-parse --show-toplevel 2>/dev/null)" = "$copy" ] ||
    failed "git does not resolve the copy's own repository"
  git -c core.fsmonitor=false ls-files -z | while IFS= read -r -d '' f; do
    { [ -e "$dest/repo/$f" ] || [ -L "$dest/repo/$f" ]; } && printf '%s\0' "$f"
  done | g add -f --pathspec-from-file=- --pathspec-file-nul || failed "git add failed"
  g commit -q --allow-empty -m "proof copy of the tracked files" || failed "git commit failed"
  chmod -R u+w "$dest/repo/.git" || failed "cannot make $dest/repo/.git writable"
fi
echo "copy: $dest/repo ($(find "$dest/repo" -path "$dest/repo/.git" -prune -o \( -type f -o -type l \) -print | wc -l | tr -d ' ') files)"
