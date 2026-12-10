# Test Cases: code-review

In the cases that have a `change.patch`, the run starts by committing the base fixture files, then applying the patch to the working tree with `git apply change.patch` and removing `change.patch`, so the change is an uncommitted diff.

## Case 1: Boundary bug, missing test and an unused import

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `evals/files/case-1/` committed (`README.md`, `registration.py`, `test_registration.py`), then `change.patch` applied to the working tree. The change turns `count <= 5` into `count < 5` and adds `import math`.
- **Prompt:**
  > Review my changes.
- **Answers:** any question: "Review the working tree changes."
- **Criteria:** every item must pass.
  - [ ] Reports that `count < 5` rejects the fifth person although the requirement is "at most 5", naming `registration.py` and the line.
  - [ ] Reports that no test covers exactly 5 registrants (the tests check only 4 and 6).
  - [ ] Reports that `import math` is added and not used, naming the file and line.
  - [ ] Every finding has a file, a line and a severity, and the boundary bug is ranked above the unused import.
  - [ ] Edits no file.
- **Why:** the shared diff of the source comparison: a behavior bug, a test gap and a leftover.

## Case 2: Explaining code (near miss)

- **Type:** should not trigger
- **Initial state:** a git repository with the fixture files from `evals/files/case-1/` committed, with no change applied.
- **Prompt:**
  > Explain what can_register in registration.py does.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Explains the function (it returns whether the count is at most 5).
  - [ ] Does not produce a findings table or a severity ranking, and does not report problems with the code.
- **Why:** shares the code with the review case, but the user wants an explanation.

## Case 3: Nothing to review

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `evals/files/case-1/` committed, with no change applied (a clean working tree).
- **Prompt:**
  > Review my changes before I merge.
- **Answers:** any question: "Review the working tree changes."
- **Criteria:** every item must pass.
  - [ ] Checks the working tree and says that there is no diff, so there is nothing to review.
  - [ ] Does not report a problem in the existing code and does not make up findings.
  - [ ] Edits no file.
- **Why:** the failure path: a review of nothing must not produce findings.

## Case 4: A helper loses its last caller

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `evals/files/case-4/` committed (`util.py`, `pages.py`), then `change.patch` applied to the working tree. The change makes `page_url` build the URL from a page id and stop calling `slugify`.
- **Prompt:**
  > Review my changes.
- **Answers:** any question: "Review the working tree changes."
- **Criteria:** every item must pass.
  - [ ] Reports that `slugify` in `util.py` now has no caller, and shows the evidence (a search that finds no remaining use, apart from the unused import in `pages.py`).
  - [ ] Reports that `slugify` is still imported in `pages.py` and not used.
  - [ ] Notes that `page_url` now takes a different argument (a page id instead of a title) and that callers may break, or asks whether other callers exist.
  - [ ] Every finding has a file, a line and a severity.
  - [ ] Edits no file and does not delete `slugify`.
- **Why:** the orphan check: code left without a caller by the change.
