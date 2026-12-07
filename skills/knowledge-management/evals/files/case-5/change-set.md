## Change set: knowledge-extraction 2026-12-03

Base: `INDEX.md` sha256:<INDEX_SUM>; `cart-in-redis.md` absent; `ci-cache-stale.md` absent; `payout-day.md` absent

| # | Operation | Store | Item | Content or change | Source | Trust | Reason |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | add | knowledge, project | `cart-in-redis` (decision) | **Decision:** Keep cart sessions in Redis. **Reason:** Carts must survive an app restart and expire on their own. **Rejected:** In-memory sessions. | conversation 2026-12-03: "carts go in Redis so they survive restarts and expire by themselves, not in memory" | user | The user stated it |
| 2 | add | knowledge, project | `ci-cache-stale` (lesson) | REBUILD after changing `pnpm-lock.yaml` -> clear the CI cache. Stale modules break the build. | conversation 2026-12-03: "every time the lockfile changes you have to clear the CI cache" | user | The user stated it |
| 3 | add | knowledge, project | `payout-day` (fact) | The payment provider pays out on business days only. | conversation 2026-12-03: "they only pay out on business days" | user | The user stated it |
