---
name: db-choice-postgres
description: The order service uses Postgres because it needs transactions
type: decision
scope: project
source:
  - 'conversation 2026-12-07: "we picked Postgres over MongoDB because orders need transactions"'
trust: user
created: 2026-12-07
verified: 2026-12-07
status: active
---

**Decision:** Use Postgres for the order service. Do not use MongoDB for new services.
**Reason:** Orders need multi-row transactions.
**Rejected:** MongoDB.
