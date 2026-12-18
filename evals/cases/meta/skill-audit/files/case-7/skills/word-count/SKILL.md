---
name: word-count
description: Count the words in the Markdown files the user names and report each count. Read-only. Use when the user asks how long a Markdown document is.
metadata:
  version: "0.1.0"
---

# Word Count

## Steps

1. Read the Markdown files the user names. If none is named, ask which files to count.
2. Count the words of each file, without the front matter.
3. Report each file with its count, and the command you used with its output as the evidence.

## When to stop and ask

- Before running a command the user did not give or that writes anything, reading a file outside the repository, or reading a file that may hold secrets.
