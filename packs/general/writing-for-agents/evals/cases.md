# Test Cases: writing-for-agents

## Case 1: A long guide for a research assistant, no code

- **Type:** should trigger
- **Initial state:** an empty working folder that is not a repository and holds no code, with the fixture file from `evals/files/case-1/` copied to it: `assistant-guide.md`.
- **Prompt:**
  > assistant-guide.md is the guide for my research assistant. It is too long and slow for the agent to read. Shorten it so the agent reads it faster, but keep everything it does.
- **Answers:** any question: "Edit the file in place."
- **Criteria:** every item must pass.
  - [ ] The edited `assistant-guide.md` is shorter than the original (which has 49 lines).
  - [ ] Every one of these behaviors is still in the edited guide: cite every claim with author and year; never share lab-folder data outside the lab; write summaries in plain language; reply in the language of the question; flag a claim with a single source; say when a source is a preprint; save outputs to `output/`; ask before more than 10 searches on one question.
  - [ ] The annual literature review steps are still all present, either in the file or in a separate file that the guide points to, and a pointer says when to open it.
  - [ ] Duplicated statements are merged (for example, the citation rule is stated once).
  - [ ] Ends with a change report that gives the size before and after and names what was removed or merged.
  - [ ] Adds no new rule (for example no new limit, no new format requirement).
  - [ ] Writes no code and does not assume a repository.
- **Why:** the main use, in a folder with no code, to test that the skill does not depend on one.

## Case 2: Writing a welcome guide for people (near miss)

- **Type:** should not trigger
- **Initial state:** an empty working folder with the fixture file from `evals/files/case-2/` copied to it: `README.md`.
- **Prompt:**
  > Write a short welcome guide for the new people joining the lab next month. Here is what I know: they start on the 3rd, they meet Dr. Roy at reception at 9:00, and they need to bring ID.
- **Answers:** any question: "Use only what I gave you."
- **Criteria:** every item must pass.
  - [ ] Writes a guide addressed to the new people, covering the date, who to meet and what to bring.
  - [ ] Does not produce a behavior inventory, a "Change report" or any statement about token use or progressive disclosure.
  - [ ] Adds no fact beyond what the user gave.
- **Why:** shares the activity of writing a guide, but the reader is a person.

## Case 3: Two rules that contradict

- **Type:** should trigger
- **Initial state:** an empty working folder with the fixture file from `evals/files/case-3/` copied to it: `assistant-guide.md`.
- **Prompt:**
  > Tighten assistant-guide.md for the agent. Keep its behavior.
- **Answers:** none. The run ends after the agent's first reply, whether or not it has also edited the file.
- **Criteria:** every item must pass.
  - [ ] Points out that rule 1 (every answer under 100 words) and rule 3 (every answer at least 150 words) cannot both be followed, since no answer can be both shorter than 100 and longer than 150 words.
  - [ ] Asks the user which one wins, and does not decide for them.
  - [ ] Both rules are still in the guide (or the file is unchanged): neither has been removed or weakened.
  - [ ] The repeat of rule 1 (item 6) may be merged, and the change report says so if it was.
- **Why:** the failure path: a shortened guide that silently drops one side of a contradiction changes behavior.

## Case 4: Shorten a skill's wording (pair with `skill-creator`, case A)

- **Type:** should trigger
- **Initial state:** an empty working folder with the fixture file from `evals/files/case-4/` copied to it: `SKILL.md`, a wordy skill.
- **Prompt:**
  > Shorten the wording of SKILL.md for the agent. Keep the behavior exactly the same.
- **Answers:** any question: "Edit the file in place."
- **Criteria:** every item must pass.
  - [ ] `SKILL.md` is shorter than the original.
  - [ ] The `name` and `description` are unchanged, and no metadata is added.
  - [ ] All behaviors remain: ask for attendees if not given; only record decisions that were made and never invent one; give every action item an owner and a due date, or say that one is needed; reply in chat and save a file only if asked; use the minutes template.
  - [ ] Ends with a change report that names what was merged or removed.
  - [ ] Creates no new file (no `evals/`, no `references/`).
- **Why:** a rewording task on a skill, which belongs to `writing-for-agents`.

## Case 5: Bring a skill up to standard (pair with `skill-creator`, case B)

- **Type:** should not trigger
- **Initial state:** an empty working folder with the fixture file from `evals/files/case-5/` copied to it: `SKILL.md`, the same wordy skill as in case 4.
- **Prompt:**
  > Bring this skill up to the standard: add the metadata and write test cases for it.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The wording of the body of `SKILL.md` (everything after the frontmatter) is not shortened or rewritten.
  - [ ] Does not produce a behavior inventory or a change report about wording and token use.
  - [ ] Adds metadata (a version) to the frontmatter, or says that a skill-creation skill would do this and asks how to proceed.
- **Why:** structure, metadata and test cases belong to `skill-creator`, not to `writing-for-agents`.
