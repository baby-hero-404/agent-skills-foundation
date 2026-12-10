---
name: e2e-before-release
description: Run the full e2e suite before every release
type: lesson
scope: project
source:
  - 'conversation 2026-11-12: "always run the whole e2e suite before we cut a release"'
trust: user
created: 2026-11-12
verified: 2026-11-12
status: active
seen: 1
---

WORKFLOW before cutting a release -> run the full `pnpm test:e2e` suite locally. Releases have broken checkout twice.
