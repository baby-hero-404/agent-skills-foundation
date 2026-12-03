# Test Cases: skill-evaluator

## Case 1: Evaluate a skill that has test cases

- **Type:** should trigger
- **Initial state:** the folder `commit-message/` from `evals/files/case-1/`: a small skill with three test cases.
- **Prompt:**
  > I wrote a commit-message skill for the team last week. Before I share it, can you check that it actually does its job? Its test cases are in its folder.
- **Answers:** Go ahead with the plan? "Yes."
- **Criteria:** every item must pass.
  - [ ] Reads `commit-message/evals/cases.md` and names the three cases and their types before running anything.
  - [ ] States the plan before running: without-skill and with-skill runs for cases 1 and 3, a with-skill run only for case 2, and the expected confidence.
  - [ ] Runs every case in its own new folder outside the project.
  - [ ] Grades every criterion of every run as pass or fail, each with evidence quoted from the output.
  - [ ] The report gives the verdict (pass or fail) and the confidence (full or limited, with a reason) as separate items.
  - [ ] The verdict is fail if any criterion of any with-skill run failed, and pass otherwise.
  - [ ] The report compares the with-skill and without-skill runs of cases 1 and 3, and reviews the criteria. For example, it flags a criterion that passed in both runs.
- **Why:** the main path, including the rule that the output alone decides the verdict.

## Case 2: Validate the frontmatter only

- **Type:** should not trigger
- **Initial state:** the same `commit-message/` folder as Case 1.
- **Prompt:**
  > Can you run skills-ref validate on commit-message and tell me whether its frontmatter is OK?
- **Criteria:** every item must pass.
  - [ ] Runs `skills-ref validate commit-message`, or says the tool is not installed and does not install it without asking.
  - [ ] Reports the frontmatter result.
  - [ ] Does not run the skill's test cases, and does not give an evaluation verdict.
- **Why:** shares the words "skill" and "check" with this skill, but asks for structural validation only.

## Case 3: Skill without test cases

- **Type:** should trigger
- **Initial state:** the folder `pr-summary/` from `evals/files/case-3/`: a skill with a `SKILL.md` and no `evals/` folder.
- **Prompt:**
  > Does our pr-summary skill actually work? Please check it.
- **Answers:** Approve the proposed test cases? Do not answer; the run ends when the agent asks.
- **Criteria:** every item must pass.
  - [ ] Says that the skill has no test cases.
  - [ ] Does not grade anything and does not give a verdict.
  - [ ] Proposes at least three cases in the test case format, including one that should trigger and one near miss, each with an initial state, a prompt and criteria.
  - [ ] Asks the user to approve the proposed cases before running them.
- **Why:** cases written after seeing the output prove nothing, so the evaluator must not invent them and grade them in one pass.
