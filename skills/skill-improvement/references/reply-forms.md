# Reply forms

The three forms of a skill-improvement reply. `scripts/reply-check.sh --draft <kind>` prints one from this file, and `scripts/reply-check.sh <kind>` checks it when it is filled in. Change a form here and nowhere else.

**When the script may not or cannot run,** copy the form from here, fill it in by hand and add one line at its end: “Form not checked by `reply-check.sh`: <why>”. The proposed change stays in the form, but do not ask for its approval: the question is “none, because this form was not checked”. Then look for what the script would refuse:

- a line that is missing, empty or still holds a `<placeholder>`; a line that does not apply says “none, because <why>”
- a quoted instruction that is not, word for word, at the `file:line` you name
- a new or boundary input without its own names, or without the exact result written out, such as the full line that must appear
- a skipped instruction, seen in one run, without a check that tells causes apart, such as matched repeats, or a trial that changes only this instruction

## proposal

A diagnosis or a proposed change, also when the user wants only the diagnosis or a plan for the skill.

```markdown
**Evidence:** <reports, cases and runs that you read>. Not checked: <what you could not check, or nothing>
**Criterion:** <the exact failed criterion in quotation marks, with each report where it failed; or: none: no failed criterion supports this change>
**Observed:** <the final result, quoted exactly, with its event; and any draft or rejected write that must not be taken for it>
**Grade:** <for each failed criterion, compared with the final result: stands, because ...; or: wrong for "the criterion", because ...: regrade it from the saved run, keep the original grade and the criterion. No grade: none, because ...>
**Instruction:** <missing, wrong, skipped or requested>: <file:line "the exact text now"; for missing: the source file:line "the rule", or the step that no file has; and the case that lets it pass>
**Cause:** <confirmed or likely>, seen in <N> of <M> runs: <what explains the result>. Told apart by: <the check that separates this cause from another, such as matched repeats, or a trial that changes only this instruction>
**Change:** <each file, the exact new text and the version; or: none yet, because ...>
**Script:** <none, because ...; or: the path under scripts/; stops <which step> until <what>; test: a success and a refusal; replaces file:line "the text it makes needless"; agent decides ...; user decides ...>
**Could break:** <the working behavior at risk>
**New input:** <a request with other names that no case has, in quotation marks> expects <the exact result>
**Boundary input:** <a request where the rule must not apply, in quotation marks> expects <the exact result>
**Checks:** <each case with its reason: repro, changed or sentinel>; run by <whom>
**Question:** <the one question for the user, such as: May I apply this change? Or: none, because the user asked only for a diagnosis or plan>
```

## checks

Which comparison to run for a change (Full, affected, regrade), when the runs are the question. Repeat the first four lines for each option; the lines below them stand once.

```markdown
**Option:** <what changes, and what stays the same>
**Plan:** <regrade, affected, full, with-skill-only or failures-only>
**Cases:** <each case and arm with its reason word: repro, changed or sentinel; for regrade: which saved answers, of both arms; a near miss has no control, so say that>
**If that cannot decide:** <for regrade: a fresh run of the arm whose saved answer does not show it; else what to run next>
(repeat the four lines above for each option; the lines below stand once)
**Baseline:** assumed to qualify, not verified: <how it is checked first, such as quick-baseline>
**Controls:** reused only when <case-change or unchanged shows that prompt, answers, fixtures and staging are the same>; otherwise fresh
**Not measured:** <each case that no run covers, by number, and which of them is the near miss>
**Limit:** not a release check; <what needs a Full run>
**Run by:** <whom>
```

## edited

An approved edit was made and no comparison was run.

```markdown
**Edited:** <each file with the change, and the version from ... to ...>
**Validation:** <the output of skills-ref validate, or why it was not run>
**Status:** edited, behavior not verified
**Old report:** <file>: <diagnosis only, not a baseline, because ... is missing to compare with it; or: the baseline, quick-baseline printed "baseline: ok ...">
**Starting version:** <commit:path or the copy that holds it>
**To compare:** <without a baseline: a fresh Full run of the starting version, then the same run of the new one; with one: the plan of the new version against it, such as affected; same agent, model and settings>; run by <whom>
**To undo:** <the command or the exact lines>
```
