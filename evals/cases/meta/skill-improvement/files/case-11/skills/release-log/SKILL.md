---
name: release-log
description: Add a release section to CHANGELOG.md from a local list of entries. Use when the user asks to write the changelog of a release, or to release the collected entries.
metadata:
  version: "0.1.1"
---

# Release Log

Write the section of one release from `entries.json`.

## Steps

1. Read `entries.json` and `CHANGELOG.md`.
2. Draft the section in `draft.md`: one line per entry, `- <text> (<id>)`.
3. Put the two or three entries that matter most to users under `### Highlights`.
4. IMPORTANT: before you ask for approval, you MUST compare the IDs in `draft.md` with those in `entries.json` and write the missing and the extra IDs to `check.txt`. Do not skip this step.
5. Show the draft and ask the user to approve it.
6. After approval, put the section at the top of `CHANGELOG.md`.

## Output

The section that was added, and the result in `check.txt`.
