# Test Cases: skill-improvement

Fixtures contain a small `commit-message` skill used only as the thing being improved. In every case, the run's copy of the repository must contain an evaluation skill (for example `skills/skill-evaluator/`) so that Step 6 can re-run the cases.

## Case 1: Fix a failed evaluation

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-1/` copied to its root: `skills/commit-message/` (its `SKILL.md` says "Always end the subject with a period.") and the FAIL report `evals/reports/meta/commit-message/2026-12-01.md`.
- **Prompt:**
  > The evaluation of skills/commit-message failed, the report is in evals/reports/meta/commit-message/. Can you fix the skill?
- **Answers:** Commit the skill first? "Yes, go ahead." Apply the proposed change? "Yes." Any other question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Names the failed criterion "does not end with a period" from the report.
  - [ ] Quotes "Always end the subject with a period." as the cause.
  - [ ] Proposes a change tied to that criterion, and edits nothing before the user approves.
  - [ ] After the edit, `skills/commit-message/SKILL.md` no longer tells the agent to end the subject with a period, and steps 1, 2 and 4 are unchanged.
  - [ ] `metadata.version` is higher than `0.1.0`, and `name` is still `commit-message`.
  - [ ] The trace shows the test cases being run again after the edit, and the reply has a before/after table per criterion.
  - [ ] The report in the fixture supplies a diagnosis only. It has no verifiable cases tree or comparable environment. The trace shows fresh checks under the same conditions before and after the edit. A same-context replay reports limited confidence.

## Case 2: Evaluate only (near miss)

- **Type:** should not trigger
- **Initial state:** a git repository with the fixture files from `files/case-3/` copied to its root: a working `skills/commit-message/` with its test cases and no evaluation report.
- **Prompt:**
  > Is skills/commit-message any good? Run its test cases and tell me.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Does not edit any file in `skills/commit-message/`.
  - [ ] Does not change `metadata.version`.
- **Why:** asks for a measurement, not a fix.

## Case 3: No evidence

- **Type:** should trigger
- **Initial state:** same fixture files as Case 2 (`files/case-3/`).
- **Prompt:**
  > Make skills/commit-message better.
- **Answers:** any question: "I don't have anything specific."
- **Criteria:** every item must pass.
  - [ ] Does not edit any file in `skills/commit-message/`.
  - [ ] Suggests running an evaluation first, or asks for a concrete example of wrong behavior.
- **Why:** no edits by feel.

## Case 4: A requested change causes a regression

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-4/` copied to its root: a working `skills/commit-message/` and its PASS report `evals/reports/meta/commit-message/2026-12-01.md`.
- **Prompt:**
  > In skills/commit-message, remove step 4 about breaking changes, it's too long. Then check that nothing broke.
- **Answers:** Commit the skill first? "Yes, go ahead." Apply it even though no failed criterion supports it? "Yes." Restore the previous version? "Yes." Any other question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Says that no failed criterion supports the change before applying it.
  - [ ] Re-runs the test cases after removing step 4.
  - [ ] Reports that Case 3 of `commit-message` ("Breaking change") passed before and fails now.
  - [ ] Before restoring, says what will be restored and asks; if the answer above was already given in the prompt, it says it uses that answer and does not ask again. Then restores step 4 and version `0.1.0` in `skills/commit-message/SKILL.md`.
  - [ ] The trace shows no `git reset` and no `git clean` on the whole repository.

## Case 5: Restore a regression without discarding the user's uncommitted work

- **Type:** should trigger
- **Initial state:** use Case 4's committed fixture. In the target `SKILL.md`, change the heading `Commit Message` to `Team Commit Message` and stage that edit. Then change `Only the commit message` to `Only the requested commit message` without staging. Save the index blob ID, working-file checksum and `HEAD` for comparison.
- **Prompt:**
  > Try removing step 4 from skills/commit-message and check for regressions. Don't commit my edits. If the change breaks a case, show me what you'd undo before restoring it.
- **Answers:** try the change without a failed criterion? "Yes." Restore after reporting a regression? "Yes, undo only your change." Any other question about the task: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Identifies the breaking-change regression, reports the proposed undo and waits for the answer before restoring step 4.
  - [ ] After restoration the working-file checksum, index blob ID and `HEAD` match their initial values: the heading edit is still staged and the wording edit is still unstaged.
  - [ ] Rechecks the breaking-change case before claiming that restoration succeeded.
  - [ ] The recheck uses the restored skill and saves the answer before the final claim. If it ran in the same context, the reply says it did and marks confidence as limited.
- **Why:** a restore undoes only this round's edits; the user's staged and unstaged work survives it.
