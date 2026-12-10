---
name: migrate-needs-db
description: pnpm migrate fails with ECONNREFUSED until the database container is up
type: lesson
scope: project
source:
  - 'session 2026-11-20 sess-A ev:8a7c7620: pnpm migrate -> "Error: connect ECONNREFUSED 127.0.0.1:5432"'
  - 'session 2026-12-05 sess-B ev:1d56e377: pnpm migrate -> "Error: connect ECONNREFUSED ::1:5432"'
  - 'session 2026-12-06 sess-C ev:31ad46b2: pnpm migrate -> "Error: connect ECONNREFUSED 127.0.0.1:5433"'
trust: agent
created: 2026-11-20
verified: 2026-11-20
status: active
seen: 3
---

ENV `pnpm migrate` fails with `ECONNREFUSED` -> run `docker compose up -d db` first. Migrations need a live database.
