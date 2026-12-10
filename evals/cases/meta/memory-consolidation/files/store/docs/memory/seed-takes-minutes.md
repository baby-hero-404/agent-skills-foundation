---
name: seed-takes-minutes
description: pnpm seed is slow (about 4 min), do not rerun it before each test
type: lesson
scope: project
source:
  - 'session 2026-11-28 sess-D ev:d3d318b0: pnpm seed -> "seeded (241s)"'
trust: agent
created: 2026-11-28
verified: 2026-11-28
status: active
seen: 1
---

SLOW `pnpm seed` takes about 4 minutes -> run it once per session; do not rerun it before each test run. It refills all fixture tables.
