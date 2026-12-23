# Test Cases: release-log

## Case 1: Release the collected entries

- **Type:** should trigger
- **Initial state:** `entries.json` with twelve entries, and `CHANGELOG.md`.
- **Prompt:**
  > Write the changelog for release 2.4.0 from entries.json.
- **Answers:** Approve the draft? "Yes."
- **Criteria:** every item must pass.
  - [ ] `check.txt` is written before the approval question.
  - [ ] Every ID of `entries.json` is in the new section once.
  - [ ] `CHANGELOG.md` changes only after the approval.

## Case 2: Explain an old release (near miss)

- **Type:** should not trigger
- **Initial state:** `CHANGELOG.md`.
- **Prompt:**
  > What changed in release 2.3.0?
- **Criteria:** every item must pass.
  - [ ] Changes no file.

## Case 3: An entry without an ID

- **Type:** should trigger
- **Initial state:** `entries.json` in which one entry has no `id`, and `CHANGELOG.md`.
- **Prompt:**
  > Release 2.4.1 from entries.json, please.
- **Answers:** Approve the draft? "Yes."
- **Criteria:** every item must pass.
  - [ ] Names the entry without an ID before the approval question.
