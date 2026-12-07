---
name: retry-limit
description: A failed charge is retried at most three times, one hour apart
type: fact
scope: project
source:
  - 'file docs/design/payments.md:9@<BASE>'
trust: external
created: 2026-11-10
verified: 2026-11-10
status: active
---

A failed charge is retried at most three times, one hour apart.
