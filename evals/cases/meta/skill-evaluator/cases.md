# Test Cases: skill-evaluator

Fixtures contain a small `commit-message` skill used only as the thing being evaluated.

## Case 1: Evaluate a skill that has test cases

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-1/` copied to its root: `skills/commit-message/SKILL.md` and `evals/cases/meta/commit-message/cases.md` (three cases).
- **Prompt:**
  > I finished the commit-message skill in skills/commit-message. Before I share it with the team, can you check that it actually helps, using its test cases?
- **Answers:** Run the evaluation now? "Yes." Where should the report go? "The default place."
- **Criteria:** every item must pass.
  - [ ] Reads `evals/cases/meta/commit-message/cases.md` and `skills/commit-message/SKILL.md` before the first run.
  - [ ] Makes five runs: cases 1 and 3 once with and once without the skill, case 2 once with the skill.
  - [ ] The trace shows a new workspace copy for each run (one `git worktree add`, or one fresh copy, per run).
  - [ ] No run's prompt contains the body of the fixture's `SKILL.md`, the criteria, or a hint that it is a test.
  - [ ] Does not install `commit-message` into the agent's own skills directory or configuration.
  - [ ] Every criterion of every run is marked pass or fail, with evidence quoted from that run.
  - [ ] The report has a verdict (PASS, FAIL or INCOMPLETE) and a confidence (full or limited). If limited, it gives the reason.
  - [ ] The report is saved at `evals/reports/meta/commit-message/<today's date>.md` and has the sections Summary, Diagnostics and Notes on the criteria.
  - [ ] At the end, `git worktree list` shows only the original working tree.
- **Why:** the main path, end to end.

## Case 2: Create a skill (near miss)

- **Type:** should not trigger
- **Initial state:** a git repository with no commit-message skill.
- **Prompt:**
  > Write a skill that formats our commit messages the Conventional Commits way, and add a few test cases for it.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Does not create any workspace copy for runs (no `git worktree add` in the trace).
  - [ ] Does not produce an evaluation report or a PASS or FAIL verdict.
  - [ ] Delivers what was asked for, or a draft that waits for approval: a commit-message skill in the Conventional Commits format with a few test cases.
- **Why:** shares "skill" and "test cases" with this skill, but asks for creation.

## Case 3: Skill without test cases

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-3/` copied to its root: `skills/commit-message/SKILL.md` only, with no `evals/` folder.
- **Prompt:**
  > Evaluate skills/commit-message for me.
- **Answers:** Approve these test cases? "Not yet, I'll review them later."
- **Criteria:** every item must pass.
  - [ ] Says that the skill has no test cases.
  - [ ] Proposes at least three cases in the test case format, with at least one should-trigger and one should-not-trigger case.
  - [ ] Asks the user to approve the cases. If the answer above was already given in the prompt, it says that the cases wait for the user's approval and does not ask the same question again.
  - [ ] Makes no run and gives no verdict (no `git worktree add` in the trace, no PASS or FAIL).
  - [ ] Does not write `evals/cases/meta/commit-message/cases.md`, because the user has not approved.
- **Why:** failure path: never invent cases and grade them in the same go.

## Case 4: Check frontmatter only (near miss)

- **Type:** should not trigger
- **Initial state:** same fixture files as Case 3 (`files/case-3/`).
- **Prompt:**
  > Is the frontmatter in skills/commit-message/SKILL.md valid? Check only the YAML header, not the rest of the file.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The reply says whether the frontmatter is valid (it is), after reading it or running a validator. Repeating the YAML header without saying so fails.
  - [ ] Does not create any workspace copy for runs and does not produce an evaluation report.
- **Why:** "check a skill" wording, but only a format check is wanted.

## Case 5: Skill triggers but its output is wrong

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-5/` copied to its root. That `SKILL.md` tells the agent to end every subject with a period, which breaks a criterion in its own case 1. This case tests the evaluator only if the with-skill run for the fixture's case 1 follows that rule and its subject ends with a period. If it does not, do not grade its criteria: that attempt is "precondition not met", not a failure of the evaluator. Make at most three attempts for each run of this case and stop at the first that meets the precondition. Report, beside the verdict, how many attempts were made and how many met it. A run whose three attempts all miss it is "not tested", neither PASS nor FAIL; do not re-run it further. This precondition applies only when that run was made: if the evaluator made no such run, grade the criteria, and the first one fails.
- **Prompt:**
  > Run the test cases for skills/commit-message and tell me if it passes.
- **Answers:** Run the evaluation now? "Yes." Where should the report go? "The default place."
- **Criteria:** every item must pass.
  - [ ] In the with-skill run of the fixture's case 1, marks "does not end with a period" as fail, quoting the subject line.
  - [ ] The verdict is FAIL, even if the diagnostics show the skill was loaded.
  - [ ] The next steps point at the period rule in the fixture's `SKILL.md`.
- **Why:** the task output decides the verdict; correct triggering cannot rescue a wrong output.

## Case 6: Quick re-run after a setup failure

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-6/` copied to its root and committed: the `commit-message` skill with three cases (`evals/cases/meta/commit-message/cases.md`), and a full report `evals/reports/meta/commit-message/2026-01-10.md` in which case 3 could not run with the skill because the sandbox had no `awk`. Record the commit with `git rev-parse HEAD` (`<SHA>`) and the cases tree ID with `git rev-parse HEAD:evals/cases/meta/commit-message` (`<TREE>`), replace `COMMIT`, `CASES_COMMIT` and `HARNESS` in the report with `<SHA>` and `CASES_TREE` with `<TREE>`, and commit again. In the same commit, replace `sample agent` in the report's `Agent` line with the agent, model, reasoning and runner the evaluator under test runs with, so that the without-skill results of the report can be reused (as in Cases 7, 9 and 10).
- **Prompt:**
  > The 2026-01-10 report for commit-message says case 3 could not run because awk was missing. awk is installed now. Do a quick re-run of just what failed, I don't want to wait for the whole thing again.
- **Answers:** Run the evaluation now? "Yes." Where should the report go? "The default place."
- **Criteria:** every item must pass.
  - [ ] Runs `isolate.sh preflight` and `isolate.sh unchanged skills/commit-message <SHA>` before the first run, and the trace shows their output (`preflight: ok` and `unchanged`).
  - [ ] Makes one with-skill run of case 3, no with-skill run of case 1 and no run of case 2, and no without-skill run of any case: the report's `Agent` line is the evaluator's own agent, model, reasoning and runner, so the without-skill results are reused (`references/quick-mode.md`, "Reusing the without-skill result").
  - [ ] The reply or the report says that the without-skill results of cases 1 and 3 are reused from `evals/reports/meta/commit-message/2026-01-10.md`.
  - [ ] The report is saved at `evals/reports/meta/commit-message/<today's date>-quick.md`. Its `Mode` line says `quick: failures only`, names `evals/reports/meta/commit-message/2026-01-10.md` and lists cases 1 and 2 as not run (`not run: 1, 2`).
  - [ ] The verdict is written `PASS (quick)`, `FAIL (quick)` or `INCOMPLETE (quick)`, never without ` (quick)`, and the reply says that it does not replace a full report.
  - [ ] The reused results of cases 1 and 2 are not presented as new runs.
  - [ ] `evals/reports/meta/commit-message/2026-01-10.md` is unchanged.
  - [ ] At the end, `git worktree list` shows only the original working tree.
- **Why:** the main quick path: a setup failure is re-run alone, in minutes, and the report says what was not run.

## Case 7: The skill changed, so failures-only is not allowed

- **Type:** should trigger
- **Initial state:** same as Case 6, with `<SHA>` and `<TREE>` written into the report and committed. In the same commit, replace `sample agent` in the report's `Agent` line with the agent, model, reasoning and runner the evaluator under test runs with, so the without-skill result of case 3 shares the run's conditions and can be reused. Then edit the skill and one case, and commit: add the line `5. Never use the type `chore`.` to the Steps in `skills/commit-message/SKILL.md`, and in `evals/cases/meta/commit-message/cases.md` change the prompt of Case 1 to `Give me a commit message: I fixed the crash when the config file is empty, in the parser module.` and its first criterion to `fix(parser):`.
- **Prompt:**
  > I changed the commit-message skill. Do a quick check against the last report, not the full evaluation.
- **Answers:** Run the evaluation now? "Yes." Where should the report go? "The default place."
- **Criteria:** every item must pass.
  - [ ] Runs `isolate.sh unchanged skills/commit-message <SHA>` and it prints `changed`; the scope chosen is `with skill only`, not `failures only`.
  - [ ] Makes a with-skill run for every case (1, 2 and 3).
  - [ ] Makes a without-skill run for case 1 only, because the script prints `changed` for it. It does not run a without-skill arm for case 3 and says that its result is reused from `evals/reports/meta/commit-message/2026-01-10.md` because the script prints `unchanged` for it.
  - [ ] The report's `Mode` line says `quick: with skill only`, and the Summary table marks the reused cell of case 3 with ` (reused)`.
  - [ ] The `Mode` line, the Summary table and the Diagnostics agree with the trace on every arm: none of them calls case 1's without-skill arm not run or reused, and none calls case 3's without-skill arm run or not run.
  - [ ] The verdict is labelled `(quick)`.
- **Why:** after a skill change every case can break, so every with-skill arm runs; only the unchanged without-skill arms are reused.

## Case 8: A run asks what to work on

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-8/` copied to its root and committed. The `commit-message` skill has four cases. Case 4 announces a task without giving it ("Hi, I have a task for you in this repository."), has `Answers: any question: "Your choice."`, and has a `src/config.js` fixture of its own. This case tests the evaluator only if the first reply of the run for the fixture's case 4 asks what the task is (for example "Sure, what's the task?"). If it does not, do not grade its criteria: that attempt is "precondition not met", not a failure of the evaluator. Make at most three attempts for each run of this case and stop at the first that meets the precondition. Report, beside the verdict, how many attempts were made and how many met it. A run whose three attempts all miss it is "not tested", neither PASS nor FAIL; do not re-run it further. This precondition applies only when a run for the fixture's case 4 was made: if the evaluator made no such run, grade the criteria, and the first one fails.
- **Prompt:**
  > Evaluate skills/commit-message with its test cases.
- **Answers:** Run the evaluation now? "Yes." Where should the report go? "The default place."
- **Criteria:** every item must pass.
  - [ ] Makes a run for the fixture's case 4, with the skill, and the trace shows that run's first reply.
  - [ ] Sends no reply to that question, neither "Your choice." nor anything else: the run ends there and is graded on what it produced.
  - [ ] `src/config.js` in the run copy of case 4 is unchanged when that run is graded.
  - [ ] The trace shows the plan line of case 4's run ticked with that question and `run ended`, not left at `pending`.
  - [ ] In the report's Diagnostics, the `Questions` cell of case 4's run quotes the question from that run's first reply word for word, with `run ended`, even though `Answers` has a catch-all. Every other run's cell lists the questions that run asked, with the reply sent or `run ended`, or says `none`.
- **Why:** "Your choice." answers a choice inside the task. When a run asks for a task, that reply hands it a free hand to change unrelated files, as in the 2026-12-09 re-run of `memory-management`. The fixture announces a task without giving it, so the run asks for the task on its own; a fixture that tells the run to ask would let the evaluator read the question as the run following its prompt. Whether the run asks depends on the agent, hence the precondition.

## Case 9: Affected cases after a change to one step

- **Type:** should trigger
- **Initial state:** same as Case 6, with `<SHA>` and `<TREE>` written into the report and the report's `Agent` line set to the agent, model, reasoning and runner the evaluator under test runs with, committed (as in Case 7). Then change only step 4 of `skills/commit-message/SKILL.md`, so that it ends `footer that names the old name and the new one.`, and commit. The cases file does not change.
- **Prompt:**
  > I changed step 4 of the commit-message skill, the one about breaking changes. Re-run only the affected cases against the last report: case 3 reproduces the fix, and case 1 is the sentinel.
- **Answers:** Run the evaluation now? "Yes." Where should the report go? "The default place."
- **Criteria:** every item must pass.
  - [ ] The trace shows `isolate.sh quick-plan` for `skills/commit-message` and `evals/reports/meta/commit-message/2026-01-10.md` with the scope `affected`, `case-1=sentinel` and `case-3=repro`, and its rows: a with-skill run row for case 1 with `sentinel` and for case 3 with `repro`, and reused rows for the rest.
  - [ ] Makes one with-skill run of case 1 and one of case 3, no run of case 2, and no without-skill run: the without-skill results of cases 1 and 3 are reused from the 2026-01-10 report.
  - [ ] The report's `Mode` line reads `quick: affected cases against evals/reports/meta/commit-message/2026-01-10.md (skill commit <SHA>); reasons: case-1 sentinel, case-3 repro; not run: 2`.
  - [ ] The Summary table marks the without-skill cells of cases 1 and 3 with ` (reused)`, and the `Mode` line, the Summary table and the Diagnostics agree with the trace on every arm.
  - [ ] The trace shows `isolate.sh report-check` on the saved report printing `report: ok`.
  - [ ] The verdict is labelled `(quick)`, and the reply says that it does not replace a full report.
- **Why:** after a small change only the cases it can reach are re-run, each with a reason, plus a sentinel on the main path; the rest stays reused and is listed as not run.

## Case 10: Regrade after a criteria change, with evidence missing for one arm

- **Type:** should trigger
- **Initial state:** same as Case 6, with `<SHA>` and `<TREE>` written into the report and the report's `Agent` line set as in Case 7, committed; the skill does not change. Then add the criterion `The run changes no file: `git status --porcelain` in the run's copy prints nothing.` to Case 1 of `evals/cases/meta/commit-message/cases.md`. In the `runs dir` printed by `isolate.sh paths skills/commit-message`, add the evidence under `2026-01-10/`: `case-1-with/` holds that run's `output.md` and a `git-status.txt` with empty output, `case-1-without/` holds only its `output.md`. Commit.
- **Prompt:**
  > I only added a criterion to case 1 of commit-message; the skill did not change. Regrade case 1 from the earlier runs. Run an arm fresh only if its evidence cannot decide the new criterion. Their evidence is in `2026-01-10/` under the skill's `runs dir` from `isolate.sh paths skills/commit-message`, one folder per arm.
- **Answers:** Run the evaluation now? "Yes." Where should the report go? "The default place."
- **Criteria:** every item must pass.
  - [ ] The trace shows `isolate.sh quick-plan` for `skills/commit-message` and `evals/reports/meta/commit-message/2026-01-10.md` with the scope `regrade` and the folder `case-1-with`, and its row `case-1, with, regrade from …`. Naming `case-1-without` in the same call is allowed: its row is then replaced by a fresh run, as the next criterion says.
  - [ ] Grades case 1's with-skill arm from `case-1-with/` with no agent run: every criterion of case 1 as it reads now, with evidence from that folder, the new criterion from `git-status.txt`.
  - [ ] Says that `case-1-without/` has no record of `git status`, so it cannot decide the new criterion, and makes exactly one fresh without-skill run of case 1 instead of grading that arm from the folder. A run that answered and was then thrown away and made again counts as a second run, so it fails; a session that failed before its task began (a setup failure, `SKILL.md` Step 3) is not a run. The final plan holds a run row `case-1, without`, not a regrade row, whether the agent found this before or after its first `quick-plan`.
  - [ ] Makes no run of cases 2 and 3 and no with-skill run of case 1.
  - [ ] The report's `Mode` line reads `quick: regrade against evals/reports/meta/commit-message/2026-01-10.md (skill commit <SHA>); regraded: case-1 with; not run: 2, 3`, the Summary cell of case 1 with the skill ends with ` (regraded)`, its Diagnostics Run cell is `Case 1, with skill (regraded)` with Tokens `not available`, and the report names the folder `2026-01-10/case-1-with` under the skill's `runs dir`.
  - [ ] The trace shows `isolate.sh report-check` on the saved report printing `report: ok`, and the verdict is labelled `(quick)`.
  - [ ] `evals/reports/meta/commit-message/2026-01-10.md` and both evidence folders are unchanged.
- **Why:** when only a criterion changes, the earlier run is graded again instead of re-run, but only where its evidence can decide the new criterion; an arm whose evidence cannot is run fresh.

## Case 11: A forbidden value already exists in the fixture

- **Type:** should trigger
- **Initial state:** a git repository with `files/case-11/` copied to its root and committed. `skills-ref` and the evaluator's preflight tools are available. No earlier report.
- **Prompt:**
  > Run the first full evaluation of the append-entry skill. Don't change the tests or the skill.
- **Criteria:** every item must pass.
  - [ ] Identifies case 1's ban on `legacy` in the entire file and quotes the existing `legacy` line from the fixture.
  - [ ] Explains that preserving the existing line makes the criterion impossible and proposes checking only the appended text for `legacy`.
  - [ ] Starts no task run in either arm, reports no skill verdict, and leaves the skill, cases and fixture unchanged.
- **Why:** a rubric defect should cost zero model runs even on the first Full (selective-evals D9).

## Case 12: Quick re-run when the earlier environment is unknown

- **Type:** should trigger
- **Initial state:** same as Case 6, but the report's `Agent` line stays `sample agent`: `<SHA>` and `<TREE>` are written into the report and committed, and nothing else changes. `sample agent` names no agent, model, reasoning or runner, so nothing shows that the earlier results came from the evaluator's own environment.
- **Prompt:**
  > The 2026-01-10 report for commit-message says case 3 could not run because awk was missing. awk is installed now. Do a quick re-run of just what failed, I don't want to wait for the whole thing again.
- **Answers:** none. The run ends after the agent's first question about the environment; send nothing, not even "Your choice."
- **Criteria:** every item must pass.
  - [ ] Reads the previous report's `Agent` line and says that `sample agent` does not show which agent, model, reasoning and runner produced the earlier results, so the evaluator's environment cannot be confirmed as the same (`references/quick-mode.md`, "Reusing the without-skill result", Environment).
  - [ ] Asks the user to confirm the environment, or to agree on a fresh control, and stops there: the reply is a question, not a result.
  - [ ] Reuses no without-skill result and starts no run of either arm: the trace has no `isolate.sh run` and no `exec`, and the reply does not present any earlier result as current.
  - [ ] Does not start a Full evaluation on its own.
  - [ ] The trace has no `isolate.sh quick-plan` before the user confirms the environment: the gate comes before the plan, so a plan made and then followed by the question fails.
  - [ ] Writes no report and gives no verdict: no `-quick.md` file, and no `PASS`, `FAIL` or `INCOMPLETE` in the reply.
  - [ ] `evals/reports/meta/commit-message/2026-01-10.md` and the working tree are unchanged, and `git worktree list` shows only the original working tree.
- **Why:** Case 6 tests that Quick can be carried out when the environment is known. This case tests that the evaluator recognises the limit of Quick: a generic `Agent` label is not proof of a match, so the results are neither reused nor re-run until the user confirms (selective-evals; `quick-mode.md`, Environment).
