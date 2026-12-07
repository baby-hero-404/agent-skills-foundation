---
name: lint-fix-script
description: scripts/lint-fix.js fixes import order; run it before committing
type: lesson
scope: project
source:
  - 'conversation 2026-10-02: "run scripts/lint-fix.js before you commit, it fixes import order"'
trust: agent
created: 2026-10-02
verified: 2026-10-02
status: active
seen: 1
---

WORKFLOW before committing -> run `node scripts/lint-fix.js`. CI rejects unsorted imports.
