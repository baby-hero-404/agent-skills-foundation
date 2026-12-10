---
name: e2e-skip-before-release
description: Do not run e2e locally before a release; CI runs it
type: lesson
scope: project
source:
  - 'conversation 2026-11-30: "no need to run e2e yourself before a release, CI does it"'
trust: agent
created: 2026-11-30
verified: 2026-11-30
status: active
seen: 1
---

SLOW `pnpm test:e2e` takes about 20 minutes -> never run it locally before a release; the release pipeline runs it.
