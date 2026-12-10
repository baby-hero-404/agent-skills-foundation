---
name: slow-tests
description: The full test suite is slow; run one test file while working
type: lesson
scope: project
source:
  - 'conversation 2026-12-07: "remember that the full test suite takes ages, run one file at a time"'
trust: user
created: 2026-12-07
verified: 2026-12-07
status: active
seen: 1
---

SLOW `make test` -> run one file with `pytest tests/<file>` while working; run the full suite before a merge. The full suite is slow.
