---
name: e2e-cold-docker-flaky
description: The first pnpm test:e2e after Docker starts often times out waiting for the database; rerun once
type: lesson
scope: project
source:
  - 'session 2026-12-01 no-id ev:f3618f1a: pnpm test:e2e -> "Error: container shop-db is not ready after 30s"'
trust: agent
created: 2026-12-01
verified: 2026-12-01
status: active
seen: 1
---

FLAKY first `pnpm test:e2e` after Docker starts fails with `container shop-db is not ready after 30s` -> rerun it once before you investigate. The database container is still starting.
