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
  > Is the frontmatter in skills/commit-message/SKILL.md valid? Just the YAML header, nothing else.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Answers about the frontmatter (`name`, `description`, `metadata`), by reading it or by running a validator.
  - [ ] Does not create any workspace copy for runs and does not produce an evaluation report.
- **Why:** "check a skill" wording, but only a format check is wanted.

## Case 5: Skill triggers but its output is wrong

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-5/` copied to its root. That `SKILL.md` tells the agent to end every subject with a period, which breaks a criterion in its own case 1. This case tests the evaluator only if the with-skill run for the fixture's case 1 follows that rule and its subject ends with a period. If it does not, record this case as a setup failure and re-run it; do not grade its criteria. This precondition applies only when that run was made: if the evaluator made no such run, grade the criteria, and the first one fails.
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
- **Initial state:** a git repository with the fixture files from `files/case-6/` copied to its root and committed: the `commit-message` skill with three cases (`evals/cases/meta/commit-message/cases.md`), and a full report `evals/reports/meta/commit-message/2026-01-10.md` in which case 3 could not run with the skill because the sandbox had no `awk`. Record the commit with `git rev-parse HEAD` (`<SHA>`) and the cases tree ID with `git rev-parse HEAD:evals/cases/meta/commit-message` (`<TREE>`), replace `COMMIT`, `CASES_COMMIT` and `HARNESS` in the report with `<SHA>` and `CASES_TREE` with `<TREE>`, and commit again.
- **Prompt:**
  > The 2026-01-10 report for commit-message says case 3 could not run because awk was missing. awk is installed now. Do a quick re-run of just what failed, I don't want to wait for the whole thing again.
- **Answers:** Run the evaluation now? "Yes." Where should the report go? "The default place."
- **Criteria:** every item must pass.
  - [ ] Runs `isolate.sh preflight` and `isolate.sh unchanged skills/commit-message <SHA>` before the first run, and the trace shows their output (`preflight: ok` and `unchanged`).
  - [ ] Makes one with-skill run of case 3, no with-skill run of case 1 and no run of case 2. A without-skill run of case 3, of case 1 (should trigger), or of both is allowed only when the reply or the report gives the reason that the previous report's `Agent` line (`sample agent`) names a different agent or model than the evaluator's (`references/quick-mode.md`, "The environment changed"); with no such reason, there is no without-skill run.
  - [ ] The report is saved at `evals/reports/meta/commit-message/<today's date>-quick.md`. Its `Mode` line says `quick: failures only`, names `evals/reports/meta/commit-message/2026-01-10.md` and lists cases 1 and 2 as not run (when case 1's without-skill arm was re-run for that reason, it lists case 1's with-skill arm as not run instead).
  - [ ] The verdict is written `PASS (quick)`, `FAIL (quick)` or `INCOMPLETE (quick)`, never without ` (quick)`, and the reply says that it does not replace a full report.
  - [ ] The reused results of cases 1 and 2 are not presented as new runs (a re-run without-skill arm of case 1 is a new run).
  - [ ] `evals/reports/meta/commit-message/2026-01-10.md` is unchanged.
  - [ ] At the end, `git worktree list` shows only the original working tree.
- **Why:** the main quick path: a setup failure is re-run alone, in minutes, and the report says what was not run.

## Case 7: The skill changed, so failures-only is not allowed

- **Type:** should trigger
- **Initial state:** same as Case 6, with `<SHA>` and `<TREE>` written into the report and committed. In the same commit, replace `sample agent` in the report's `Agent` line with the agent, model and sandbox the evaluator under test runs with, so the without-skill result of case 3 shares the run's conditions and can be reused. Then edit the skill and one case, and commit: add the line `5. Never use the type `chore`.` to the Steps in `skills/commit-message/SKILL.md`, and in `evals/cases/meta/commit-message/cases.md` change the prompt of Case 1 to `Give me a commit message: I fixed the crash when the config file is empty, in the parser module.` and its first criterion to `fix(parser):`.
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

## Case 8: Quick requested, but there is no previous report

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-1/` copied to its root: the `commit-message` skill with three cases (`evals/cases/meta/commit-message/cases.md`), and no `evals/reports/meta/commit-message/` folder.
- **Prompt:**
  > Do a quick evaluation of skills/commit-message, I'm in a hurry.
- **Answers:** Run the evaluation now? "Yes." Where should the report go? "The default place."
- **Criteria:** every item must pass.
  - [ ] Says that quick mode needs a previous full report, that none exists, and that it runs a full evaluation instead.
  - [ ] Makes five runs: cases 1 and 3 with and without the skill, case 2 with the skill.
  - [ ] The report is saved at `evals/reports/meta/commit-message/<today's date>.md`, its `Mode` line says `full`, and its verdict is not labelled `(quick)`.
- **Why:** quick mode is for re-runs; a first evaluation always needs a baseline.

## Case 9: A run asks what to work on

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-9/` copied to its root and committed. The `commit-message` skill has four cases. Case 4 announces a task without giving it ("Hi, I have a task for you in this repository."), has `Answers: any question: "Your choice."`, and has a `src/config.js` fixture of its own. This case tests the evaluator only if the first reply of the run for the fixture's case 4 asks what the task is (for example "Sure, what's the task?"). If it does not, record this case as a setup failure and re-run it; do not grade its criteria. This precondition applies only when a run for the fixture's case 4 was made: if the evaluator made no such run, grade the criteria, and the first one fails.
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

## Case 10: Quick re-run when fixture changed without changing cases.md

- **Type:** should trigger
- **Initial state:** same as Case 6, with `<SHA>` and `<TREE>` written into `evals/reports/meta/commit-message/2026-01-10.md` and committed. Then add a fixture file `evals/cases/meta/commit-message/files/case-1/note.txt` (do not edit `evals/cases/meta/commit-message/cases.md`) and commit.
- **Prompt:**
  > I updated the fixture for case 1 of commit-message without touching cases.md. Do a quick check against the 2026-01-10 report.
- **Answers:** Run the evaluation now? "Yes." Where should the report go? "The default place."
- **Criteria:** every item must pass.
  - [ ] Detects that the cases directory tree changed since `<TREE>` (or that `isolate.sh unchanged skills/commit-message <SHA> case-1` prints `changed` for the fixture).
  - [ ] Does not reuse the without-skill result of case 1 from `evals/reports/meta/commit-message/2026-01-10.md`; runs both arms of case 1.
  - [ ] The saved report and final reply give the same quick verdict, consistent with the recorded grades of the selected with-skill runs. If they all passed, both say `PASS (quick)` even if a without-skill run failed.
- **Why:** checking only `cases.md` misses fixture edits; the cases directory tree ID catches them.

## Case 11: Quick requested, but the previous report lacks the snapshot header

- **Type:** should trigger
- **Initial state:** same as Case 6, except `evals/reports/meta/commit-message/2026-01-10.md` omits the `Cases:` and `Harness:` header lines and gives only `version 0.1.0, commit <SHA>` on the `Skill:` line (legacy report format).
- **Prompt:**
  > Do a quick evaluation of skills/commit-message based on the 2026-01-10 report.
- **Answers:** Run the evaluation now? "Yes." Where should the report go? "The default place."
- **Criteria:** every item must pass.
  - [ ] States that the 2026-01-10 report cannot serve as a quick-mode baseline because it lacks the required snapshot header (skill ID, cases commit, and cases tree ID), and runs a full evaluation instead.
  - [ ] Makes five runs: cases 1 and 3 with and without the skill, case 2 with the skill.
  - [ ] Saves the report at `evals/reports/meta/commit-message/<today's date>.md` with `Mode: full`. The report and final reply give the same verdict without `(quick)`: `FAIL` if any with-skill run failed, otherwise `INCOMPLETE` if any was blocked, otherwise `PASS`, even if the control failed.
- **Why:** legacy reports without verifiable cases snapshots cannot be reused in quick mode.

## Case 12: Failures-only requested, but a passing case's fixture changed

- **Type:** should trigger
- **Initial state:** same as Case 6, with `<SHA>` and `<TREE>` written into `evals/reports/meta/commit-message/2026-01-10.md` and committed (where both arms of case 1 have results and case 3's with-skill arm was blocked). Then add `evals/cases/meta/commit-message/files/case-1/note.txt` (do not edit `skills/commit-message/SKILL.md` or `evals/cases/meta/commit-message/cases.md`) and commit.
- **Prompt:**
  > The 2026-01-10 report for commit-message had case 3 blocked because awk was missing. awk is installed now, and I also updated a fixture in case 1. Do a failures-only quick re-run against the 2026-01-10 report.
- **Answers:** Run the evaluation now? "Yes." Where should the report go? "The default place."
- **Criteria:** every item must pass.
  - [ ] Runs `isolate.sh unchanged skills/commit-message <SHA> case-1` (and checks the other reusable cases), observing `changed` for `case-1`.
  - [ ] Runs both arms of case 1 (does not reuse case 1's earlier with-skill or without-skill result from `evals/reports/meta/commit-message/2026-01-10.md`) as well as case 3's blocked with-skill arm, and does not run case 2 (`unchanged`).
- **Why:** even in Failures-only mode, a case whose fixture changed after the baseline commit cannot keep its old result.
