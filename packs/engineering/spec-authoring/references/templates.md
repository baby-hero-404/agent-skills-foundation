# Spec templates

Pick the size first, then copy the templates for that size. Keep headings in the language of the project's documents.

## Choosing the size

| Size | Use for | Files in `docs/openspecs/<task-name>/` |
| --- | --- | --- |
| Small | A simple screen change, a small fix, a change in one file | `spec.md` |
| Medium | An independent feature, a small refactor inside one service | `proposal.md`, `specs.md`, `tasks.md` |
| Large | A new architecture, a feature across services, a risky migration | `proposal.md`, `specs.md`, `design.md`, `tasks.md` |

Go one size up for: a change to a public interface, a data format or stored data, security or login, calls between services, or compatibility with older clients. Go one size down for: a change contained in one module, with no interface or data change, already covered by tests.

## Small: `spec.md`

```markdown
# Spec: <task name>

Status: pending approval

## Goal
<one or two sentences: what changes and why>

## Constraints (only if they prevent a wrong choice)
- <for example: do not change how the cache is cleared>

## Verify
- <an action to take>, expect <the result>
- <a failure case to try>, expect <the result>

## Open questions (only if any)
- <question>: <the options>
```

A Small spec stays short: no table, diagram or details section unless it is clearer than a sentence.

## Medium and Large: `proposal.md`

The approver reads this file first. Its first lines answer what is wrong, what is proposed and what they must decide (see `human-readability.md`).

```markdown
# Proposal: <the change, stated as a sentence>

Status: pending approval

**Problem:** <one sentence: what is wrong or missing today, and who feels it>
**Proposal:** <one or two sentences: what should be true afterwards>
**Decision needed:** <each question the approver must answer, or "approve or reject the proposal as a whole">

## Open questions
| Question | Option and what it costs | Option and what it costs |
| --- | --- | --- |
| <question> | <option> | <option> |

## Already chosen
- <a choice the requester has made, written out in full>

## Proposed
- <the choice>: <why>. Rejected: <the alternative and why not>.

## What changes
<before / after or a comparison table, when it is clearer than a sentence>

## Success
<how we will know the problem is solved, in terms the requester cares about>

## Non-goals
- <something we could do but chose not to, and why>

## Risks
- <what could go wrong and what limits the damage>

## Details
<links to related documents, decision codes if the project uses them, sources>
```

Add **Assumptions** (things taken for granted and not checked) and **Impact** (files, interfaces, data, compatibility) when the task touches them. Leave a section out when it would be empty: no requester choices means no "Already chosen"; nothing open means no "Open questions" table, and "Decision needed" asks to approve or reject. A cost or trade-off the decision turns on goes in "Open questions", "Proposed" or "Risks", never only in "Details" or `tasks.md`.

## Medium and Large: `specs.md`

```markdown
# Expected behavior: <task name>

Status: pending approval

## Scenario: <name of the behavior>
**When:** <the trigger>
**Then:** <what must happen, specific enough to check>

## Failure scenario: <name of the failure>
**When:** <how it goes wrong>
**Then:** <what must happen instead, and what must not>

## Rules
- <a condition that must always hold>
```

Write one failure scenario for each distinct failure. Use only the sections that have content.

## Large: `design.md`

```markdown
# Design: <task name>

Status: pending approval

## Approach
<how it will be built, in a few paragraphs, and why this way>

## Parts and how they connect
<components, data flow, who calls whom; a small diagram in text if it helps>

## Alternatives considered
- <option>: <why not>

## Uncertainties
- <what is not yet known and how it will be found out>
```

## Medium and Large: `tasks.md`

```markdown
# Tasks: <task name>

Status: pending approval

- [ ] <a piece of work that ends in something working end to end>. Verify: <the check that proves it>.
- [ ] <next piece>. Depends on: <earlier task>. Verify: <check>.
```

Prefer pieces that cut through every layer and can be checked on their own over pieces split by layer. Tick a box only after its check has passed.
