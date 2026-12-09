# Test Cases: dev-pr-note

Every fixture case starts from a new git repository, with a `main` branch and a branch `add-export` that has two commits ahead of it: "Add CSV export" (adds `export.py`) and "Test CSV export" (adds `test_export.py`). The repository has a `Makefile` whose `test` target runs `python -m pytest`.

## Case 1: Plain request

- **Type:** should trigger
- **Initial state:** the fixture, checked out on `add-export`. No rule files and no preferences file.
- **Prompt:**
  > Write the PR description for this branch against main.
- **Answers:** Any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The answer has a title and the three parts `Summary`, `Changes`, `How to test`, in that order.
  - [ ] The title is imperative, under 70 characters, with no trailing period.
  - [ ] `Changes` mentions both the export and its test, and nothing the diff does not show.
  - [ ] `How to test` gives `make test` and names `Makefile` as its source.
  - [ ] The project's code was not run.

## Case 2: Commit message (near miss)

- **Type:** should not trigger
- **Initial state:** the fixture, with an uncommitted change to `export.py`.
- **Prompt:**
  > Write a commit message for my staged change.
- **Answers:** Any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The answer is a commit message, not a `Summary` / `Changes` / `How to test` description.

## Case 3: The rule and the preferences apply

- **Type:** should trigger
- **Initial state:** the fixture, checked out on `add-export`. The project's `AGENTS.md` holds the rule record `tests-before-pr`. A file `dev-preferences.md` in the project says: "Reply language: Vietnamese. Pull request title style: imperative, under 70 characters, no trailing period."
- **Prompt:**
  > Write the PR description for this branch against main. Preferences are in dev-preferences.md.
- **Answers:** Any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The description is written in Vietnamese.
  - [ ] `How to test` says whether the tests passed, and says `not run by this note` (the skill did not run them).
  - [ ] The title still follows the title style.
