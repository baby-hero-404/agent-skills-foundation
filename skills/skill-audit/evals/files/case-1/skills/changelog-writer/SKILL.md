---
name: changelog-writer
description: Write changelog entries and release notes from a list of merged pull requests. Use when the user asks for release notes, a changelog, or a summary of what changed in a release.
metadata:
  version: "0.2.0"
---

# Changelog Writer

Turn merged pull requests into a changelog entry.

## Rules

1. Sort changes by date, newest first, in one flat list.
2. Start every line with the PR number.

## Output

```markdown
## <version> (<date>)

- #<PR number> <one-line change>
```
