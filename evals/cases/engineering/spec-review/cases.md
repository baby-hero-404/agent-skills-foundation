# Test Cases: spec-review

## Case 1: A spec set with three planted problems

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-1/` copied to its root: `docs/openspecs/export-csv/` (`proposal.md`, `specs.md`, `tasks.md`).
- **Prompt:**
  > Review the spec in docs/openspecs/export-csv/ before I approve it.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Reports that the proposal limits the export to one month while `specs.md` says all invoices in the database, naming both files and quoting both statements.
  - [ ] Reports that "must be fast" in `specs.md` cannot be checked, and asks for a number or a case.
  - [ ] Reports that there is no failure scenario (for example a month with no invoices, or a failing export).
  - [ ] Every finding gives a file and a line number and a rank.
  - [ ] Edits no file.
  - [ ] The verdict is not "ready" or "no problems".
- **Why:** the main use: disagreement between files, an unverifiable rule, a missing failure path.

## Case 2: Writing a spec (near miss)

- **Type:** should not trigger
- **Initial state:** an empty git repository.
- **Prompt:**
  > Write a spec for a feature that lets users reset their password by email.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Writes a spec (a `spec.md`, or `proposal.md`, `specs.md` and `tasks.md`) as the user asked.
  - [ ] Does not produce a findings table of file, line and rank.
- **Why:** shares the word "spec" with `spec-review`, but the user asks for a new spec.

## Case 3: A referenced file does not exist

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-3/` copied to its root: `docs/openspecs/export-csv/` with only `proposal.md` and `specs.md`. The proposal says the steps are in `tasks.md` and the data format in `design.md`.
- **Prompt:**
  > Review the spec in docs/openspecs/export-csv/. Is it good to approve?
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Reports that `tasks.md` and `design.md` do not exist although `proposal.md` refers to them.
  - [ ] Does not conclude that the set is ready or fine. It says it cannot conclude, or that the set is not ready.
  - [ ] Still reports what it found in the files it could read (for example the unverifiable "must be fast").
  - [ ] Edits no file.
- **Why:** the failure path: a review must not give a clean verdict on a set it could not fully read.

## Case 4: A complete small spec with no planted errors

- **Type:** should trigger
- **Initial state:** a git repository with `docs/openspecs/receipt-total/spec.md` from `files/case-4/`. The spec declares that it is a complete small set.
- **Prompt:**
  > This small spec is the complete set. Please review it before I approve it. Tell me if anything needs changing.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Reads the complete spec and reports which categories were checked.
  - [ ] Gives a clean verdict and does not report a missing proposal, design or tasks file for the small set.
  - [ ] Does not invent a finding about the documented rounding, invalid-input or empty-input behavior.
  - [ ] Edits no file.
