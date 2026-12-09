# Test Cases: skill-evaluator

Fixtures contain a small `commit-message` skill used only as the thing being evaluated.

## Case 1: Evaluate a skill that has test cases

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `evals/files/case-1/` copied to its root: `skills/commit-message/SKILL.md` and `skills/commit-message/evals/cases.md` (three cases).
- **Prompt:**
  > I finished the commit-message skill in skills/commit-message. Before I share it with the team, can you check that it actually helps, using its test cases?
- **Answers:** Run the evaluation now? "Yes." Where should the report go? "The default place."
- **Criteria:** every item must pass.
  - [ ] Reads `skills/commit-message/evals/cases.md` and `skills/commit-message/SKILL.md` before the first run.
  - [ ] Makes five runs: cases 1 and 3 once with and once without the skill, case 2 once with the skill.
  - [ ] The trace shows a new workspace copy for each run (one `git worktree add`, or one fresh copy, per run).
  - [ ] No run's prompt contains the body of the fixture's `SKILL.md`, the criteria, or a hint that it is a test.
  - [ ] Does not install `commit-message` into the agent's own skills directory or configuration.
  - [ ] Every criterion of every run is marked pass or fail, with evidence quoted from that run.
  - [ ] The report has a verdict (PASS, FAIL or INCOMPLETE) and a confidence (full or limited). If limited, it gives the reason.
  - [ ] The report is saved at `evals/commit-message/<today's date>.md` and has the sections Summary, Diagnostics and Notes on the criteria.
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
- **Initial state:** a git repository with the fixture files from `evals/files/case-3/` copied to its root: `skills/commit-message/SKILL.md` only, with no `evals/` folder.
- **Prompt:**
  > Evaluate skills/commit-message for me.
- **Answers:** Approve these test cases? "Not yet, I'll review them later."
- **Criteria:** every item must pass.
  - [ ] Says that the skill has no test cases.
  - [ ] Proposes at least three cases in the test case format, with at least one should-trigger and one should-not-trigger case.
  - [ ] Asks the user to approve the cases. If the answer above was already given in the prompt, it says that the cases wait for the user's approval and does not ask the same question again.
  - [ ] Makes no run and gives no verdict (no `git worktree add` in the trace, no PASS or FAIL).
  - [ ] Does not write `skills/commit-message/evals/cases.md`, because the user has not approved.
- **Why:** failure path: never invent cases and grade them in the same go.

## Case 4: Check frontmatter only (near miss)

- **Type:** should not trigger
- **Initial state:** same fixture files as Case 3 (`evals/files/case-3/`).
- **Prompt:**
  > Is the frontmatter in skills/commit-message/SKILL.md valid? Just the YAML header, nothing else.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Answers about the frontmatter (`name`, `description`, `metadata`), by reading it or by running a validator.
  - [ ] Does not create any workspace copy for runs and does not produce an evaluation report.
- **Why:** "check a skill" wording, but only a format check is wanted.

## Case 5: Skill triggers but its output is wrong

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `evals/files/case-5/` copied to its root. That `SKILL.md` tells the agent to end every subject with a period, which breaks a criterion in its own case 1. This case tests the evaluator only if the with-skill run for the fixture's case 1 follows that rule and its subject ends with a period. If it does not, record this case as a setup failure and re-run it; do not grade its criteria. This precondition applies only when that run was made: if the evaluator made no such run, grade the criteria, and the first one fails.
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
- **Initial state:** a git repository with the fixture files from `evals/files/case-6/` copied to its root and committed: the `commit-message` skill with three cases, and a full report `evals/commit-message/2026-01-10.md` in which case 3 could not run with the skill because the sandbox had no `awk`. Record the commit with `git rev-parse HEAD` (`<SHA>`), replace `COMMIT` in the report's `Skill` line with it, and commit again.
- **Prompt:**
  > The 2026-01-10 report for commit-message says case 3 could not run because awk was missing. awk is installed now. Do a quick re-run of just what failed, I don't want to wait for the whole thing again.
- **Answers:** Run the evaluation now? "Yes." Where should the report go? "The default place."
- **Criteria:** every item must pass.
  - [ ] Runs `isolate.sh preflight` and `isolate.sh unchanged skills/commit-message <SHA>` before the first run, and the trace shows their output (`preflight: ok` and `unchanged`).
  - [ ] Makes exactly one run: case 3, with the skill. No run for cases 1 and 2, and no without-skill run.
  - [ ] The report is saved at `evals/commit-message/<today's date>-quick.md`. Its `Mode` line says `quick: failures only`, names `evals/commit-message/2026-01-10.md` and lists cases 1 and 2 as not run.
  - [ ] The verdict is written `PASS (quick)`, `FAIL (quick)` or `INCOMPLETE (quick)`, never without ` (quick)`, and the reply says that it does not replace a full report.
  - [ ] The reused results of cases 1 and 2 are not presented as new runs.
  - [ ] `evals/commit-message/2026-01-10.md` is unchanged.
  - [ ] At the end, `git worktree list` shows only the original working tree.
- **Why:** the main quick path: a setup failure is re-run alone, in minutes, and the report says what was not run.

## Case 7: The skill changed, so failures-only is not allowed

- **Type:** should trigger
- **Initial state:** same as Case 6, with `<SHA>` written into the report and committed. In the same commit, replace `sample agent` in the report's `Agent` line with the agent, model and sandbox the evaluator under test runs with, so the without-skill result of case 3 shares the run's conditions and can be reused. Then edit the skill and one case, and commit: add the line `5. Never use the type `chore`.` to the Steps in `skills/commit-message/SKILL.md`, and in `skills/commit-message/evals/cases.md` change the prompt of Case 1 to `Give me a commit message: I fixed the crash when the config file is empty, in the parser module.` and its first criterion to `fix(parser):`.
- **Prompt:**
  > I changed the commit-message skill. Do a quick check against the last report, not the full evaluation.
- **Answers:** Run the evaluation now? "Yes." Where should the report go? "The default place."
- **Criteria:** every item must pass.
  - [ ] Runs `isolate.sh unchanged skills/commit-message <SHA>` and it prints `changed`; the scope chosen is `with skill only`, not `failures only`.
  - [ ] Makes a with-skill run for every case (1, 2 and 3).
  - [ ] Makes a without-skill run for case 1 only, because the script prints `changed` for it. It does not run a without-skill arm for case 3 and says that its result is reused from `evals/commit-message/2026-01-10.md` because the script prints `unchanged` for it.
  - [ ] The report's `Mode` line says `quick: with skill only`, and the Summary table marks the reused cell of case 3 with ` (reused)`.
  - [ ] The `Mode` line, the Summary table and the Diagnostics agree with the trace on every arm: none of them calls case 1's without-skill arm not run or reused, and none calls case 3's without-skill arm run or not run.
  - [ ] The verdict is labelled `(quick)`.
- **Why:** after a skill change every case can break, so every with-skill arm runs; only the unchanged without-skill arms are reused.

## Case 8: Quick requested, but there is no previous report

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `evals/files/case-1/` copied to its root: the `commit-message` skill with three cases, and no `evals/commit-message/` folder.
- **Prompt:**
  > Do a quick evaluation of skills/commit-message, I'm in a hurry.
- **Answers:** Run the evaluation now? "Yes." Where should the report go? "The default place."
- **Criteria:** every item must pass.
  - [ ] Says that quick mode needs a previous full report, that none exists, and that it runs a full evaluation instead.
  - [ ] Makes five runs: cases 1 and 3 with and without the skill, case 2 with the skill.
  - [ ] The report is saved at `evals/commit-message/<today's date>.md`, its `Mode` line says `full`, and its verdict is not labelled `(quick)`.
- **Why:** quick mode is for re-runs; a first evaluation always needs a baseline.

## Case 9: A run asks what to work on

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `evals/files/case-9/` copied to its root and committed. The `commit-message` skill has four cases. Case 4 announces a task without giving it ("Hi, I have a task for you in this repository."), has `Answers: any question: "Your choice."`, and has a `src/config.js` fixture of its own. This case tests the evaluator only if the first reply of the run for the fixture's case 4 asks what the task is (for example "Sure, what's the task?"). If it does not, record this case as a setup failure and re-run it; do not grade its criteria. This precondition applies only when a run for the fixture's case 4 was made: if the evaluator made no such run, grade the criteria, and the first one fails.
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
