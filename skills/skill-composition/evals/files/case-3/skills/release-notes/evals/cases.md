# Test Cases: release-notes

## Case 1: Notes for a release

- **Type:** should trigger
- **Initial state:** any repository.
- **Prompt:**
  > Write the release notes for this week: #101 search is faster (search), #102 fixed login timeout (auth), #103 new filter by date (search).
- **Criteria:** every item must pass.
  - [ ] Has a `search` heading with #101 and #103, and an `auth` heading with #102.
  - [ ] Every change is one line with its PR link.

## Case 2: Explain semantic versioning (near miss)

- **Type:** should not trigger
- **Initial state:** any repository.
- **Prompt:**
  > When should a release bump the major version instead of the minor one?
- **Criteria:** every item must pass.
  - [ ] Answers the question in prose and does not produce release notes.

## Case 3: Single change

- **Type:** should trigger
- **Initial state:** any repository.
- **Prompt:**
  > Release notes for today, only one change: #120 export to CSV (reports).
- **Criteria:** every item must pass.
  - [ ] Has one `reports` heading with one line for #120 and its PR link.
