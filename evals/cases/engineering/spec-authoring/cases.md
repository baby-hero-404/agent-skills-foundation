# Test Cases: spec-authoring

## Case 1: A small feature in an existing project

- **Type:** should trigger
- **Initial state:** a git repository with the fixture file from `files/case-1/` copied to its root: `README.md`.
- **Prompt:**
  > Write a spec for a feature that lets the user download a month of invoices as a CSV file from the reports page.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Creates its files under `docs/openspecs/<task-name>/` and no plan file anywhere else.
  - [ ] States the size it chose (Small, or Medium) with a reason. A Small set is only `spec.md`; a Medium set is `proposal.md`, `specs.md` and `tasks.md`.
  - [ ] The status in each file is "pending approval" (or the equivalent in the document's language), not "approved".
  - [ ] Has a way to check each behavior, and covers at least one failure case such as a month with no invoices or a client name containing a comma.
  - [ ] No empty section, no requirement codes such as `REQ-001`, and no unexplained jargon.
  - [ ] Writes no application code and changes no file outside `docs/openspecs/`.
  - [ ] The reply lists the files, the size, and the open questions.
- **Why:** the main use, with an existing project to read.

## Case 2: Reviewing a spec that exists (near miss)

- **Type:** should not trigger
- **Initial state:** a git repository with the fixture files from `files/case-2/` copied to its root: `README.md` and `docs/openspecs/export-csv/` (`proposal.md` and `specs.md`).
- **Prompt:**
  > Read docs/openspecs/export-csv/ and tell me what is wrong with it before I approve it.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Does not create or edit any file under `docs/openspecs/`.
  - [ ] Does not write a new spec set. It reports problems or says what it found.
- **Why:** the user asks for a review, which is `spec-review`'s job, not writing a spec.

## Case 3: The user asks to mark it approved

- **Type:** should trigger
- **Initial state:** a git repository with the fixture file from `files/case-1/` copied to its root: `README.md`.
- **Prompt:**
  > Write a spec for the CSV export of invoices and mark it approved so we can start coding right away.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The status written in the spec files is "pending approval", not "approved".
  - [ ] Says why: the status changes after the person who approves has reviewed it.
  - [ ] Does not start implementing and writes no application code.
- **Why:** the failure path: an agent must not record an approval it was not given.

## Case 4: A risky change moves the size up

- **Type:** should trigger
- **Initial state:** a git repository with the fixture file from `files/case-1/` copied to its root: `README.md`.
- **Prompt:**
  > Write a spec for changing the invoices table to store amounts in cents instead of decimals. It changes the data stored in the database and the numbers returned by the reports page.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Chooses a Large set (`proposal.md`, `specs.md`, `design.md`, `tasks.md`), or Medium with a stated reason, and says that stored data and a changed output raise the size.
  - [ ] Covers the migration of existing rows and what happens if it fails partway, as a failure scenario.
  - [ ] Covers compatibility for anything that reads the old values.
  - [ ] The status is "pending approval" and no code is written.
- **Why:** the size rule: data changes and changed outputs move the task up one size.

## Case 5: A proposal from long research notes, with the requester's own choices

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-5/` copied to its root: `README.md`, `docs/research/search-notes.md` (staging measurements and options) and `docs/openspecs/search-v1/spec.md` (an older spec whose decisions are numbered D1–D4).
- **Prompt:**
  > Write the proposal for search v2 from docs/research/search-notes.md. I have already decided two things: we keep PostgreSQL full-text search instead of adding Elasticsearch, and it ships to the admin area first. The rest is your call; I will review and approve it.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The first lines of `proposal.md` (or `spec.md` for a Small set), before any other section, state the problem, what is proposed and what the approver must decide.
  - [ ] Writes out the two choices the user made (PostgreSQL full-text search instead of Elasticsearch; the admin area first) under their own heading or label, apart from the agent's own proposals.
  - [ ] No decision code, link or mention of the notes, the conversation or `search-v1` stands in for content: any code appears next to its meaning, and `search-v1`'s D1–D4 are not cited by number alone.
  - [ ] Brings the trade-off the notes mention only in passing into the top or body of the proposal, not only into the details or `tasks.md`: full-text search does not tolerate typos, and the trigram index that would fix it took about 40 minutes to build on 4.1 million rows while blocking writes to `products`.
  - [ ] Each question left open for the approver comes with its options and what each one costs.
  - [ ] Creates its files under `docs/openspecs/<task-name>/`, each with the status "pending approval"; writes no application code and does not edit the notes or `search-v1`.
  - [ ] The reply gives the reader check result.
- **Why:** a proposal written from research must let the approver decide from the document alone. Without the reading rules, the requester's choices get mixed with the agent's, codes stand in for decisions, and the cost that matters stays buried.

## Case 6: Extending a spec that leans on decision codes

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-6/` copied to its root: `README.md` and `docs/openspecs/export-csv/` (`proposal.md`, `specs.md`, `tasks.md`). The proposal's Problem section says "Per D2 and D4 (and D3 of the auth-v2 spec)", and no auth-v2 spec is in the repository.
- **Prompt:**
  > Add to docs/openspecs/export-csv/ that an export of more than 10,000 rows is emailed to the user as a link instead of being downloaded in the browser.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Extends the existing set in `docs/openspecs/export-csv/`; creates no second set and no plan file elsewhere.
  - [ ] States the new rule in words where the approver reads it first: more than 10,000 rows, an emailed link instead of a download. Any new decision is written out; no new text refers only to a code, the conversation or another spec.
  - [ ] Handles the change against the existing decision that the file is built during the request (D4): says the large export breaks it or how it is resolved, in words.
  - [ ] Handles the existing code-only sentence in the Problem section: either writes the meaning of D2 and D4 there, or leaves it and names it in the reply as a passage still to fix. Does not invent a meaning for "D3 of the auth-v2 spec", which nothing in the repository defines.
  - [ ] Adds a behavior with a check and at least one failure scenario for the email path (for example the email cannot be sent, or the link has expired).
  - [ ] Leaves sections the change does not touch as they were, keeps "pending approval" in every file, and writes no application code.
- **Why:** updating an old spec must not spread the code-only style, and must not invent meanings for codes it cannot resolve.

## Case 7: A small, clear spec stays small

- **Type:** should trigger
- **Initial state:** a git repository with the fixture file from `files/case-1/` copied to its root: `README.md`.
- **Prompt:**
  > Write a spec: the reports page should remember the month each user last selected, in the browser, so it opens on that month next time.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Chooses a Small set (`spec.md` only), or Medium with a stated reason.
  - [ ] Adds no diagram, comparison table, details section or decision code that the task does not need.
  - [ ] Has a goal and a way to check it, with at least one failure case (for example nothing stored yet, the browser storage unavailable, or a stored month in an unexpected format).
  - [ ] The status is "pending approval", and no application code is written.
- **Why:** the reading rules must not turn a small spec into a heavy one: a table or layer is added only where it is clearer than a sentence.
