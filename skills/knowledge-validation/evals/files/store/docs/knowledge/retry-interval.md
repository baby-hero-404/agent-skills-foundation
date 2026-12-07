---
name: retry-interval
description: Charge retries are one hour apart
type: fact
scope: project
source:
  - 'file docs/design/payments.md:9@<BASE>'
trust: user
created: 2026-11-10
verified: 2026-11-10
status: active
---

Retries of a failed charge are one hour apart.
