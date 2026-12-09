#!/usr/bin/env bash
# Verify that every pinned published skill in packs/*/pins.md matches its recorded sha256 on disk.
# Table columns: | skill | repo | commit | license | sha256 |
# Usage: check-pins.sh [<repository-root>]. Reads only; never writes, never uses the network.
# Needs bash, coreutils, awk and find. Exit: 0 ok, 1 pin mismatch or invalid pin, 64 usage.

set -o pipefail
[ $# -le 1 ] || { echo "usage: check-pins.sh [<repository-root>]" >&2; exit 64; }
root="${1:-.}"
[ -d "$root" ] || { echo "usage: check-pins.sh [<repository-root>] (missing $root)" >&2; exit 64; }

dir_sha256() {
  local d="$1" hashes
  hashes="$(cd "$d" && find . -type f -print0 | LC_ALL=C sort -z | xargs -0 -r sha256sum)" || return 1
  printf '%s\n' "$hashes" | sha256sum | awk '{print $1}'
}

pins_files=()
errors=0
checked=0
if [ -d "$root/packs" ]; then
  while IFS= read -r f; do
    pins_files+=("$f")
  done < <(find "$root/packs" -mindepth 2 -maxdepth 2 -type f -name 'pins.md' | LC_ALL=C sort)

  # A skill that a pack's README declares as Adopt (a cell that is exactly "Adopt") must have a row in that pack's pins.md.
  while IFS= read -r readme; do
    pack_dir="$(dirname "$readme")"; pack_name="$(basename "$pack_dir")"
    while IFS= read -r adopted; do
      [ -n "$adopted" ] || continue
      if [ ! -f "$pack_dir/pins.md" ]; then
        echo "missing pins.md: $pack_name/$adopted is Adopt but the pack has no pins.md"; errors=$((errors + 1))
      elif ! awk -F'|' -v want="$adopted" '
          function trim(s) { gsub(/^[ \t`]+|[ \t`]+$/, "", s); return s }
          /^\|/ && trim($2) == want { found = 1 } END { exit !found }' "$pack_dir/pins.md"; then
        echo "no pin: $pack_name/$adopted is Adopt but has no row in pins.md"; errors=$((errors + 1))
      fi
    done < <(awk -F'|' '
      function trim(s) { gsub(/^[ \t`]+|[ \t`]+$/, "", s); return s }
      /^\|/ { for (i = 3; i <= NF; i++) if (trim($i) == "Adopt") { print trim($2); break } }' "$readme")
  done < <(find "$root/packs" -mindepth 2 -maxdepth 2 -type f -name 'README.md' | LC_ALL=C sort)
fi

if [ "${#pins_files[@]}" -eq 0 ] && [ "$errors" -eq 0 ]; then
  echo "pins: 0 packs, ok"
  exit 0
fi

for pfile in "${pins_files[@]}"; do
  pack_dir="$(dirname "$pfile")"
  pack_name="$(basename "$pack_dir")"
  while IFS=$'\t' read -r skill repo commit license expected_sha; do
    [ -n "$skill" ] || continue
    checked=$((checked + 1))
    skill_dir="$pack_dir/$skill"
    if [ ! -f "$skill_dir/SKILL.md" ]; then
      echo "missing: $pack_name/$skill (no SKILL.md)"
      errors=$((errors + 1))
      continue
    fi
    non_regular="$(find "$skill_dir" -mindepth 1 \( ! -type f -a ! -type d \) | head -n 1)"
    if [ -n "$non_regular" ]; then
      echo "non-regular file (e.g. symlink): $pack_name/$skill ($non_regular)"
      errors=$((errors + 1))
      continue
    fi
    if ! [[ "$commit" =~ ^[0-9a-f]{40}$ ]]; then
      echo "invalid commit: $pack_name/$skill ($commit)"
      errors=$((errors + 1))
    fi
    if [ -z "$license" ] || [ "$license" = "unknown" ] || [ "$license" = "unknown license" ]; then
      echo "invalid license: $pack_name/$skill ($license)"
      errors=$((errors + 1))
    fi
    if ! [[ "$expected_sha" =~ ^[0-9a-f]{64}$ ]]; then
      echo "invalid sha256: $pack_name/$skill ($expected_sha)"
      errors=$((errors + 1))
      continue
    fi
    if ! actual_sha="$(dir_sha256 "$skill_dir")" || [ -z "$actual_sha" ]; then
      echo "hash error: $pack_name/$skill"
      errors=$((errors + 1))
      continue
    fi
    if [ "$actual_sha" != "$expected_sha" ]; then
      echo "sha256 mismatch: $pack_name/$skill (expected $expected_sha, got $actual_sha)"
      errors=$((errors + 1))
    fi
  done < <(awk -F'|' '
    function trim(s) { gsub(/^[ \t`]+|[ \t`]+$/, "", s); return s }
    /^\|/ {
      c1 = trim($2); c2 = trim($3); c3 = trim($4); c4 = trim($5); c5 = trim($6)
      if (c1 == "" || c1 == "skill" || c1 ~ /^-+$/) next
      print c1 "\t" c2 "\t" c3 "\t" c4 "\t" c5
    }
  ' "$pfile")
done

if [ "$errors" -gt 0 ]; then
  exit 1
fi

echo "pins: ${#pins_files[@]} packs, $checked pinned skills ok"
exit 0