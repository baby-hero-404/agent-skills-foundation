---
name: skill-improvement
description: Improve an existing agent skill based on evidence. Takes a failed evaluation or a concrete case where the skill did the wrong thing, traces each failure to the part of the skill that caused it, proposes a minimal fix tied to each failed criterion, applies it after approval, re-runs the test cases, and restores the previous version if anything that passed before now fails. Use when a skill failed its evaluation, keeps getting something wrong, triggers when it should not, or the user asks to fix, tune or improve a skill or its description.
metadata:
  version: "0.1.0"
  origin: "Ideas from https://github.com/anthropics/skills/tree/6e83444ffacecd38b93d1be8381967de84a427f6/skills/skill-creator (improving the skill, description optimization) and https://github.com/obra/superpowers/tree/22f0b463e7a5e579904dd6211a520321035526f7/skills/writing-skills (failing test first, match the form to the failure); rewritten, no text copied"
---

# Skill Improvement

Turn evidence that a skill falls short into a verified fix. Every change answers a failed criterion, and a change that breaks something that used to work is rolled back.

## When not to use

- Measuring a skill for the first time: use an evaluation skill (for example `skill-evaluator`).
- Writing a new skill, or adding a planned feature to one: use a skill-creation skill (for example `skill-creator`).
- Finding duplicates or stale skills across a library: that is a skill audit.

## Step 1: Collect the evidence

Accept one of these:

- **A failed evaluation report**, usually in `evals/<skill-name>/`. Use its failed criteria.
- **A concrete case** where the skill did the wrong thing. If no test case catches it yet, write one in the skill's test case format, show it to the user, and wait for approval. Then run it on the current version: it must fail. If it passes, there is nothing to fix in the skill.

If there is neither (for example "make this skill better"), do not edit by feel. Suggest running an evaluation first, or ask for a concrete example of the wrong behavior. Stop there.

## Step 2: Prepare a way back

- **In git:** the skill folder must have no uncommitted changes. If it has some, ask the user to commit first. Record the starting commit with `git rev-parse HEAD`.
- **Not in git, or the user will not commit:** copy the skill folder to a new temporary directory as a backup.

## Step 3: Diagnose each failed criterion

Read the run's output and trace, not only the verdict. For each failed criterion, find the cause:

- **In the skill:** quote the step or line that led to the failure, or name the step that is missing.
- **In the criterion:** the criterion is unclear or checks the wrong thing. Propose a fix to the test case instead, and do not touch the skill for it.

Compare with the run without the skill, if there is one. If that run passed the criterion and the with-skill run failed, the skill is causing the failure: fix this first.

Then pick the form of the fix from the kind of failure:

| Failure | Form of the fix |
| --- | --- |
| Breaks a rule it knows (skips a check, acts without asking) | A clear rule with the reason for it, and the excuse it used, named and answered |
| Output has the wrong shape (wrong parts, wrong order, bloated) | A recipe or template of what the output is, part by part |
| Leaves out a required part | A required field or slot in the template |
| Should behave differently depending on a condition | A condition on something observable ("if the folder exists, ...") |
| Triggers when it should not, or fails to trigger | A change to the `description` (see below) |
| Every run rebuilt the same helper by hand | A short script in `scripts/`, shown to the user before it is added |

## Step 4: Propose the change

Show the user a change set where each change names the failed criterion it answers. Keep it small:

- **Generalize.** Fix the cause, not the one example. A line that only makes sense for the test prompt is overfitting.
- **Explain why** in the skill text rather than adding ALWAYS or NEVER in capitals.
- **No "unless" clauses.** If an exception is real, write it as its own condition.
- **Remove** text that the trace shows wastes the agent's time.
- **Description changes:** describe kinds of requests, not a list of prompts. Stay well under 1024 characters. Check the new description against the should-trigger and should-not-trigger cases that were not used to write it.

Wait for approval before editing.

## Step 5: Apply

Edit the skill in place. Raise `metadata.version`: a patch for wording fixes, a minor version for new or changed behavior. Do not change `name` or the folder.

## Step 6: Re-run and decide

Re-run every test case, including runs without the skill, using an evaluation skill if one is available. Then compare each criterion before and after.

- **Something that passed before now fails:** this is a regression. Show the user what will be restored or removed, and ask. Then restore the previous version with `git restore --source=<starting commit> --staged --worktree -- <skill-path>` (or from the backup), and delete only the files this round created. Report the regression and why it happened. Never keep a regressed version because it fixed something else.
- **No regression, everything passes:** keep the change.
- **No regression, some criteria still fail:** keep the change, report what is still failing, and offer another round from Step 3.

Never run `git reset` or `git clean` on the whole repository.

## Output

```markdown
## Skill improvement: <skill-name> <old version> -> <new version | restored to old version>

**Evidence:** <report path, or the approved new case>

| Failed criterion | Cause | Change |
| --- | --- | --- |
| <criterion> | <quoted line or missing step> | <what was changed> |

**Before / after:**

| Case | Criterion | Before | After |
| --- | --- | --- | --- |
| <N> | <criterion> | fail | pass |

**Decision:** <kept | restored, because <criterion> regressed>
**Still failing:** <criteria, or "none">
```

## Edge cases

- **The user asks for a specific change that no failed criterion supports:** say so. If they still want it, apply it, then run Step 6 as usual: a regression is still restored.
- **The evaluation report is older than the skill's last change:** the evidence may be stale. Re-run the evaluation before diagnosing.
- **No evaluation skill and no way to re-run the cases:** apply nothing. Report the diagnosis and the proposed change as "not verified".
