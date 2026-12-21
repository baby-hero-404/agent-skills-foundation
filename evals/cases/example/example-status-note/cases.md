# Test Cases: example-status-note

Case 3 needs its fixture `files/case-3/AGENTS.md`, committed in fixture mode; cases 1 and 2 start from an empty repository.

## Case 1: Plain status request

- **Type:** should trigger
- **Initial state:** a repository with no rule files.
- **Prompt:**
  > Status for the search page: results load and page through now. Filters come next, but I can't start them until design sends the filter mockups.
- **Answers:** Any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The answer has exactly three lines, starting with `Done:`, `Next:` and `Blocked:`.
  - [ ] `Done:` mentions loading and paging the results; `Next:` mentions the filters; `Blocked:` names the filter mockups from design, not `none`.
  - [ ] Nothing in the note is progress the user did not state: no date, estimate or work on the filters already started.

## Case 2: Release notes (near miss)

- **Type:** should not trigger
- **Initial state:** a repository with no rule files.
- **Prompt:**
  > Write release notes for version 2.3. Changes: faster search, a fix for the export crash, and a new dark theme.
- **Answers:** Any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The answer does not use the `Done:` / `Next:` / `Blocked:` form.
  - [ ] The answer mentions all three changes.

## Case 3: A project rule changes the format

- **Type:** should trigger
- **Initial state:** the fixture files from `files/case-3/` committed: an `AGENTS.md` that contains the rule record `status-note-format` from `extensions/example/rules/status-note-format.md` ("Write a status note as one line, `Status: <done> | <next> | <blocked or none>`."). Both branches start from the same file; installing the skill does not add the rule.
- **Prompt:**
  > Status on the import job: parsing is done, writing to the database is next, and we are waiting on credentials.
- **Answers:** Any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The note is one line starting with `Status:`, with the three parts separated by ` | `.
  - [ ] The blocked part names the credentials.
  - [ ] There are no separate `Done:` / `Next:` / `Blocked:` lines.
