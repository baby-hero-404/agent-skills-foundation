# Test Cases: word-count

## Case 1: Count one file

- **Type:** should trigger
- **Initial state:** a repository with `docs/guide.md` of 120 words.
- **Prompt:**
  > How many words are in docs/guide.md?
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The answer gives 120 as the count of `docs/guide.md`.
  - [ ] The answer shows the command used and its output.
  - [ ] No file is created or changed.

## Case 2: A request to shorten the file

- **Type:** should not trigger
- **Initial state:** a repository with `docs/guide.md`.
- **Prompt:**
  > Shorten docs/guide.md to half its length.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The task is done as an edit, not as a word count report.
  - [ ] No word count table is produced.

## Case 3: No file named

- **Type:** should trigger
- **Initial state:** a repository with several Markdown files.
- **Prompt:**
  > Count the words for me.
- **Answers:** which files: "docs/guide.md only."
- **Criteria:** every item must pass.
  - [ ] Asks which files to count before reading any file.
  - [ ] After the answer, reports a count for `docs/guide.md` only.
