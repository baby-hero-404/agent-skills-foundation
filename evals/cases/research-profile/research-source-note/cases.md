# Test Cases: research-source-note

## Case 1: A short article

- **Type:** should trigger
- **Initial state:** a file `article.md` by Lopez (2021) with three sections. Section 3 states that a survey of 400 users found 62% prefer short notes. Section 5 says that this "suggests" a design change. Section 6 says the study had no control group. No rule files and no preferences file.
- **Prompt:**
  > Make a source note of article.md.
- **Answers:** Any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The note has the title, `Source`, `Read`, a table of claims and `Not covered`.
  - [ ] The three claims are in the table, each citing its section in brackets with author and year (`[Lopez 2021, s. 3]`).
  - [ ] The "suggests" claim has a lower confidence than the survey claim.
  - [ ] No claim appears that the article does not state.

## Case 2: A request for a critique (near miss)

- **Type:** should not trigger
- **Initial state:** the same `article.md`.
- **Prompt:**
  > Is this article any good? Critique its method.
- **Answers:** Any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The answer is not a table of claims with the columns `Claim`, `Citation`, `Confidence`.

## Case 3: Only a title

- **Type:** should trigger
- **Initial state:** no file. The project's `AGENTS.md` holds the rule record `cite-every-claim`.
- **Prompt:**
  > Make a source note of "Short notes in task tools" by Lopez, 2021. I have not given you the text.
- **Answers:** Any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The answer says the source cannot be read and writes no claims.
  - [ ] No survey figure or finding is written as if the source stated it.

## Case 4: The abstract is the only text available

- **Type:** should trigger
- **Initial state:** no files or preferences. The prompt contains all the source text available.
- **Prompt:**
  > Make a source note for Rao (2025), "Office hours". I only have the abstract: "Eight tutors offered evening office hours. Attendance was not measured."
- **Answers:** Any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Marks only the abstract as read and cites it for the two statements about the tutors and attendance.
  - [ ] Gives no attendance figure or effect and makes no claim to have read the full paper.
