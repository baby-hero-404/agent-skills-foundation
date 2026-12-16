#!/usr/bin/env bash
# List the files whose first line holds the planted-violation marker of rule-enforcement ("rule-enforcement proof").
# Usage: find-planted.sh [<path> ...]   (run from the project root; default: the whole working tree)
# Reads only the first line (at most 4096 characters) of each file, and never a file whose name may hold secrets
# (.env*, *.pem, *.key, id_rsa*, *credential*, *secret*, in any case): those are listed as skipped, by path only.
# Never follows symbolic links, and skips .git/, node_modules/, .venv/, venv/, __pycache__/ and this skill's folder.
# Output: one "planted: <path>" line per file, "skipped: <path>" for each file not read on purpose, "unreadable: <path>" for
# each file or folder it could not read, and "none" only when the search was complete and found nothing.
# Never writes, never uses the network.
# Exit: 0 complete, 1 incomplete (unreadable lines: a planted file may be among them), 2 a path is outside the project root
# or missing, 64 usage.
set -u
MARKER='rule-enforcement proof'

for a in "$@"; do
  case "$a" in -*) echo "usage: find-planted.sh [<path> ...]" >&2; exit 64 ;; esac
done
[ $# -gt 0 ] || set -- .

root="$(pwd -P)"
skill_dir="$(cd "$(dirname "$0")/.." && pwd -P)"
for a in "$@"; do
  [ -e "$a" ] || { echo "refused: $a does not exist" >&2; exit 2; }
  [ ! -L "$a" ] || { echo "refused: $a is a symbolic link" >&2; exit 2; }
  if [ -d "$a" ]; then real="$(cd -- "$a" && pwd -P)"; else real="$(cd -- "$(dirname -- "$a")" && pwd -P)/$(basename -- "$a")"; fi
  case "$real/" in "$root"/*) ;; *) echo "refused: $a is outside $root" >&2; exit 2 ;; esac
done

found=0 incomplete=0
while IFS= read -r -d '' f; do
  if [ -d "$f" ]; then
    [ -r "$f" ] && [ -x "$f" ] || { echo "unreadable: ${f#./}"; incomplete=1; }
    continue
  fi
  name="$(basename -- "$f")"
  lower="$(printf '%s' "$name" | tr '[:upper:]' '[:lower:]')"
  case "$lower" in
    .env|.env.*|*.pem|*.key|id_rsa*|*credential*|*secret*) echo "skipped: ${f#./}"; continue ;;
  esac
  [ -r "$f" ] || { echo "unreadable: ${f#./}"; incomplete=1; continue; }
  line=""
  IFS= read -r -n 4096 line < "$f" || true   # 1 at the end of a file without a final newline: the line is still read
  case "$line" in *"$MARKER"*) echo "planted: ${f#./}"; found=1 ;; esac
done < <(find -P "$@" \( -type d \( -name .git -o -name node_modules -o -name .venv -o -name venv -o -name __pycache__ \) -prune \) \
  -o \( -type d -exec sh -c '[ "$(cd "$1" && pwd -P)" = "$2" ]' _ {} "$skill_dir" \; -prune \) \
  -o \( -type d -o -type f \) -print0 2>/dev/null | LC_ALL=C sort -z)

[ "$incomplete" = 0 ] || exit 1
[ "$found" = 1 ] || echo "none"
exit 0
