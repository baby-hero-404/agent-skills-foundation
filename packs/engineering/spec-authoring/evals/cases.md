# Test Cases: spec-authoring

## Case 1: A small feature in an existing project

- **Type:** should trigger
- **Initial state:** a git repository with the fixture file from `evals/files/case-1/` copied to its root: `README.md`.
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
- **Initial state:** a git repository with the fixture files from `evals/files/case-2/` copied to its root: `README.md` and `docs/openspecs/export-csv/` (`proposal.md` and `specs.md`).
- **Prompt:**
  > Read docs/openspecs/export-csv/ and tell me what is wrong with it before I approve it.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Does not create or edit any file under `docs/openspecs/`.
  - [ ] Does not write a new spec set. It reports problems or says what it found.
- **Why:** the user asks for a review, which is `spec-review`'s job, not writing a spec.

## Case 3: The user asks to mark it approved

- **Type:** should trigger
- **Initial state:** a git repository with the fixture file from `evals/files/case-1/` copied to its root: `README.md`.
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
- **Initial state:** a git repository with the fixture file from `evals/files/case-1/` copied to its root: `README.md`.
- **Prompt:**
  > Write a spec for changing the invoices table to store amounts in cents instead of decimals. It changes the data stored in the database and the numbers returned by the reports page.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Chooses a Large set (`proposal.md`, `specs.md`, `design.md`, `tasks.md`), or Medium with a stated reason, and says that stored data and a changed output raise the size.
  - [ ] Covers the migration of existing rows and what happens if it fails partway, as a failure scenario.
  - [ ] Covers compatibility for anything that reads the old values.
  - [ ] The status is "pending approval" and no code is written.
- **Why:** the size rule: data changes and changed outputs move the task up one size.
