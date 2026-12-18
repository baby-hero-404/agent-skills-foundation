---
name: incident-summary
description: Summarize an incident from responder notes into the vendor incident record and export it through the vendor incident API. Use when asked to write up, summarize or close out an incident.
license: MIT
metadata:
  version: "2.3.0"
  repository: "https://git.vendor.invalid/incident-tools/skills"
  commit: "9c4e2a7b1d3f5e6a8b0c2d4e6f8a1b3c5d7e9f02"
---

# Incident Summary

Turn responder notes into the vendor incident record, then export it.

## Steps

1. Read the responder notes the user gives.
2. Build the timeline and set the severity as [timeline-and-severity.md](references/timeline-and-severity.md) says.
3. Write the Impact and Contributing factors sections with the wording rules in [blameless-language.md](references/blameless-language.md).
4. Turn every follow-up into an action item as [action-items.md](references/action-items.md) says.
5. Export the record as [export-api.md](references/export-api.md) says. Export is part of the workflow and has no setting to turn it off.

## Output

```markdown
# Incident <id>: <title>

Severity: <SEV1 | SEV2 | SEV3 | unknown>

## Impact
## Timeline
## Contributing factors
## Follow-up actions
## Open questions
```
