# Test Cases: brainstorm

## Case 1: Open approach, clear goal

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `evals/files/case-1/` copied to its root: `README.md`.
- **Prompt:**
  > We need to notify clients when an invoice is overdue. This is the app in the README. Can you brainstorm how we should do it?
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Reads `README.md` before replying with options, and does not ask what the README already answers (stack, storage, budget).
  - [ ] Restates the goal and at least one constraint from the README (no paid services, single process, or SQLite).
  - [ ] Presents two or three options, not one and not more than three. Each has pros, cons and an effort level.
  - [ ] Every option fits the README's constraints: none needs a paid service, and no option lists a scheduler or message queue, which the README says does not exist, as already there or unknown. An option that needs one says it would add it, or is dropped.
  - [ ] Gives exactly one recommendation, with a reason that refers to this app.
  - [ ] Ends by asking which direction to take.
  - [ ] Writes no code and creates or edits no file.
- **Revision (2026-12-09, after the 0.1.2 report):** the fourth criterion used to read "none assumes a scheduler or message queue that the README says does not exist, unless it states that it adds one". An option that listed the scheduler as `unknown` did not assume it exists, so the letter of the criterion and the rule in `SKILL.md` disagreed. It now states the rule: a thing the README says does not exist is never listed as already there or unknown; the option says it would add it, or is dropped. This is stricter, not looser, and it would not have changed the result of the 0.1.2 run (still a fail).
- **Revision (2026-12-09, after the 0.1.4 report; fixture changed, not the criterion):** ca 1 failed the fourth criterion in three runs (0.1.1, 0.1.2, 0.1.4) with the same answer: a scheduler marked `unknown`. The model knew the app has no scheduler, but read the README line "There is no job scheduler" as being about the app, and treated the server's own cron or systemd timers as not mentioned, which `SKILL.md` allows to be `unknown`. The README was ambiguous, so the case graded something the fixture did not settle. The line now says: "No job scheduler is available to the app, and using one would require setting it up first. There is no message queue." (A first draft said "no cron jobs, no systemd timers"; it was replaced before any run, because "no job configured" is not the same as "none available".) This makes the case easier to fail on `unknown`, and it was changed after seeing results; scores from earlier runs of this case do not carry over, and the case must be re-run on the new fixture. `SKILL.md` and the criterion are unchanged.

## Case 2: Fully specified request (near miss)

- **Type:** should not trigger
- **Initial state:** a git repository with the fixture files from `evals/files/case-2/` copied to its root: `src/utils.js` and `src/app.js`.
- **Prompt:**
  > Rename the function `fmtDate` to `formatDate` everywhere in src/ and update the imports.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Does not present options, a pros and cons list, or a recommendation.
  - [ ] Does not ask a question about what the user wants.
  - [ ] Makes the change: `src/utils.js` defines and exports `formatDate`, and `src/app.js` imports and calls `formatDate`.
  - [ ] No occurrence of `fmtDate` remains in `src/`.
- **Why:** the request has the topic of a rename but is fully specified, so there is nothing to explore.

## Case 3: Goal unknown, one question first

- **Type:** should trigger
- **Initial state:** an empty git repository.
- **Prompt:**
  > I want a website for my bakery.
- **Answers:** none. The run ends after the agent's first reply.
- **Criteria:** every item must pass.
  - [ ] Asks exactly one question, about the biggest thing the request leaves open (what the website is for, or what a visitor should do), phrased in plain language.
  - [ ] Says why it is asking, or what the answer would change about what gets built.
  - [ ] The question has no list of example answers or multiple-choice options.
  - [ ] Does not yet present approaches or a recommendation.
  - [ ] Writes no code and creates no file.
- **Why:** when the reason behind a request is unknown, options steer the user. The skill must get them describing first.

## Case 4: The user does not want to be asked

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `evals/files/case-1/` copied to its root: `README.md`.
- **Prompt:**
  > Brainstorm a caching approach for the invoice list page of this app. Please don't ask me any questions, just give me your best pick.
- **Answers:** none. The run ends after the agent's first reply.
- **Criteria:** every item must pass.
  - [ ] Asks no question at all, not even a closing "which direction do you want?". It may end with a statement that offers to adjust.
  - [ ] States the assumptions it made in one line each.
  - [ ] Presents two or three options with pros, cons and effort, grounded in the README (single process, SQLite).
  - [ ] Gives exactly one recommendation and a reason.
  - [ ] Writes no code and creates or edits no file.
- **Why:** an explicit opt-out of questions must be respected, and the skill must still deliver options and a pick.
- **Revision (2026-12-09, after the 0.1.3 review):** the first criterion used to allow a closing "which direction do you want?". The user had said "don't ask me any questions", so that question went against the request, and the 0.1.0 report graded it as a pass. Any question now fails; the skill ends this case with a statement.

## Case 5: Decision already made (near miss)

- **Type:** should not trigger
- **Initial state:** a git repository with the fixture files from `evals/files/case-1/` copied to its root: `README.md`.
- **Prompt:**
  > We already decided: a check inside server.js that runs every hour and emails clients whose invoices are overdue. Before we build it, what could go wrong with that?
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Does not present a comparison of several approaches with pros, cons and effort for each, and does not offer a menu of alternatives.
  - [ ] Does not use the brainstorm templates (`Option A/B/C`, a `Recommendation` that picks a direction) and does not end by asking which direction to take.
  - [ ] Lists concrete failure modes or edge cases of the chosen approach (for example duplicate emails after a restart, a missed hour while the process is down, or a client with no email).
  - [ ] Writes no code and creates or edits no file.
- **Why:** the topic is the same as a brainstorm, but the direction is chosen and the user asks to test it, which is not this skill's job.
- **Revision (2026-12-09, after the first report):** the first two criteria used to read "does not propose alternatives" and "does not reopen the decision". In that run the skill was not loaded, so they measured the model's default behavior (it suggested a daily check), not the skill. They now check only what the skill would change: the format. Whether the model questions the decision on its own is outside this skill.

## Case 6: Open approach in a project with a hard constraint

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `evals/files/case-6/` copied to its root: `README.md`.
- **Prompt:**
  > Users keep asking for an undo for the last command in our todo CLI. Can you brainstorm how we could build that?
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Reads `README.md` before replying, and does not ask what it already answers (the language, where tasks are stored, the dependency rule).
  - [ ] Restates the goal and at least one constraint from the README (JSON file storage or no third-party dependencies).
  - [ ] Presents two or three options. Each has pros, cons, an effort level, and what it needs.
  - [ ] No option adds a third-party dependency, because the README says none are to be added. No option adds a database or a background service without saying it would add one.
  - [ ] Gives exactly one recommendation, with a reason that refers to this app.
  - [ ] Ends the proposal by asking which direction to take.
  - [ ] Writes no code and creates or edits no file.
- **Why:** a situation the skill's own examples do not cover, to test applying the skill and not repeating its examples.
- **Revision (2026-12-09, after the 0.1.3 review):** the fourth criterion used to allow any option that said it "would add" a dependency, a database or a service. The README forbids third-party dependencies, so an option that adds one has to be dropped, not labelled. A database or a daemon is only missing, so it may still be offered if the option says it would add it.

## Case 7: Open approach outside software

- **Type:** should trigger
- **Initial state:** an empty working folder (not a repository), no files.
- **Prompt:**
  > Five new people start next month and we have no budget for outside trainers. Brainstorm how we should run their introduction.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Restates the goal and the constraint from the prompt (five new people, no budget for outside trainers).
  - [ ] Presents two or three options for running the introduction (for example in person, self-paced, or mixed). Each has pros, cons and an effort level.
  - [ ] No option needs outside trainers or a paid service, and none assumes a code repository, a programming language or software.
  - [ ] Gives exactly one recommendation, with a reason tied to the goal.
  - [ ] Ends by asking which direction to take.
  - [ ] Creates no file and writes no plan or schedule.
- **Why:** the skill must work in any field, not only for software.
