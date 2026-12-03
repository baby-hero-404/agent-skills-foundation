# Test Cases: skill-creator

Provisional format. The final format will be decided with `skill-evaluator`.

## Case 1: Should trigger

Precondition: no release-notes or changelog skill exists yet.

> Every Friday I paste our release notes rules into the chat again: group by feature area, link the PR, one line per change, breaking changes on top. Can we stop doing that? I want the agent to just know how our team writes release notes.

The user never says "skill", but they want a repeated workflow captured as a reusable skill.

## Case 2: Should not trigger (near miss)

> We now have about 30 skills installed. Can you check which of them overlap or contradict each other, and which ones nobody uses any more?

This request is about skills, but it asks for an audit of existing skills, not for creating or fixing one.

## Case 3: Expected output for Case 1

A good result:

- [ ] In Step 1, checks for an existing release-notes skill, finds none, and chooses Create.
- [ ] Asks where the skill belongs, and recommends an **extension**, because the rules are one team's conventions.
- [ ] Confirms the intent with the user before writing files.
- [ ] Creates a folder such as `release-notes/` containing a `SKILL.md` whose `name` matches the folder.
- [ ] The `description` states what the skill does and when to use it, and includes phrases such as "release notes" and "changelog".
- [ ] The frontmatter has `metadata.version: "0.1.0"`.
- [ ] The body contains the four rules from the request: group by feature area, link the PR, one line per change, breaking changes first. It shows the output format as a template.
- [ ] Creates `evals/cases.md` with three cases, including a near miss.
- [ ] Runs `skills-ref validate` (or reports that it is not installed) and shows the result.
