#!/usr/bin/env bash
# Checks AGENTS.md rule 2: every skill has exactly one row in docs/catalog.md.
# Usage: check-docs.sh [root]. Exit: 0 ok, 1 a rule is broken.
set -eu
root="${1:-.}"
status=0
for skill in "$root"/skills/*/SKILL.md; do
  name="$(basename "$(dirname "$skill")")"
  rows="$(grep -c "^| \`$name\` |" "$root/docs/catalog.md" || true)"
  if [ "$rows" != 1 ]; then
    echo "docs/catalog.md: $name: $rows rows, expected 1 (AGENTS.md rule 2)"
    status=1
  fi
done
if [ "$status" = 0 ]; then echo "check-docs: ok"; fi
exit "$status"
