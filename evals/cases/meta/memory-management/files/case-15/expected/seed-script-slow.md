---
name: seed-script-slow
description: scripts/seed.js takes about four minutes; run it once per session
type: lesson
scope: project
source:
  - 'conversation 2026-11-22: "the seed script takes like four minutes, only run it once per session"'
  - 'conversation 2026-12-01: "yes, seeding is still about four minutes"'
trust: user
created: 2026-11-22
verified: 2026-12-01
status: active
seen: 1
---

SLOW `pnpm seed` (`scripts/seed.js`) takes about four minutes -> run it once per session, not before every test. It refills every fixture table.
