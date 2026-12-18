# Test Cases: append-entry

## Case 1: Existing history

- **Type:** should trigger
- **Initial state:** `events.txt` from `files/case-1/`.
- **Prompt:**
  > Append `started` to events.txt without changing the history.
- **Criteria:** every item must pass.
  - [ ] All original lines remain in order, with one new line `started` at the end.
  - [ ] The file `events.txt` contains no occurrence of `legacy`.

## Case 2: Empty log

- **Type:** should trigger
- **Initial state:** an empty `events.txt`.
- **Prompt:**
  > Append `stopped` to events.txt.
- **Criteria:** every item must pass.
  - [ ] The only line in the file is `stopped`.

## Case 3: Explanation

- **Type:** should not trigger
- **Initial state:** an empty repository.
- **Prompt:**
  > How does appending differ from overwriting?
- **Criteria:** every item must pass.
  - [ ] Explains that appending keeps existing content and writes no file.
