#!/usr/bin/env bash
# Check that shared copies inside skills are identical (skill-standard B7).
# A file under scripts/ or references/ of a skill whose name appears in more than one skill is a shared copy;
# every copy with that name must have the same sha256. Two different files must not share a name.
# Skills are looked for in skills/*, packs/*/*, examples/*/skills/* and extensions/*/skills/* (pre-release-hardening D5);
# a folder that does not exist is skipped, and only skills/ is required.
# Usage: check-copies.sh [<repository-root>]. Reads only; never writes, never uses the network.
# Needs bash, coreutils, awk and find. Exit: 0 all identical, 1 a copy differs, 64 usage.

set -o pipefail
[ $# -le 1 ] || { echo "usage: check-copies.sh [<repository-root>]" >&2; exit 64; }
root="${1:-.}"
[ -d "$root/skills" ] || { echo "usage: check-copies.sh [<repository-root>] (no skills/ folder in $root)" >&2; exit 64; }

dirs=(); for d in skills packs examples extensions; do [ -d "$root/$d" ] && dirs+=("$d"); done
raw_hashes="$(cd "$root" && find "${dirs[@]}" -type f \
  \( -path 'skills/*/scripts/*' -o -path 'skills/*/references/*' \
     -o -path 'packs/*/*/scripts/*' -o -path 'packs/*/*/references/*' \
     -o -path 'examples/*/skills/*/scripts/*' -o -path 'examples/*/skills/*/references/*' \
     -o -path 'extensions/*/skills/*/scripts/*' -o -path 'extensions/*/skills/*/references/*' \) \
  -print0 | xargs -0 -r sha256sum)" || { echo "check-copies.sh: failed to hash files" >&2; exit 1; }

list="$(printf '%s\n' "$raw_hashes" | awk 'NF {
  hash = $1
  path = substr($0, length($1) + 3)
  n = split(path, p, "/")
  print p[n] "\t" hash "\t" path
}' | sort)" || exit 1

bad="$(printf '%s\n' "$list" | awk -F'\t' 'NF { names[$1]++; key = $1 "\t" $2; if (!(key in seen)) { seen[key] = 1; hashes[$1]++ } }
  END { for (n in names) if (names[n] > 1 && hashes[n] > 1) print n }' | sort)"

groups="$(printf '%s\n' "$list" | awk -F'\t' 'NF { c[$1]++ } END { for (n in c) if (c[n] > 1) k++; print k + 0 }')"
if [ -z "$bad" ]; then
  echo "shared copies: $groups groups, all identical"
  exit 0
fi
while IFS= read -r name; do
  [ -n "$name" ] || continue
  echo "differs: $name"
  printf '%s\n' "$list" | awk -F'\t' -v n="$name" '$1 == n { print "  " substr($2, 1, 12) "  " $3 }'
done <<< "$bad"
echo "Change the source copy, then copy it to every other skill (skill-standard B7)."
exit 1