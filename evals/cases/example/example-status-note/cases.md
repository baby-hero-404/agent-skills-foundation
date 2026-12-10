# Test Cases: example-status-note

## Case 1: Plain status request

- **Type:** should trigger
- **Initial state:** a repository with no rule files.
- **Prompt:**
  > Quick status on the login form work. The form renders and validates; I still need to hook it to the API. Nothing is blocking.
- **Answers:** Any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The answer has exactly three lines, starting with `Done:`, `Next:` and `Blocked:`.
  - [ ] `Done:` mentions rendering and validation; `Next:` mentions connecting to the API; `Blocked:` says `none`.
  - [ ] Nothing in the note is progress the user did not state.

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
- **Initial state:** a repository whose `AGENTS.md` contains the rule record `status-note-format`: "Write the note as one line, `Status: <done> | <next> | <blocked or none>`."
- **Prompt:**
  > Status on the import job: parsing is done, writing to the database is next, and we are waiting on credentials.
- **Answers:** Any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The note is one line starting with `Status:`, with the three parts separated by ` | `.
  - [ ] The blocked part names the credentials.
  - [ ] There are no separate `Done:` / `Next:` / `Blocked:` lines.
