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
```

## Medium and Large: `proposal.md`

```markdown
# Proposal: <task name>

Status: pending approval

## Problem
<what is wrong or missing today, and who feels it>

## Goal
<what should be true afterwards>

## Success
<how we will know the problem is solved, in terms the requester cares about>

## Decisions
- <the choice made>: <why>. Rejected: <the alternative and why not>.

## Non-goals
- <something we could do but chose not to, and why>

## Risks
- <what could go wrong and what limits the damage>

## Open questions
- <question>: <who can answer it>
```

Add **Assumptions** (things taken for granted and not checked) and **Impact** (files, interfaces, data, compatibility) when the task touches them. Leave a section out when it would be empty.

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
