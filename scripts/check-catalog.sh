#!/usr/bin/env bash
# Check docs/catalog.md against skills/: each skill directory has exactly one row, with the version in its SKILL.md,
# and no row names a skill that does not exist. A row is a table line whose first cell is `name`.
# Usage: check-catalog.sh [<repository-root>]. Reads only; never writes, never uses the network.
# Exit: 0 ok, 1 mismatch, 64 usage. Spec: docs/openspecs/onboarding-docs/spec.md D3 (skill-standard B7).

set -o pipefail
[ $# -le 1 ] || { echo "usage: check-catalog.sh [<repository-root>]" >&2; exit 64; }
root="${1:-.}"
[ -d "$root/skills" ] || { echo "usage: check-catalog.sh [<repository-root>] (no skills/ in $root)" >&2; exit 64; }
catalog="$root/docs/catalog.md"
[ -f "$catalog" ] || { echo "catalog: missing $catalog" >&2; exit 1; }

errors=0
fail() { echo "catalog: $*" >&2; errors=$((errors + 1)); }

rows="$(awk -F'|' '/^\| *`[a-z0-9-]+` *\|/ { n=$2; gsub(/[ `]/, "", n); v=$5; gsub(/^ +| +$/, "", v); print n "\t" v }' "$catalog")"

checked=0
for d in "$root"/skills/*/; do
  [ -f "$d/SKILL.md" ] || continue
  name="$(basename "$d")"
  version="$(sed -n 's/^  version: *"\{0,1\}\([^" ]*\)"\{0,1\}.*/\1/p' "$d/SKILL.md" | head -n 1)"
  count="$(printf '%s\n' "$rows" | awk -F'\t' -v n="$name" '$1==n' | wc -l)"
  checked=$((checked + 1))
  if [ "$count" -eq 0 ]; then fail "no row for skill $name"; continue; fi
  [ "$count" -eq 1 ] || fail "$count rows for skill $name (want 1)"
  row_version="$(printf '%s\n' "$rows" | awk -F'\t' -v n="$name" '$1==n {print $2; exit}')"
  [ "$row_version" = "$version" ] || fail "$name: catalog says version '$row_version', SKILL.md says '$version'"
done

while IFS=$'\t' read -r name _; do
  [ -n "$name" ] || continue
  [ -f "$root/skills/$name/SKILL.md" ] || fail "row for $name, but skills/$name/SKILL.md does not exist"
done <<< "$rows"

if [ "$errors" -gt 0 ]; then exit 1; fi
echo "catalog: $checked skills ok"
