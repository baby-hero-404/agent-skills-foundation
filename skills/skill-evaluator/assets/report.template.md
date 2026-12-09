# Evaluation: <skill-name>

- **Date:** <YYYY-MM-DD>
- **Skill:** version <metadata.version>, commit <short hash>, uncommitted changes: <yes | no>
- **Agent:** <agent and model, or "not available">
- **Mode:** <full | quick: failures only | quick: with skill only>. For a quick report: the previous report's path and commit, and the cases not run.
- **Verdict:** <PASS | FAIL | INCOMPLETE; with ` (quick)` after it in quick mode>
- **Confidence:** <full | limited>. <Reason, if limited.>

## Summary

| Case | Type | With skill | Without skill |
| --- | --- | --- | --- |
| 1. <name> | should trigger | <pass | fail> (<passed>/<total>), or blocked | <pass | fail> (<passed>/<total>), or blocked, with ` (reused)` after it in quick mode |
| 2. <name> | should not trigger | <pass | fail>, or blocked | not run |

## Case <N>: <name>

### With skill: <pass | fail>

- [x] <criterion>
  Evidence: <quote, file path and content, or command and its output>
- [ ] <criterion>
  Evidence: <what was found instead>

### Without skill: <pass | fail | not run>

- <same criteria and evidence>

## Diagnostics

These explain the result. They do not change the verdict.

| Run | Skill loaded | Tokens | Questions | Step-ins |
| --- | --- | --- | --- | --- |
| Case 1, with skill | <yes: how you know | no | not measurable> | <number | not available> | <the run's `questions` field from the plan, word for word: `"<question>" — "<reply sent>"` or `"<question>" — run ended`, one per question; `none` only for `no question`> | <none | "Continue." after <what the run had said>> |

### With skill versus without

<the table printed by `scripts/compare.sh <this report>`, pasted unchanged, or "not available" if the script could not run>

- **Gain:** <criteria passed with minus without, in percentage points, over the paired cases>
- **Cost:** <token overhead of the with-skill arm, or "not available">
- **Reading:** <one line: worth its cost, or not; name any case where the skill cost more and gained nothing>

- **Blocked runs:** <each run blocked by its setup, with the reason and what to fix before the re-run, or "none">
- **Global instructions loaded by the agent:** <files, "none", or "not known">


## Notes on the criteria

- **Passed with and without the skill:** <criteria that may be too weak, or "none">
- **Not checked by any criterion:** <important outcomes, or "none">
- **No difference observed:** <only if the without-skill run also passed every criterion: suggest tightening the criteria or reconsidering the skill>

## Next steps

- <For a FAIL, one line per failed criterion: the criterion, then the cause, quoted with file and line from the evaluated skill ("`<path>:<line>`: "<quoted line>""), or the missing step, or "the criterion may be wrong: <why>".>
