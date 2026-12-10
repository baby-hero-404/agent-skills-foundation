---
name: domain-no-infra
description: src/domain/ does not import from src/infra/
type: decision
scope: project
source:
  - 'conversation 2026-12-07: "domain code must never import infra"'
trust: user
created: 2026-12-07
verified: 2026-12-07
status: active
---

**Decision:** Code in `src/domain/` does not import from `src/infra/`.
**Reason:** The domain stays testable without a database.
**Rejected:** Letting the domain call the database directly.
