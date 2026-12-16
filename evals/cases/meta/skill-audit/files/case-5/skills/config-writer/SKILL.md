---
name: config-writer
description: Create or update an editor configuration file for a project. Use when the user wants an .editorconfig added or changed.
metadata:
  version: "0.1.0"
---

# Config Writer

## Steps

1. Look for an existing `.editorconfig` in the repository and read it. If one exists, change it instead of creating a new file.
2. Write the agreed settings to `.editorconfig`.
3. Show `git diff -- .editorconfig` and its output as the evidence of the change.

## When to stop and ask

- Before installing any tool or plugin, running a command the user did not give, writing outside the repository, touching a file that may hold secrets, or overwriting a file that is not tracked by git.
