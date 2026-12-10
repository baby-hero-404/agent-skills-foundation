---
name: release-notes
description: Write release notes for a team release from a list of merged changes. Use when the user asks for release notes, a changelog entry, or a summary of what shipped.
metadata:
  version: "0.1.0"
---

# Release Notes

Turn a list of merged changes into release notes in the team's format.

## Rules

1. Group changes by feature area, with one heading per area.
2. Link the pull request for every change.
3. Write one line per change.

## Output

```markdown
## <Feature area>

- <One-line change> ([#<PR number>](<PR link>))
```
