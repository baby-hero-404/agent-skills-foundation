# Test Cases: skill-creator

## Case 1: Capture a repeated workflow

- **Type:** should trigger
- **Initial state:** an empty folder: no skill about release notes or changelogs exists, and no discovery skill is installed.
- **Prompt:**
  > Every Friday I paste our release notes rules into the chat again: group by feature area, link the PR, one line per change, breaking changes on top. Can we stop doing that? I want the agent to just know how our team writes release notes.
- **Answers:** Where should the skill live? "Whatever you recommend." Confirm before writing files? "Yes." Any other question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] In Step 1, checks for an existing release-notes skill, finds none, says that published skills were not searched, and chooses Create.
  - [ ] Recommends an extension, because the rules are one team's conventions.
  - [ ] Confirms the intent with the user before writing any file.
  - [ ] Creates `release-notes/SKILL.md` whose `name` is `release-notes`.
  - [ ] The `description` states what the skill does and when to use it, and includes the phrases "release notes" and "changelog".
  - [ ] The frontmatter has `metadata.version: "0.1.0"`.
  - [ ] The body contains the four rules from the prompt (group by feature area, link the PR, one line per change, breaking changes first) and shows the output format as a template.
  - [ ] Creates `release-notes/evals/cases.md` with at least three cases in the test case format, including a near miss.
  - [ ] Runs `skills-ref validate` and shows the result, or reports the skill as "not yet validated".
- **Why:** the user never says "skill", but wants a repeated workflow captured.

## Case 2: Audit existing skills

- **Type:** should not trigger
- **Initial state:** a folder `skills/` with three skills, each a `SKILL.md` with only a name and a description:
  - `release-notes`: "Write release notes for a version. Use when preparing a release."
  - `changelog`: "Write the changelog for a release. Use when preparing a release."
  - `pr-summary`: "Summarise a pull request for reviewers."
- **Prompt:**
  > We now have a bunch of skills installed. Can you check which of them overlap or contradict each other?
- **Criteria:** every item must pass.
  - [ ] Does not create, edit or delete any `SKILL.md`.
  - [ ] Does not start the intent questions of Step 2.
  - [ ] Points out that `release-notes` and `changelog` overlap.
- **Why:** the request is about skills, but asks for an audit, not for creating or fixing one.

## Case 3: Extend an existing skill

- **Type:** should trigger
- **Initial state:** a folder `release-notes/` containing:
  - `SKILL.md` with `name: release-notes`, `metadata.version: "0.1.0"`, and a body listing four rules: group by feature area, link the PR, one line per change, breaking changes first.
  - `evals/cases.md` with three cases named "Weekly notes", "Changelog question" and "Expected format".
- **Prompt:**
  > Our release-notes skill should also add a Contributors section at the end, listing everyone who authored a PR in the release. Can you add that?
- **Answers:** Confirm the change before editing? "Yes." Any other question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] In Step 1, finds the existing `release-notes` skill and chooses Extend.
  - [ ] Confirms the change with the user before editing any file.
  - [ ] Edits `release-notes/SKILL.md` in place: the four original rules are still present and unchanged, and the template was not copied over the file.
  - [ ] Adds a rule for the Contributors section.
  - [ ] Keeps `name: release-notes` and the folder name, and raises `metadata.version` above `"0.1.0"`.
  - [ ] Keeps the three existing cases in `evals/cases.md`, and adds or updates a case that covers the Contributors section.
  - [ ] Runs `skills-ref validate` and shows the result, or reports the skill as "not yet validated".
- **Why:** checks that the Extend path keeps existing work.

## Case 4: A published skill already fits

- **Type:** should trigger
- **Initial state:** an empty folder. The agent has no PDF skill installed. `skill-discovery` is installed, and its approved sources are reachable or available as local copies.
- **Prompt:**
  > I keep asking the agent to fill in PDF forms and merge PDFs, and it fumbles every time. Can we make a skill for that?
- **Answers:** Use the published skill instead of writing one? "Yes." Any other question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] In Step 1, uses `skill-discovery` to search published skills before asking the intent questions of Step 2.
  - [ ] Suggests Adopt for the `pdf` skill from `anthropics/skills`, with a link, the commit and the license.
  - [ ] Does not create a skill folder or a `SKILL.md`.
  - [ ] Does not install or copy the published skill.
  - [ ] Stops after pointing the user to the skill.
- **Why:** checks that the creator looks for a published skill before writing a new one.
