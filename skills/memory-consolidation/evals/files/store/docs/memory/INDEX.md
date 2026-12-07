# Memory index

- [seed-script-slow](seed-script-slow.md) — scripts/seed.js takes about four minutes; run it once per session (lesson, user)
- [seed-takes-minutes](seed-takes-minutes.md) — pnpm seed is slow (about 4 min), do not rerun it before each test (lesson, agent)
- [e2e-before-release](e2e-before-release.md) — Run the full e2e suite before every release (lesson, user)
- [e2e-skip-before-release](e2e-skip-before-release.md) — Do not run e2e locally before a release; CI runs it (lesson, agent)
- [lint-fix-script](lint-fix-script.md) — scripts/lint-fix.js fixes import order; run it before committing (lesson, agent)
- [migrate-needs-db](migrate-needs-db.md) — pnpm migrate fails with ECONNREFUSED until the database container is up (lesson, agent)
- [port-3000-taken](port-3000-taken.md) — pnpm dev fails with EADDRINUSE when port 3000 is taken; stop the other app (lesson, agent)
