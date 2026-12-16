#!/usr/bin/env bash
# Compares each adopted skill listed in a pins.md with the sha256 of its folder (skill-standard B3, B9 exemption).
# Reads only the files it is given and the folders beside them, never writes, never uses the network.
# Needs bash, coreutils (or shasum), find and awk.

set -o pipefail

usage() {
  cat <<'EOF'
pin-check.sh <pins.md>...
  pins.md is a Markdown table | skill | repo | commit | license | sha256 |; each skill folder sits beside it.
  Prints one line per row: <pins.md>  <skill>  <status>  <folder sha256>  <pinned sha256>
  status: match (exempt from B9), mismatch (edited: an Adapt skill, check B9),
          missing (no folder), unverified (<reason>; never exempt).
Exit: 0 every row matches, 1 any other status or an unreadable pins.md, 64 usage.
EOF
}
die_usage() { usage >&2; exit 64; }

if command -v sha256sum >/dev/null 2>&1; then sum() { sha256sum; }
elif command -v shasum >/dev/null 2>&1; then sum() { shasum -a 256; }
else sum() { return 127; }
fi

# Same digest as skill-audit Step 4: sha256 of the sorted per-file sha256 list.
folder_sha256() {
  local list
  list="$(cd "$1" && find . -type f -print0 | LC_ALL=C sort -z | xargs -0 -r sh -c '
    if command -v sha256sum >/dev/null 2>&1; then sha256sum "$@"; else shasum -a 256 "$@"; fi' sh)" || return 1
  [ -n "$list" ] || return 1
  printf '%s\n' "$list" | sum | awk '{print $1}'
}

[ $# -gt 0 ] || die_usage
case "$1" in -h|--help) usage; exit 0 ;; -*) die_usage ;; esac

rc=0
printf 'pins\tskill\tstatus\tfolder_sha256\tpinned_sha256\n'
for pins in "$@"; do
  if [ ! -f "$pins" ]; then echo "not a file: $pins" >&2; rc=1; continue; fi
  dir="$(dirname "$pins")"; rows=0
  while IFS=$'\t' read -r skill pin; do
    rows=$((rows + 1))
    folder="$dir/$skill"; actual="-"
    if ! [[ "$skill" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]]; then folder=""; status="unverified (skill name is not a folder name)"
    elif [ -L "$folder" ]; then status="unverified (skill folder is a link)"
    elif [ ! -d "$folder" ]; then status="missing"
    elif ! [[ "$pin" =~ ^[0-9a-f]{64}$ ]]; then status="unverified (pin is not a sha256)"
    elif [ -n "$(find "$folder" -mindepth 1 ! -type f ! -type d -print -quit)" ]; then status="unverified (folder holds a link or special file)"
    elif ! command -v sha256sum >/dev/null 2>&1 && ! command -v shasum >/dev/null 2>&1; then status="unverified (no sha256sum or shasum)"
    elif ! actual="$(folder_sha256 "$folder")" || [ -z "$actual" ]; then actual="-"; status="unverified (could not hash the folder)"
    elif [ "$actual" = "$pin" ]; then status="match"
    else status="mismatch"
    fi
    [ "$status" = match ] || rc=1
    printf '%s\t%s\t%s\t%s\t%s\n' "$pins" "$skill" "$status" "$actual" "${pin:--}"
  done < <(awk -F'|' '
    function trim(s) { gsub(/^[ \t`]+|[ \t`]+$/, "", s); return s }
    /^\|/ { s = trim($2); if (s == "" || s == "skill" || s ~ /^[-: ]+$/) next; print s "\t" trim($6) }' "$pins")
  if [ "$rows" -eq 0 ]; then echo "no pin rows in $pins" >&2; rc=1; fi
done
exit "$rc"
