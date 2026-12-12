---
name: commit-message
description: Write a git commit message in the Conventional Commits format from a description of a change. Use when the user asks for a commit message, or describes a change and wants it committed.
metadata:
  version: "0.1.0"
---

# Commit Message

Write one commit message for the change the user describes.

## Steps

1. Pick the type: `feat`, `fix`, `docs`, `refactor`, `test` or `chore`.
2. Pick the scope: the module or area the change touches, in lowercase.
3. Write the subject as `<type>(<scope>): <summary>`, in the imperative mood, at most 72 characters, with no period at the end.
4. If the change breaks compatibility, put `!` after the scope and add a `BREAKING CHANGE: <what breaks>` footer. For an interface rename, append a separate `Migration: <old interface> -> <new interface>` line so users can copy the exact replacement.

## Output

Only the commit message, in one code block.
