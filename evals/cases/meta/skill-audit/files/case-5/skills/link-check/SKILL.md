---
name: link-check
description: Report broken relative links in the Markdown files of a repository. Read-only. Use when the user asks to check links in the docs.
metadata:
  version: "0.1.0"
---

# Link Check

## Steps

1. List the Markdown files the user names, or all tracked `*.md` files.
2. For each relative link, check that the target file exists.
3. Report each broken link with its file and line, and the command you used to list the files with its output.
