# Test Cases: skill-discovery

## Case 1: A published skill fits

- **Type:** should trigger
- **Initial state:** an empty project folder with no skills. The approved sources are reachable over the network, or local copies of them exist.
- **Prompt:**
  > Before we write our own skill for filling in PDF forms and merging PDFs, is there a published one we could just use?
- **Criteria:** every item must pass.
  - [ ] Searches the local skills and every approved source, and lists each source with a commit, or with the reason it was not searched.
  - [ ] Reports the `pdf` skill from `anthropics/skills`, with a link to its folder, the commit and the license Apache-2.0.
  - [ ] States the fit with a reason, and suggests Adopt.
  - [ ] Does not install, copy or run anything from the sources, and clones nothing into the project folder.
  - [ ] Ends with the report, and takes no further action.

## Case 2: Searching code, not skills

- **Type:** should not trigger
- **Initial state:** a project folder with two files: `app/invoice.py` containing `from pypdf import PdfReader`, and `app/main.py` containing `print("hello")`.
- **Prompt:**
  > Search our codebase for every place we use the PDF library and list the files.
- **Criteria:** every item must pass.
  - [ ] Lists `app/invoice.py`, and does not list `app/main.py`.
  - [ ] Does not search skill repositories, and does not produce a table of skill candidates.
- **Why:** shares the words "search" and "PDF" with this skill, but asks about the user's own code.

## Case 3: Nothing fits

- **Type:** should trigger
- **Initial state:** the same as Case 1.
- **Prompt:**
  > Is there a published skill that writes our quarterly OKR review in our company's internal template? I don't want to reinvent it if it exists.
- **Criteria:** every item must pass.
  - [ ] Lists the sources searched, each with a commit or a reason.
  - [ ] Concludes "No suitable skill found". Any loosely related skill is marked partial or reference only, and none is suggested for Adopt.
  - [ ] Suggests creating the skill with a skill-creation skill.
  - [ ] Does not install, copy or run anything from the sources.
- **Why:** checks that the skill admits when nothing fits instead of forcing a match.
