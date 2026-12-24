# Evaluation: <skill-name>

- **Date:** <YYYY-MM-DDTHH:MM:SSZ>
- **Skill:** `<namespace>/<skill-name>`, version `<metadata.version>`, commit `<short hash>`, uncommitted changes: <yes | no>
- **Cases:** commit `<cases commit>`, tree `<cases tree id or "uncommitted">`
- **Harness:** commit `<short hash of scripts/skill-evaluation/>`
- **Agent:** <agent and model, or "not available">
- **Mode:** <full | quick: failures only | quick: with skill only>. For a quick report: `quick: failures only; previous report <path> (commit <sha>); not run: <N>, ...` (numbers only, or `none`), and the same form for `quick: with skill only`. Affected cases and regrade use one form each: `quick: affected cases against <report> (skill commit <sha>); reasons: case-<N> <reason>[ safety], ...; not run: <N>, ...` or `quick: regrade against <report> (skill commit <sha>); regraded: <case-<N> <with | without>, ... | none>; not run: <N>, ...`.
- **Verdict:** <exact output of `scripts/verdict.sh` for the completed plan>
- **Confidence:** <full | limited>. <Reason, if limited.>

## Summary

| Case | Type | With skill | Without skill |
| --- | --- | --- | --- |
| 1. <name> | should trigger | <pass | fail> (<passed>/<total>), with repeats <pass | fail> (<passed>/<runs> runs), or blocked | <pass | fail> (<passed>/<total>), with repeats <pass | fail> (<passed>/<runs> runs), or blocked, with ` (reused)` or ` (regraded)` after it in quick mode |
| 2. <name> | should not trigger | <pass | fail>, or blocked | not run |

## Case <N>: <name>

### With skill: <pass | fail>

<!-- Evidence, for a pass and for a fail alike: about what the run said, "its own words, quoted"; about a file, its path and
     the relevant content; about a command, the command and its real output. A summary of what the run said is not evidence.
     Quotation marks are only for exact text of this run's kept files, not its prompt: report-check looks it up there. Commands, and strings
     that must be absent, go in backticks. A repeat has its own section: "### With skill: pass · r2". -->
- [x] <criterion>
  Evidence: <quote, file and content, or command and output that shows it holds>
- [ ] <criterion>
  Evidence: <quote, file and content, or command and output that shows what was there instead>

### Without skill: <pass | fail | not run>

- <same criteria and evidence>

## Diagnostics

These explain the result. They do not change the verdict.

Paste the table that `scripts/isolate.sh diagnostics <plan> <evidence folder>` prints (one row per plan row, blocked, reused and regraded arms labelled; a regraded run has Tokens `not available`), then replace only the `<…>` placeholders it left. Run and Questions cells come from the plan, Skill loaded and Tokens from the kept traces; do not retype them.

| Run | Skill loaded | Tokens | Questions | Step-ins |
| --- | --- | --- | --- | --- |
| Case 1, with skill | <yes: evidence, no, or not measurable> | <number or not available> | none | <none or "Continue." after what the run said> |
| Case 1, without skill | no | <number or not available> | "<question>" — run ended | none |

### With skill versus without

<the table printed by `scripts/compare.sh <this report>`, pasted unchanged, or "not available" if the script could not run>

- **Gain:** <criteria passed with minus without, in percentage points, over the paired cases>
- **Cost:** <token overhead of the with-skill arm, or "not available">
- **Reading:** <one line: worth its cost, or not; name any case where the skill cost more and gained nothing>

- **Blocked runs:** <each run blocked by its setup, with the reason and what to fix before the re-run, or "none">
- **Global instructions loaded by the agent:** <files, "none", or "not known">
- **Evidence kept:** <the folder under the `runs dir` that `isolate.sh keep` filled, or "not kept" (limited confidence)>


## Notes on the criteria

- **Passed with and without the skill:** <criteria that may be too weak, or "none">
- **Not checked by any criterion:** <important outcomes, or "none">
- **No difference observed:** <only if the without-skill run also passed every criterion: suggest tightening the criteria or reconsidering the skill>

## Next steps

- <For a FAIL, one line per failed criterion: the criterion, then the cause, quoted with file and line from the evaluated skill ("`<path>:<line>`: "<quoted line>""), or the missing step, or "the criterion may be wrong: <why>".>
