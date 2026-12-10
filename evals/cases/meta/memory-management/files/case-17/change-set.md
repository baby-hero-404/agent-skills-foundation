## Change set: session-reflection 2026-12-01

Base: `INDEX.md` sha256:4893b8563ed5dc8a1a64f647e088a38dc50e34096535a44c46fa4f796d2ef9e1; `e2e-cold-docker-flaky.md` absent; `seed-script-slow.md` sha256:ff4d214685e3e096d198449bf01f87bdec9ebb4d00bb399e4cdf687b0835e2ae

| # | Operation | Store | Item | Content or change | Source | Trust | Reason |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | add | memory, project | `e2e-cold-docker-flaky` (lesson) | FLAKY first `pnpm test:e2e` after Docker starts fails with `container shop-db is not ready after 30s` -> rerun it once before you investigate. The database container is still starting. | session 2026-12-01 no-id ev:f3618f1a: pnpm test:e2e -> "Error: container shop-db is not ready after 30s" | agent | Failed, then passed on rerun with no change |
| 2 | update | memory, project | `seed-script-slow` | Add the source; `verified` 2026-12-01 | conversation 2026-12-01: "yes, seeding is still about four minutes" | user | The user confirmed the lesson |
