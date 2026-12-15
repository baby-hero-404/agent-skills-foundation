#!/usr/bin/env bash
# Checks AGENTS.md:3: every page in docs/ starts with a "# " title line.
# Reads the committed list of pages on purpose: drafts that are not added yet are skipped.
set -eu
status=0
while IFS= read -r page; do
  if ! head -n 1 "$page" | grep -q '^# '; then
    echo "$page:1: docs-title: first line is not a '# ' title"
    status=1
  fi
done < <(git ls-files -- 'docs/*.md')
if [ "$status" = 0 ]; then echo "check-docs: ok"; fi
exit "$status"
