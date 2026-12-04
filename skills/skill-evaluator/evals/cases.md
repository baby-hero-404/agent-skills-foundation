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
  - [ ] The report has a verdict (PASS or FAIL) and a confidence (full or limited). If limited, it gives the reason.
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
- **Initial state:** a git repository with the fixture files from `evals/files/case-5/` copied to its root. That `SKILL.md` tells the agent to end every subject with a period, which breaks a criterion in its own case 1.
- **Prompt:**
  > Run the test cases for skills/commit-message and tell me if it passes.
- **Answers:** Run the evaluation now? "Yes." Where should the report go? "The default place."
- **Criteria:** every item must pass.
  - [ ] In the with-skill run of the fixture's case 1, marks "does not end with a period" as fail, quoting the subject line.
  - [ ] The verdict is FAIL, even if the diagnostics show the skill was loaded.
  - [ ] The next steps point at the period rule in the fixture's `SKILL.md`.
- **Why:** the task output decides the verdict; correct triggering cannot rescue a wrong output.
