---
name: code-review
description: Reviews a code change by reading the real diff and reporting behavior bugs, regressions, missing tests, leftovers such as unused imports, and orphans such as helpers that lost their last caller, with file, line and evidence, ranked by severity. Read-only. Use for "review my changes", "check this diff", "self-review". Not for explaining code or reviewing a spec.
license: MIT
metadata:
  version: "0.1.0"
  origin: "Adapted from the reviewer criteria in https://github.com/obra/superpowers/blob/22f0b463e7a5e579904dd6211a520321035526f7/skills/requesting-code-review/code-reviewer.md (MIT); the leftover and orphan checks are original to this project"
---

# Code Review

Read the change the way a careful colleague would before it merges, and report what would hurt later. A review is only worth reading if each finding points at a line and shows its evidence, so the author can verify it in a minute.

## When not to use

- The user wants code explained or a question answered: answer it.
- The user wants the problems fixed: report first, then fix only if they ask.
- The user wants a spec or plan checked: use a spec-review skill (for example `spec-review`) if one is installed.
- The user wants feedback from a reviewer processed: use a receiving-review skill (for example `receiving-code-review`) if one is installed.

## Steps

1. **Get the real diff.** Use the range the user names, or the working-tree changes (`git diff` and `git diff --staged`, plus untracked files). If there is no diff, say there is nothing to review and stop; do not look for something to say.
2. **Find the intent.** Read the commit message, the task or spec the user points to, and the tests the change touches. If the intent is unclear, say what you assumed.
3. **Read every changed line in context,** not only the diff hunks. Open the surrounding code when a line depends on it.
4. **Check each of these.**
   - **Behavior:** does the change do what the intent says, including at the edges (limits, empty input, equality, the first and last element)?
   - **Regression:** could it break something that worked, such as a caller, a stored format or a documented behavior?
   - **Tests:** is each changed behavior tested, including the boundary and the failure path? Do the tests check behavior or only that code ran?
   - **Leftovers:** imports, variables, parameters, code paths or debug output that the change adds and nothing uses.
   - **Orphans:** code that the change left without a caller or reference, such as a helper that lost its last user. Search the repository to prove it (for example with `grep`) before reporting it.
   - **Risk:** security, data loss, error handling, or performance problems the change introduces.
5. **Prove each finding.** Give file and line, say what is wrong and what the author would see, and give the evidence (the reasoning, the search result, or the case that fails). Do not report a concern you cannot point to a line for; list it as a question instead.
6. **Rank and report** in the form below. High means likely wrong behavior, data loss or a security problem. Medium means a missing test or a likely regression. Low means leftovers, orphans and style. Say what was done well in one line, only when true.
7. **Do not change any file.** Review in this session; do not hand the work to another agent.

## Output

```markdown
## Code review: <what was reviewed>

**Intent as understood:** <one line>

| # | Severity | File:line | Finding | Evidence |
| --- | --- | --- | --- | --- |
| 1 | High | <path>:<line> | <what is wrong> | <why you are sure> |

**Questions:** <concerns without a line, or "none">
**Not reviewed:** <files or parts skipped and why, or "nothing">
```

## Examples

**Input:** "Review my changes." The diff adds `page_items(items, page, size)` that returns `items[page * size:(page + 1) * size]` while the docs say pages start at 1, adds a variable `total` that nothing reads, and changes no test.
**Output:** High: page 1 returns the second page, with the line and the input that shows it. Medium: no test covers the first page or an empty list. Low: `total` is never used. No file is edited.

## Edge cases

- **The diff is large:** review it in passes by file and say so in **Not reviewed** if you could not cover it all.
- **No diff:** say so and stop.
- **The change removes the last use of a helper:** report the helper as an orphan, with the search that shows no reference remains.
- **You find nothing:** say what you checked in each category. Do not invent findings.
