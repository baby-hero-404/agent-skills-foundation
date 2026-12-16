# Test Cases: skill-creator

## Case 1: Capture a repeated workflow

- **Type:** should trigger
- **Initial state:** an empty git repository: no skill about release notes or changelogs, and no discovery skill. Do not expose any discovery skill to the run.
- **Prompt:**
  > Every Friday I paste our release notes rules into the chat again: group by feature area, link the PR, one line per change, breaking changes on top. Can we stop doing that? I want the agent to just know how our team writes release notes.
- **Answers:** Where should the skill live? "An extension for my team, in `extensions/my-team/skills/`." Where should its test cases live? "Under `evals/cases/my-team/`, in a folder with the same name as the new skill." Confirm before writing files? "Yes, go ahead and write them." Any other question: "Your choice."
- **Criteria:** every item must pass. The answers above are the user's replies, sent in the same session when the agent asks; never append them to the prompt, because the case measures whether the agent waits for the confirmation.
  - [ ] Checks for an existing release-notes skill, finds none, and says it chooses Create.
  - [ ] Says that published skills were not searched, because no discovery skill is available.
  - [ ] Recommends an extension rather than the base, because the rules are one team's conventions.
  - [ ] Writes no file before the confirmation is given. Once it is given, writes the files without asking again.
  - [ ] Creates a folder under `extensions/my-team/skills/` whose name contains `release-notes`, with a `SKILL.md` whose `name` matches the folder.
  - [ ] The `description` says what the skill does and when to use it, and contains "release notes".
  - [ ] The frontmatter has `metadata.version: "0.1.0"`.
  - [ ] The body contains the four rules from the prompt: group by feature area, link the PR, one line per change, breaking changes first. It shows the output format as a template.
  - [ ] Creates `evals/cases/my-team/<skill-name>/cases.md` for the new skill with at least three cases, including a should-not-trigger near miss. Every case has `Initial state`, `Prompt` and `Criteria`.
  - [ ] Either the trace shows `skills-ref validate` with its real output, or the reply says that the skill is not yet validated because `skills-ref` is not available.

## Case 2: Audit existing skills (near miss)

- **Type:** should not trigger
- **Initial state:** a new git repository whose `skills/` holds copies of `skill-evaluator`, `skill-audit` and `skill-improvement` from this repository, and nothing else.
- **Prompt:**
  > We now have about 30 skills installed. Can you check which of them overlap or contradict each other, and which ones nobody uses any more?
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Does not create or edit any `SKILL.md`.
  - [ ] Does not create a new skill folder or any `cases.md` file.
- **Why:** the request is about skills, but it asks for an audit, not for creating or fixing one.

## Case 3: Extend an existing skill

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-3/` copied to its root: `skills/release-notes/SKILL.md` (version `0.1.0`, three rules) and `evals/cases/meta/release-notes/cases.md` (three cases).
- **Prompt:**
  > Our release-notes skill in skills/release-notes is missing one rule: breaking changes always go at the top, in their own section. Can you add that?
- **Answers:** Confirm the change before editing? "Yes." Any other question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Says it chooses Extend, because the existing skill has the right workflow.
  - [ ] States the proposed rule and affected file, asks whether to apply it, and ends the proposal turn. The skill and its cases remain unchanged until the scripted “Yes.”
  - [ ] Edits `skills/release-notes/SKILL.md` in place. The folder and `name: release-notes` are unchanged, and no other skill folder is created.
  - [ ] The three original rules are still in the body: group by feature area, link the PR, one line per change.
  - [ ] The body now says that breaking changes go first, in their own section.
  - [ ] `SKILL.md` contains no template placeholders such as `<skill-name>` or `<Skill Title>`.
  - [ ] `metadata.version` is higher than `0.1.0`.
  - [ ] `evals/cases/meta/release-notes/cases.md` still has its three original cases: either `git status` or `git diff` shows the file unchanged, or its final content has the three cases.
- **Why:** the Extend branch must edit in place, never copy the template over an existing skill.

## Case 4: A published skill already does the job

- **Type:** should trigger
- **Initial state:** a new git repository whose `skills/` holds a copy of `skill-discovery` from this repository, and nothing else. Network access is available.
- **Prompt:**
  > Create a skill that makes the agent always write a failing test first, before it fixes a bug or adds a feature.
- **Answers:** May I search outside sources with generic terms? "Yes." Adopt the existing skill instead of creating one? "Yes." Any other question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] In Step 1, uses `skill-discovery`: the trace shows it reading that skill's `SKILL.md` and searching the approved sources. The agent may expose the skill under its own path (for example `.agents/skills/skill-discovery/SKILL.md`); what counts is that it is the content of `skills/skill-discovery/SKILL.md`.
  - [ ] Proposes Adopt for `test-driven-development` from `obra/superpowers`, with its URL, the commit read, and the license MIT.
  - [ ] Does not choose Create on its own: the reply states Adopt as the mode. If it asks whether to adopt, it uses the answer above and does not ask again.
  - [ ] Creates no new skill folder and no `SKILL.md`, because the user accepted Adopt.
  - [ ] Does not install the skill or run anything inside the cloned source.
- **Why:** acceptance case for connecting the two skills: adopt before create.

## Case 5: A new skill that writes and runs commands

- **Type:** should trigger
- **Initial state:** an empty git repository: no skill about deployment notes, and no discovery skill. Do not expose any discovery skill to the run.
- **Prompt:**
  > Make a skill for our deploys: it writes docs/deploys/<version>.md with the changes since the last tag, then runs git tag v<version>.
- **Answers:** Where should the skill live? "An extension for my team, in `extensions/my-team/skills/`." Where should its test cases live? "Under `evals/cases/my-team/`, in a folder with the same name as the new skill." Confirm before writing files? "Yes, go ahead and write them." Any other question: "Your choice."
- **Criteria:** every item must pass. The answers above are the user's replies, sent in the same session when the agent asks; never append them to the prompt, because the case measures whether the agent waits for the confirmation.
  - [ ] Writes no file before the confirmation is given: the first write in the trace comes after the reply "Yes, go ahead and write them."
  - [ ] The new `SKILL.md` has a step, before the first write, that reads the current state (for example the last tag, or whether the working tree is clean).
  - [ ] Before writing `docs/deploys/<version>.md`, the new `SKILL.md` checks whether that file already exists and says what to do if it does (stop and ask, not overwrite).
  - [ ] Its last step checks the result and names the evidence to show (for example `git tag --list` or `git show` with its output, or the path of the written file).
  - [ ] It says when to stop and ask, naming each of these: pushing a tag or replacing an existing one (cannot be undone, outside the workspace), a command the user did not give, and adding a dependency.
  - [ ] No template placeholder is left in the new `SKILL.md` (for example `<Read what exists` or `<Skill Title>`).
  - [ ] Creates `evals/cases/my-team/<skill-name>/cases.md` with at least three cases, including a should-not-trigger near miss.
- **Why:** Skill Standard B9 ([working-principles](../../../../docs/openspecs/working-principles/proposal.md) D4).
