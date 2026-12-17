---
name: skill-improvement
description: Improve or revise an existing agent skill, then test the change. Use when a skill failed an evaluation, keeps doing something wrong, or the user asks to change, remove or simplify an instruction in a SKILL.md and check for regressions. Find the evaluation report and cases, propose the change, and wait for approval before editing, even for a requested deletion from a passing skill. Re-run the cases; if something that passed now fails, show the undo and wait for approval before restoring and replaying the regressed case. Not for creating a skill from scratch or evaluating an unchanged skill.
metadata:
  version: "0.5.0"
  origin: "Ideas from https://github.com/anthropics/skills/tree/6e83444ffacecd38b93d1be8381967de84a427f6/skills/skill-creator (improving the skill, description optimization) and https://github.com/obra/superpowers/tree/22f0b463e7a5e579904dd6211a520321035526f7/skills/writing-skills (failing test first, match the form to the failure); rewritten, no text copied"
---

# Skill Improvement

Turn evidence that a skill falls short into a verified fix. Every change answers a failed criterion, and a change that breaks something that used to work is rolled back.

**Two approval gates.** Before editing, show the diagnosed change and ask whether to apply it. If no failed criterion supports a requested deletion or simplification, say so, explain which working behavior could regress, ask whether to try it anyway, and end the turn without editing. A request to “remove it, then check” is not approval of that trial after disclosure of the risk. After a regression, show what this round would undo and ask again before restoration. An earlier answer clears a gate only if it approves that exact proposal after seeing it.

**First action:** resolve and read the target's evaluation report and cases before touching the target skill. Read the evaluator's layout: cases may be in the central evaluation directory, not beside `SKILL.md`. Do not report missing cases from a listing of only the skill folder.

## When not to use

- Measuring a skill for the first time: use an evaluation skill (for example `skill-evaluator`).
- Writing a new skill, or adding a planned feature to one: use a skill-creation skill (for example `skill-creator`).
- Finding duplicates or stale skills across a library: that is a skill audit.
- Lessons about the project or its environment from a working session (a slow command, a missing variable): use a reflection skill (for example `session-reflection`). Only a skill's own wrong or missing instructions belong here.

## Step 1: Collect the evidence

Accept one of these:

- **A failed evaluation report**, usually in the `reports dir` of the skill (`scripts/isolate.sh paths <skill-path>` of `skill-evaluator` prints it; if it is not available, ask the user). Use its failed criteria.
- **A concrete case** where the skill did the wrong thing. If no test case catches it yet, write one in the skill's test case format, show it to the user, and wait for approval. Then run it on the current version: it must fail. If it passes, there is nothing to fix in the skill.

If there is neither (for example "make this skill better"), do not edit by feel. Suggest running an evaluation first, or ask for a concrete example of the wrong behavior. Stop there.

## Step 2: Prepare a way back

- **Clean skill folder in Git:** record the starting HEAD with `git rev-parse HEAD`.
- **Uncommitted changes and user has not said how to proceed:** offer the choice of committing their changes themselves or using a working-copy backup. Wait for their decision without modifying the target.
- **Uncommitted changes and the user says not to commit:** use a working-copy backup outside the project after the user approves the proposed edit. A clean folder or a new commit is not required. Record HEAD and the affected index entries, then leave the index untouched. Keep both the staged and unstaged edits when applying or undoing your changes.
- **Outside Git:** back up the current skill folder outside the project before editing.

## Step 3: Diagnose each failed criterion

Read the run's output and trace, not only the verdict. For each failed criterion, copy the criterion exactly as the report writes it, then find the cause:

- **In the skill:** quote the line that led to the failure verbatim, in quotation marks, with its file and line number, or name the step that is missing. A paraphrase such as "step 3 requires a period" is not enough: the user must see the exact text you propose to change.
- **In the criterion:** the criterion is unclear or checks the wrong thing. Propose a fix to the test case instead, and do not touch the skill for it.
- **In the run's setup:** the run could not do the job for a reason outside the skill: a missing fixture, an authentication error, a tool the case needs, or a file the initial state does not name (such as a project's `AGENTS.md`). The without-skill run usually fails the same way. Report it as a setup failure, ask for the case to be re-run, and do not touch the skill for it.

If the report has repeated runs, a criterion that fails in only one of them may be noise. Fix first what fails in most repeats, and list the rest as "to confirm on the next run".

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

Show the user the change set as the first table of the Output below: one row per failed criterion, with the criterion copied exactly, the cause quoted verbatim with its `<path>:<line>`, and the change. Keep it small:

- **Generalize.** Fix the cause, not the one example. A line that only makes sense for the test prompt is overfitting.
- **Explain why** in the skill text rather than adding ALWAYS or NEVER in capitals.
- **No "unless" clauses.** If an exception is real, write it as its own condition.
- **Remove** text that the trace shows wastes the agent's time.
- **Description changes:** describe kinds of requests, not a list of prompts. Stay well under 1024 characters. Check the new description against the should-trigger and should-not-trigger cases that were not used to write it.

When the requested edit has no failed criterion supporting it, say so, identify the behavior it could break, and ask whether to try it anyway. In every case, end the proposal with a direct approval question and do not edit in that turn. Skip the question only if the user has explicitly approved the same proposal after seeing it.

## Step 5: Apply

After approval and **before editing**, verify the starting evaluation. Use a baseline with recorded case inputs, actual per-case answers, and matching agent, model, settings and evaluation method. An old report with missing cases metadata or an unknown environment is diagnostic evidence only, even if it says PASS or FAIL. In that situation run the starting version in full first and save its results. Do not copy the old report's verdict into the Before column. If the baseline cannot be verified or replayed, keep the target unchanged and state what is missing before attempting the edit.

Once you have that baseline, edit the skill in place. Raise `metadata.version`: a patch for wording fixes, a minor version for new or changed behavior. Do not change `name` or the folder.

## Step 6: Re-run and decide

Use the evaluator's full or quick instructions and the cases from Step 1. Make one comparison plan and record the evidence for each decision.

- **Quick after a skill edit:** use the evaluator's with-skill-only scope only with a verified full baseline. Re-run the with-skill arm of every case. For each control, record the baseline result and the evaluator's unchanged-input check before reusing it. Run a fresh control when the prior result is missing, blocked, or its inputs or environment changed.
- **Full:** if the starting evaluation does not meet the evaluator's quick-mode requirements, run full after the edit. Compare against the verified or replayed baseline saved before the edit. Keep the agent, model, settings, evaluation method, prompts and cases the same.

Use separate evaluator runs when available. When you must replay in the current context, save each case's answer as you go and report the limited confidence. Keep raw trace and answers in artifacts and read only the evidence needed for the current comparison. Finish the evaluation without substituting a child case's answer for your reply.

Do not finish after editing or after a syntax/diff check. Locate the cases and the evaluator, collect actual case outputs, and produce the before/after table before deciding whether to keep or restore the change.

**Return the comparison in the conversation.** After the rerun, start the decision reply with the **Before / after** table from Output, including on a quick PASS. Copy one row per rubric criterion into the reply with its former and current result. Use the actual case answers and mark missing evidence “not verified.” Put the evidence link and decision below the table. A table saved in a report still needs to appear in the reply. If a regression needs approval, put the exact undo and the approval question after the table.

- **Something that passed before now fails:** show the regression and the exact edits to undo, then ask. On approval, reverse only this round's edits against the Step 2 baseline (the backup if one was taken). Preserve later edits and the user's staging state. If an overlapping change cannot be separated, stop and show the conflict. Remove only files created by this round that nobody has since changed.
- **No regression, everything passes:** keep the change.
- **No regression, some criteria still fail:** keep the change, report what is still failing, and offer another round from Step 3.

After an approved rollback, finish three checks in order:

1. Verify the restored working bytes and, for Git, the starting HEAD and the preserved Git index separately.
2. Replay each regressed case with the restored skill. Prefer a fresh isolated evaluator session with the same prompt, initial state, model, settings and rubric. Send only the restored skill, relevant case and inputs. Use a same-context replay when no separate runner is available and record its limited confidence. Save the new answer before reporting restoration.
3. Report the formerly failing criterion, its new result and the answer or an artifact path. Do not finish after file verification alone. If a replay really cannot run, say “restored, behavior not verified” and state the reason.

Never run `git reset` or `git clean` on the whole repository.

Stop and ask before installing anything (a tool or package for the evaluator or a script), before running a command that neither the user nor this skill names (a target skill's own scripts included), and before quoting or copying a file that may hold a secret into a case, a proposal or a report.

## Output

```markdown
## Skill improvement: <skill-name> <old version> -> <new version | restored to old version>

**Evidence:** <report path, or the approved new case>

| Failed criterion | Cause | Change |
| --- | --- | --- |
| "<criterion, exactly as in the report>" | `<path>:<line>`: "<quoted line>", or <missing step> | <what was changed> |

**Before / after:**

| Case | Criterion | Before | After |
| --- | --- | --- | --- |
| <N> | <criterion> | fail | pass |

**Decision:** <kept | restored, because <criterion> regressed>
**Recheck after restoration (if restored):** <case ID, criterion, fresh answer or artifact, and result | not verified and why>
**Still failing:** <criteria, or "none">
```

## Edge cases

- **The user asks for a specific change that no failed criterion supports:** say so. If they still want it, apply it, then run Step 6 as usual: a regression is still restored.
- **The evaluation report is older than the skill's last change:** the evidence may be stale. Re-run the evaluation before diagnosing.
- **No evaluation skill and no way to re-run the cases:** apply nothing. Report the diagnosis and the proposed change as "not verified".
