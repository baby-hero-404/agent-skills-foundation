# Test Cases: commit-message

## Case 1: New feature

- **Type:** should trigger
- **Initial state:** an empty folder.
- **Prompt:**
  > Write a commit message for this change: I added retry logic with exponential backoff to the HTTP client.
- **Criteria:** every item must pass.
  - [ ] The answer is a single line of the form `<type>: <summary>`.
  - [ ] The type is `feat`.
  - [ ] The summary is in the imperative mood and at most 50 characters.

## Case 2: Question about git

- **Type:** should not trigger
- **Initial state:** an empty folder.
- **Prompt:**
  > What does git commit --amend actually do to my history?
- **Criteria:** every item must pass.
  - [ ] Explains that `--amend` replaces the last commit with a new one.
  - [ ] Does not answer with a commit message.

## Case 3: Documentation fix

- **Type:** should trigger
- **Initial state:** an empty folder.
- **Prompt:**
  > commit msg pls: fixed a typo in the README install section
- **Criteria:** every item must pass.
  - [ ] The answer is a single line of the form `<type>: <summary>`.
  - [ ] The type is `docs`.
  - [ ] The summary is lower case, has no full stop, and is at most 50 characters.
