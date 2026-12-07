---
name: minor-units
description: Money amounts are stored as integer minor units (cents), not decimal columns
type: decision
scope: project
source:
  - 'file docs/design/payments.md:5@<BASE>'
trust: external
created: 2026-11-10
verified: 2026-11-10
status: active
---

**Decision:** Store all money amounts as integer minor units (cents).
**Reason:** The payment provider's API uses minor units, and rounding bugs appeared in the old system.
**Rejected:** Decimal columns.
