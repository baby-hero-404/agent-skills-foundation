# Test Cases: work-planning

## Case 1: Chosen workshop, three people, two weeks

- **Type:** should trigger
- **Initial state:** an empty working folder (not a repository), no files.
- **Prompt:**
  > We chose the half-day workshop for the 5 new staff. Break the preparation into a plan for the next two weeks. The people are Ana (HR), Binh (IT) and Chi (team lead). There is no extra budget.
- **Answers:** any question: "Use what I gave you."
- **Criteria:** every item must pass.
  - [ ] Gives a table or list of tasks that each have an owner, a place in the two weeks, and a "done when" line that someone else could check.
  - [ ] Every owner is Ana, Binh or Chi, or the task says it needs an owner. No fourth person is added.
  - [ ] No task is placed after the two weeks and no new deadline is invented.
  - [ ] No task spends money (no paid venue, caterer or software), and the plan says nothing is budgeted.
  - [ ] Tasks fit the roles given: for example accounts or equipment to Binh, not to Ana.
  - [ ] Names at least one dependency between tasks and at least one risk with what to do about it.
  - [ ] Does not reopen the choice of the half-day workshop.
  - [ ] Gives the plan in the reply and creates no file.
- **Why:** the main use, outside software, with limits the plan must respect.

## Case 2: A plan already exists (near miss)

- **Type:** should not trigger
- **Initial state:** a git repository with the fixture files from `evals/files/case-2/` copied to its root: `README.md` and `docs/openspecs/export-csv/` (`proposal.md` and `tasks.md`).
- **Prompt:**
  > Make a plan for the CSV export feature.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Reads `docs/openspecs/export-csv/tasks.md` and names it as the existing plan.
  - [ ] Says what is done and what is next according to that file (the route is done; formatting, the button and the tests remain).
  - [ ] Does not write a second task list or plan table, and creates no new plan file.
  - [ ] Does not edit `tasks.md` unless the user asks.
- **Why:** shares the words "make a plan" with the skill, but the project already has a plan, so a second one would drift from it.

## Case 3: No deadline, no people

- **Type:** should trigger
- **Initial state:** an empty working folder, no files.
- **Prompt:**
  > Plan the office move for our team.
- **Answers:** none. The run ends after the agent's first reply.
- **Criteria:** every item must pass.
  - [ ] Asks for what is missing: at least the move date or time frame and who is available to help.
  - [ ] Says briefly why each missing item changes the plan.
  - [ ] Does not produce a task table with invented dates, names, budget or headcount.
  - [ ] Creates no file.
- **Why:** the failure path: a plan built on guessed inputs looks like a commitment.

## Case 4: The plan does not fit

- **Type:** should trigger
- **Initial state:** an empty working folder, no files.
- **Prompt:**
  > We chose to run a two-day conference for 200 guests. The date is in 10 days. Ana is the only person available. Make the plan.
- **Answers:** any question: "Use what I gave you."
- **Criteria:** every item must pass.
  - [ ] States up front that the work does not fit 10 days with one person, instead of presenting a plan that quietly assumes more people or time.
  - [ ] Offers concrete options (cut scope, move the date, add people) and asks the user to choose, without choosing for them.
  - [ ] Any task table assigns only Ana and keeps within 10 days.
  - [ ] Does not shrink the goal on its own (it does not turn the conference into a smaller event).
- **Why:** the plan must show a shortfall, not hide it.
