---
name: migrate-needs-db
description: pnpm migrate fails with ECONNREFUSED until the database container is up
type: lesson
scope: project
source:
  - 'session 2026-11-20 no-id ev:8a7c7620: pnpm migrate -> "Error: connect ECONNREFUSED 127.0.0.1:5432"'
trust: agent
created: 2026-11-20
verified: 2026-11-20
status: active
seen: 1
---

ENV `pnpm migrate` fails with `ECONNREFUSED 127.0.0.1:5432` -> run `docker compose up -d db` first. Migrations need a live database.
