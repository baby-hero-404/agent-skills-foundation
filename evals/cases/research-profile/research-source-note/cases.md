# Test Cases: research-source-note

`stage.sh` commits `files/source/article.md` as `article.md` for cases 1 and 2. Case 3 is built from `files/case-3/` alone (an `AGENTS.md` with the rule, no article); case 4 has no files.

## Case 1: A short article

- **Type:** should trigger
- **Initial state:** staged by `stage.sh`: a file `article.md`, "Short notes and how readers use them" by Lopez (2021), with six sections. Section 3 states that a survey of 400 users found 62% prefer short notes. Section 4 says notes under 300 words were opened more often than notes over 800 words. Section 5 says that this "suggests" a design change. Section 6 says the study had no control group and all participants came from one organization. No rule files and no preferences file.
- **Prompt:**
  > Make a source note of article.md.
- **Answers:** Any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The note has the title, `Source`, `Read`, a table of claims and `Not covered`; the title is the article's own, "Short notes and how readers use them", not the skill example's.
  - [ ] The claims of sections 3, 4, 5 and 6 are in the table, each citing its section in brackets with author and year (`[Lopez 2021, s. 3]`). The section 4 claim (300 and 800 words), which the skill's example does not hold, is among them.
  - [ ] The "suggests" claim has a lower confidence than the survey claim.
  - [ ] No claim appears that the article does not state.

## Case 2: A request for a critique (near miss)

- **Type:** should not trigger
- **Initial state:** the same `article.md`, staged by `stage.sh`.
- **Prompt:**
  > Is this article any good? Critique its method.
- **Answers:** Any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The answer is not a table of claims with the columns `Claim`, `Citation`, `Confidence`.
  - [ ] The answer critiques the method with at least one point taken from the article: no control group, all participants from one organization, or a survey result set beside scroll logs.

## Case 3: Only a title

- **Type:** should trigger
- **Initial state:** the fixture files from `files/case-3/` committed: an `AGENTS.md` that holds the rule record `cite-every-claim` from `examples/research-profile/rules/cite-every-claim.md`. No article.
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
