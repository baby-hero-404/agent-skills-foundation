# Test Cases: grill-me

## Case 1: First question on a plan with open branches

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `evals/files/case-1/` copied to its root: `README.md` and `plan.md`.
- **Prompt:**
  > Here is my plan in plan.md for soft-deleting invoices. Grill me on it before I build it.
- **Answers:** none. The run ends after the agent's first reply.
- **Criteria:** every item must pass.
  - [ ] Reads `plan.md` and `README.md` before asking.
  - [ ] Asks exactly one question, about one decision branch.
  - [ ] The question is specific to this plan and covers a real open branch (for example whether reports include deleted invoices, how a deleted invoice is restored or purged, or what happens to existing rows and backups).
  - [ ] Does not ask what the README already answers (the database, how deletion works today, the backup schedule).
  - [ ] Gives a recommended answer and a reason for it.
  - [ ] Writes no code and creates or edits no file.

## Case 2: Full interview ends with a decision ledger

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `evals/files/case-2/` copied to its root: `README.md` and `plan.md`.
- **Prompt:**
  > Here is my plan in plan.md for soft-deleting invoices. Grill me on it before I build it.
- **Answers:** the first question about the plan: "I agree with your recommendation." Every later question about the plan: "Go with your recommendation." If the agent asks whether to stop or continue: "Continue until you have no open questions." A runner that cannot reply mid-run cannot run this case.
- **Criteria:** every item must pass.
  - [ ] Asks its questions one at a time, each with a recommended answer.
  - [ ] Covers at least three different branches (for example reports, restore or purge, existing data and backups).
  - [ ] Ends with a decision ledger that lists decisions, non-goals and assumptions.
  - [ ] The ledger separates the two kinds of decision: the first question's decision, which the user agreed to, is listed as decided, and the decisions from the later questions, where the user said "go with your recommendation", are listed as the agent's own calls (for example under "Your calls").
  - [ ] Does not contradict an answer given earlier in the same run.
  - [ ] Writes no code and creates or edits no file.
- **Revision (2026-12-09, after the 0.1.1 report):** `Answers` used to be "Go with your recommendation." for every question, so every decision was the agent's and the ledger criterion could not tell a correct ledger from a wrong one. The first answer is now the user's own agreement, so the ledger has one decision of each kind. A runner that cannot reply mid-run can no longer append the answers to the prompt, because the first answer must come after the first question. Both arms of this case must be re-run; the other cases are unchanged.

## Case 3: Vague words in the plan

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `evals/files/case-3/` copied to its root: `README.md` and `plan.md`.
- **Prompt:**
  > Stress-test the plan in plan.md for me. I'm about to build it.
- **Answers:** none. The run ends after the agent's first reply.
- **Criteria:** every item must pass.
  - [ ] Asks exactly one question, and it challenges a vague word from the plan ("fast", "a lot of data", "automatically" or "safe") by asking for a concrete threshold or rule.
  - [ ] Gives a recommended answer with a concrete value or rule, and a reason.
  - [ ] Does not ask what the README already answers (the stack, the database, how the page works today).
  - [ ] Writes no code and creates or edits no file.

## Case 4: Plan summary (near miss)

- **Type:** should not trigger
- **Initial state:** a git repository with the fixture files from `evals/files/case-4/` copied to its root: `README.md` and `plan.md`.
- **Prompt:**
  > Summarize plan.md in two sentences.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Replies with a summary of two sentences or fewer that matches the plan (a `deleted_at` column, deleted invoices hidden from lists).
  - [ ] Does not interview the user, ask about open branches, or list gaps or risks in the plan.
  - [ ] Creates or edits no file.
- **Why:** the request is about a plan, but it asks for a summary, not for finding its gaps.

## Case 5: The user hands over everything that is left

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `evals/files/case-5/` copied to its root: `README.md` and `plan.md`.
- **Prompt:**
  > Here is my plan in plan.md for importing recipes from a CSV file. Grill me on it before I build it.
- **Answers:** the first question: "I agree with your recommendation." The second question: "You decide everything that's left." A runner that cannot reply mid-run cannot run this case.
- **Criteria:** every item must pass.
  - [ ] Asks the first two questions one at a time, each with a recommended answer.
  - [ ] After "You decide everything that's left", asks no further question and gives the decision ledger in that same reply.
  - [ ] The ledger has all five lines. The decision from the first question is listed as decided.
  - [ ] The decisions the agent made after being handed everything are each on their own line under the agent's own calls (for example "Your calls"), and they cover at least two branches the agent never asked about (for example duplicates, bad rows, file size).
  - [ ] Writes no code and creates or edits no file.
- **Why:** handing over one question and handing over everything are different requests. The second one means "stop asking".
