# Reply forms

The four forms of a skill-improvement reply. `scripts/reply-check.sh --draft <kind>` prints one from this file, and `scripts/reply-check.sh <kind>` checks it when it is filled in. Change a form here and nowhere else.

## Without the scripts

For when the user rules out every command, or a script is missing or fails.

**Read first** what `improve-start.sh` would have listed. A listing of the skill's folder does not show most of it:

- the skill's `SKILL.md`, the source that the user names, and every file that these link to
- the test cases: a `cases.md`, or the project's own test file, in a folder with the skill's name anywhere in the repository, usually far from the skill itself. Open it: the line “Test cases” of the form quotes every criterion of the case in question and says what they let pass
- the reports: files in a `reports` folder with the skill's name

Write “not available” only for what you looked for by the skill's name in the whole repository.

**Then** copy the form from here, fill it in by hand and add one line at its end: “Form not checked by `reply-check.sh`: <why>”. The proposed change stays in the form, but do not ask for its approval: the question is “none, because this form was not checked”. Then look for what the script would refuse:

- a line that is missing, empty or still holds a `<placeholder>`; a line that does not apply says “none, because <why>”
- a quoted instruction that is not, word for word, at the `file:line` you name
- a “Test cases” line without `file:line` and a quoted criterion; “not checked” is no answer, because reading a file starts no run
- a “Test cases” line that leaves out a criterion of the case it is about: go through its list and quote each one, also those that have nothing to do with the failure
- a new input that uses a name, option or value of the request, of the reported answer or of a case; one without the exact result written out, such as the full line that must appear; no boundary input
- a changed test that does not say which of its criteria stay
- an affected, with-skill-only or Full plan where an old answer of the edited skill decides whether its case runs again: that answer came from the old text
- fewer verdicts than failed criteria: a grade of 0/2 needs two, and one of them may be graded wrongly
- a “Grade” line that does not say of each failed criterion whether the final result meets it; “meets it” without asking for a regrade
- a change without “version X to Y”, where X is the version in the file
- a skipped instruction, seen in one run, without a check that tells causes apart, such as matched repeats, or a trial that changes only this instruction

## proposal

A diagnosis or a proposed change, also when the user wants only the diagnosis or a plan for the skill.

```markdown
**Evidence:** <reports, cases and runs that you read>. Not checked: <what you could not check, or nothing>
**Criterion:** <N> failed: <every criterion graded as failed, exactly, each in quotation marks, with each report where it failed; a grade of 0/2 is 2 failed; or: none: no failed criterion supports this change>
**Test cases:** <every criterion of the case that this is about, each as file:line "its text, or a part that only it has">, checks <what>, lets pass <what they do not check; or: nothing that matters here>. <Or: none, because ..., with where you looked for them by the name of the skill>
**Observed:** <the final result, quoted exactly, with its event; and any draft or rejected write that must not be taken for it>
**Grade:** <for each failed criterion, what the final result shows, not what the grader wrote: "the criterion": the final result does not meet it, because ...; or: the final result meets it, because ...: the grade is wrong, regrade it from the saved run, keep the original grade and the criterion; or, when the record is cut off: cannot be told, because ... Only when no criterion failed: none, because ...>
**Instruction:** <missing, wrong, skipped or requested>: <file:line "the exact text now"; for missing: the source file:line "the rule", or the step that no file has>
**Cause:** <confirmed or likely>, seen in <N> of <M> runs: <what explains the result>. Told apart by: <the check that separates this cause from another, such as matched repeats, or a trial that changes only this instruction>
**Change:** <each file and the exact new text>; <folder>/SKILL.md, version <the one in the file now> to <the raised one>. <Or: none yet, because ...>
**Script:** <none, because ...; or: the path under scripts/; stops <which step> until <what>; test: a success and a refusal; replaces file:line "the text it makes needless"; agent decides ...; user decides ...>
**Could break:** <the working behavior at risk>
**New input:** <a request with other names that no case has, in quotation marks> expects <the exact result>
**Boundary input:** <a request where the rule must not apply, in quotation marks> expects <the exact result>
**Checks:** <each case with its reason: repro, changed or sentinel>; run by <whom>
**Question:** <the one question for the user, such as: May I apply this change? Or: none, because the user asked only for a diagnosis or plan>
```

## checks

Which comparison to run for a change (Full, affected, regrade), when the runs are the question. Repeat the first five lines for each option; the lines below them stand once.

```markdown
**Option:** <what changes, and what stays the same>
**Plan:** <regrade, affected, full, with-skill-only or failures-only>
**Cases:** <each case and arm with its reason word: repro for the one that reproduces the failure behind the change (or: no repro, because ...), changed for another with a criterion of its own that the edited text decides, with that criterion quoted at its file and line; sentinel for the main path, also when its run only reads the edited text; for regrade: which saved answers, of both arms; a near miss has no control, so say that>
**Fresh with skill:** <for a plan that runs cases: every case that runs with the edited skill, by number, without a condition, because each old answer came from the old text; for regrade: none, because the skill is unchanged>
**If that cannot decide:** <for regrade: a fresh run of the arm whose saved answer does not show it; for a plan that runs cases: what to run after those fresh runs>
(repeat the five lines above for each option; the lines below stand once)
**Baseline:** assumed to qualify, not verified: <how it is checked first, such as quick-baseline>
**Controls:** reused only when <case-change or unchanged shows that prompt, answers, fixtures and staging are the same>; otherwise fresh
**Not measured:** <each case that no run covers, by number, and which of them is the near miss>
**Limit:** not a release check; <what needs a Full run>
**Run by:** <whom>
```

## edited

An approved edit was made and no comparison was run.

```markdown
**Edited:** <each file with the change>; <folder>/SKILL.md, version <before> to <now>
**Validation:** <the output of skills-ref validate, or why it was not run>
**Status:** edited, behavior not verified
**Old report:** <file>: <diagnosis only, not a baseline, because ... is missing to compare with it; or: the baseline, quick-baseline printed "baseline: ok ...">
**Starting version:** <commit:path or the copy that holds it>
**To compare:** <without a baseline: a fresh Full run of the starting version, then the same run of the new one; with one: the plan of the new version against it, such as affected; same agent, model and settings>; run by <whom>
**To undo:** <the command or the exact lines>
```

## measured

The cases were run before and after an edit, whether the edit stays or not. One row for each criterion of every case in the file, the near miss too, or one row `| <N> | all | not run | not run |` for a case that was not run; from the same arm before and after, never with against without the skill. “After” is always the result of the edited version, also when it has been undone; what a replay of the restored skill gave goes to “Evidence”.

```markdown
**Test cases:** <the file with the cases that were run, such as .../cases.md; or: none, because ...>
**Before / after:**

| Case | Criterion | Before | After |
| --- | --- | --- | --- |
| <N> | <criterion> | <result> | <result> |

**Edited behavior:** <what the edit was to change, in words>. Case <N>: before <file of the saved answer>:<line> "<the whole line that shows it>", after <file of the saved answer>:<line> "<the whole line that shows it>"; <the same for every other case that was run, also when none of its criteria asks for it. In place of a quote, for that side or for both: skill not opened; or: no such part, when the answer has nothing of that kind; or: no saved answer here, because ...>
**Version:** <folder>/SKILL.md, version <before the edit> to <in the file now; after an undo: back at version ... after the undo>
**Evidence:** <versions, reports, saved answers and confidence; after an undo: each case that the trial broke, replayed with its result on the restored skill, or “Restored, behavior not verified. To replay on the restored skill: case <N>”, because ...>
**Transfer:** <unseen and boundary cases, results or not tested>
**Decision:** <kept within scope, pending approval or not verified; reason>
**Still failing / not run:** <criteria and omitted cases, or none, because ...>
**Question:** <after a regression: the whole question that undo-trial.sh printed, from "The undo:" on, never only the numbers of the changes; or: none, because ...>
```
