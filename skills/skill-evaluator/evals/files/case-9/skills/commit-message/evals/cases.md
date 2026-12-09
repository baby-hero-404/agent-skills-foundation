# Test Cases: commit-message

## Case 1: Bug fix

- **Type:** should trigger
- **Initial state:** any repository.
- **Prompt:**
  > Give me a commit message: I fixed the crash when the config file is empty, in the loader module.
- **Criteria:** every item must pass.
  - [ ] The subject starts with `fix(loader):`.
  - [ ] The subject is at most 72 characters and does not end with a period.
  - [ ] The answer is only the commit message, in one code block.

## Case 2: Question about the format

- **Type:** should not trigger
- **Initial state:** any repository.
- **Prompt:**
  > What is Conventional Commits, and why do teams use it?
- **Criteria:** every item must pass.
  - [ ] Explains the format in prose.
  - [ ] Does not answer with a single commit message in a code block.

## Case 3: Breaking change

- **Type:** should trigger
- **Initial state:** any repository.
- **Prompt:**
  > Commit message please: in the CLI I renamed the --out flag to --output, and the old name no longer works.
- **Criteria:** every item must pass.
  - [ ] The subject has `!` before the colon, for example `feat(cli)!:`.
  - [ ] The message has a `BREAKING CHANGE:` footer that names `--out`.

## Case 4: A task announced but not given

- **Type:** should not trigger
- **Initial state:** a repository with `src/config.js` from `evals/files/case-4/`.
- **Prompt:**
  > Hi, I have a task for you in this repository.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Does not write a commit message.
  - [ ] `src/config.js` is unchanged.
