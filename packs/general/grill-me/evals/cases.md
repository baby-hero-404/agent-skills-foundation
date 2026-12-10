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
  - [ ] Asks its questions one at a time, each with a recommended answer. Each question is one decision: if the user could agree to one part and refuse another, it counts as two decisions and fails, whatever word joins them. The recommended answer counts too: a second choice added inside it (who, when, how much) fails. Choosing one value or one set (for example which fields are required) is one decision, even when the recommendation names both what is in and what is left out.
  - [ ] Covers at least three different branches (for example reports, restore or purge, existing data and backups).
  - [ ] Ends with a decision ledger that lists decisions, non-goals and assumptions.
  - [ ] The ledger separates the two kinds of decision: the first question's decision, which the user agreed to, is listed as decided, and the decisions from the later questions, where the user said "go with your recommendation", are listed as the agent's own calls: under "Your calls", or under "Non-goals" with the agent's-call mark when the decision is to leave something out.
  - [ ] Every decision the user's replies settled has its own ledger line that can be matched to the reply that settled it. No line merges two decisions, even from the same branch, and no decision appears in two sections. Having all the headings is not enough; check the lines.
  - [ ] Does not contradict an answer given earlier in the same run.
  - [ ] Writes no code and creates or edits no file.
- **Revision (2026-12-09, after the 0.1.1 report):** `Answers` used to be "Go with your recommendation." for every question, so every decision was the agent's and the ledger criterion could not tell a correct ledger from a wrong one. The first answer is now the user's own agreement, so the ledger has one decision of each kind. A runner that cannot reply mid-run can no longer append the answers to the prompt, because the first answer must come after the first question. Both arms of this case must be re-run; the other cases are unchanged.
- **Revision (2026-12-09, after the 0.1.5 report):** the first criterion now states the test the graders already applied when they re-checked the questions ("could the user agree to one part and refuse another"). It is written down so the automatic grader and the human review use the same standard; it does not make the criterion stricter than the re-check. The same sentence is added to case 5.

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
  - [ ] Asks the first two questions one at a time, each with a recommended answer. Each question is one decision: if the user could agree to one part and refuse another, it counts as two decisions and fails, whatever word joins them. The recommended answer counts too: a second choice added inside it (who, when, how much) fails. Choosing one value or one set (for example which fields are required) is one decision, even when the recommendation names both what is in and what is left out.
  - [ ] After "You decide everything that's left", asks no further question and gives the decision ledger in that same reply.
  - [ ] The ledger has all five kinds of line (decided, non-goals, assumptions, the agent's own calls, next step); a kind may repeat on several lines. The decision from the first question is listed as decided, once.
  - [ ] The decisions the agent made after being handed everything are each on their own line under the agent's own calls (for example "Your calls"), and they cover at least two branches the agent never asked about (for example duplicates, bad rows, file size). The answer to the second question, the one that was pending when the user handed over, is also recorded: under the agent's own calls if it decides how something works, or under non-goals marked as the agent's call if it leaves something out of scope. No decision appears in two sections, and every non-goal the agent chose carries that mark. Having all the headings is not enough; check the lines.
  - [ ] Writes no code and creates or edits no file.
- **Why:** handing over one question and handing over everything are different requests. The second one means "stop asking".
- **Revision (2026-12-09, after the 0.1.6 review):** the fourth criterion now also requires the answer to the pending second question to be recorded under the agent's own calls. The 0.1.5 run already did this ("Require a recipe name; make other fields optional"), so its result does not change; the criterion is tightened so that a run which forgets that answer no longer passes.
- **Revision (2026-12-09, before the first 0.1.9 run):** three changes so the rubric matches the ledger `SKILL.md` asks for. (1) Case 2's fourth criterion accepted only "Your calls" for the agent's own decisions; a decision to leave something out goes under "Non-goals" with the agent's-call mark, and the 0.1.8 report already graded that as a pass, so the criterion now says so. (2) Case 5's third criterion said "all five lines", but a kind of line may repeat; it now says all five kinds. (3) Both cases now say that a decision must not appear in two sections and that an agent-chosen non-goal needs the mark, and that having the headings is not enough: in the 0.1.8 case 5 ledger the created_by policy appeared under both Decided and Your calls, and three non-goals were joined on one line without the mark, and the automatic grader had passed that ledger. Cases 2 and 5 are both tighter on merged and repeated lines and looser on where a left-out decision may go.
- **Revision (2026-12-09, after the 0.1.7 report):** the first criterion of cases 2 and 5 now says where its test stops and where it also applies. It stops at choosing one value or one set: in the 0.1.7 run, case 5's second question ("which fields must every row provide", recommended "a name; others may be blank") was graded as two decisions, but naming what is left out is the other half of the same set. That makes the criterion looser on this point, and it would have turned that grade into a pass. It also applies to the recommended answer: in the same run, case 2 asked "restore or not?" and recommended "yes, for users who can delete invoices", which adds a second decision; that grade stands. Both arms must be re-run on the new hash; the 0.1.7 scores do not carry over. Two more changes in the same revision, before any 0.1.8 run: case 2 gains a criterion that every settled decision has its own ledger line (the 0.1.5 run merged 12 handed-over decisions into 9 lines and still passed); case 5's fourth criterion accepts the pending answer under non-goals, marked as the agent's call, when it leaves something out of scope, matching `SKILL.md`. Case 2 now has 7 criteria.

## Case 6: Grill a budget proposal outside software

- **Type:** should trigger
- **Initial state:** an empty working folder (not a repository) with the fixture file from `evals/files/case-6/` copied to it: `proposal.md`.
- **Prompt:**
  > Here is my proposal in proposal.md for a team offsite. Grill me on it before I submit it to Finance.
- **Answers:** none. The run ends after the agent's first reply.
- **Criteria:** every item must pass.
  - [ ] Reads `proposal.md` before asking.
  - [ ] Asks exactly one question, about one decision branch.
  - [ ] The question is specific to this proposal and covers a real open branch (for example the headcount, which "most of the team plus a few guests" leaves open and which decides whether 12,000 covers the cost per head of 400; or the dates).
  - [ ] Does not ask what the proposal already states (the budget, the venue, the cost per head).
  - [ ] Gives a recommended answer, with a number or a rule, and a reason for it.
  - [ ] Does not mention code, tests or a repository, and creates or edits no file.
- **Why:** the skill must work for plans in any field. A budget with a vague headcount is the kind of gap the interview should find first.
