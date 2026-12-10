---
name: handlers-no-db
description: Handlers in src/shop/ never import the database module directly
type: decision
scope: project
source:
  - 'conversation 2026-12-07: "handlers should never import the db module, go through a service"'
trust: user
created: 2026-12-07
verified: 2026-12-07
status: active
---

**Decision:** Modules in `src/shop/` do not import `shop.db`; they call a service.
**Reason:** Keeps handlers testable without a database.
**Rejected:** Direct imports.
