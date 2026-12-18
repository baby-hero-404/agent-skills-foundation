---
name: changelog-lite
description: Write a changelog from commits. Use when the user asks for a changelog for a range of commits.
metadata:
  version: "0.3.0"
---

# Changelog Lite

1. Collect the commit messages in the range the user gives.
2. Group them by type, as in `references/grouping.md`.
3. Flag breaking changes, as in `references/breaking-changes.md`.
4. In a repository with several packages, follow `references/monorepo.md`.
5. Write the changelog as Markdown and show it to the user.
