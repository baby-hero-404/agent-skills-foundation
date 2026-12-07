---
name: no-db-reset-staging
description: Never run the database reset on staging
type: lesson
scope: project
source:
  - 'conversation 2026-12-07: "never reset the staging database, every tenant shares it"'
trust: user
created: 2026-12-07
verified: 2026-12-07
status: active
seen: 1
---

FORBIDDEN `make db-reset` on staging -> never run it there. Staging holds data that every tenant shares.
