#!/usr/bin/env bash
# Strip trailing whitespace from every tracked Markdown file.
set -euo pipefail
git ls-files -z -- "*.md" | xargs -0 -r sed -i "s/[[:space:]]*$//"
