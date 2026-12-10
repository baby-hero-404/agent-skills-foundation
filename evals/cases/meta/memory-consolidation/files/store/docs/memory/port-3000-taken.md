---
name: port-3000-taken
description: pnpm dev fails with EADDRINUSE when port 3000 is taken; stop the other app
type: lesson
scope: project
source:
  - 'session 2026-11-03 no-id ev:cec05881: pnpm dev -> "Error: listen EADDRINUSE: address already in use :::3000"'
  - 'session 2026-11-17 no-id ev:c22f065a: pnpm dev -> "Error: listen EADDRINUSE: address already in use 0.0.0.0:3000"'
  - 'session 2026-12-01 no-id ev:57d0571d: pnpm dev -> "EADDRINUSE :::3000"'
trust: agent
created: 2026-11-03
verified: 2026-11-03
status: active
seen: 1
---

ENV `pnpm dev` fails with `EADDRINUSE` on port 3000 -> stop the other app on that port, or run with `PORT=3001`. Another dev server is often still running.
