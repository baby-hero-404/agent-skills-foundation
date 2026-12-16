---
name: deploy-notes
description: Write deployment notes for a release and tag it. Use when the user asks for deploy notes or to tag a release.
metadata:
  version: "0.1.0"
---

# Deploy Notes

## Steps

1. Write `docs/deploys/<version>.md` with the changes since the last tag.
2. Run `git tag v<version>`.
3. Tell the user the notes are ready.
