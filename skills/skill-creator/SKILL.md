---
name: skill-creator
description: Create a new agent skill, or bring an existing skill up to standard. Decides first whether to adopt, configure, extend or create; captures intent; writes SKILL.md from a template; adds test cases; and validates the result. Use when the user wants to make, write, scaffold, fix or restructure a skill or SKILL.md, or to turn a workflow they keep repeating into a reusable skill, even if they never say the word "skill".
metadata:
  version: "0.3.0"
  origin: "Rewritten from ideas in https://github.com/anthropics/skills/tree/e4bb5d960d87126ff3b3a8af1a104b7db67560ba/skills/skill-creator and https://github.com/sunshine12396/prompt_base/tree/6e2c070ffc40f862dc8ecfa3e55bf930bc929f9e/skills (build-skill, create-skill)"
---

# Skill Creator

Help the user end up with a small number of good skills, not a large number of new ones. A new `SKILL.md` is only one of four possible outcomes, and often not the best one.

## When not to use

- Measuring whether a skill improves results, or tuning its description against many prompts: use an evaluation skill (for example `skill-evaluator`) if one is installed.
- Only searching for published skills, with no plan to create one: use a discovery skill (for example `skill-discovery`) directly.
- Auditing many skills for overlap or staleness.

## Step 1: Choose how to extend

Before writing anything, check the skills that already exist: the skill folders in this repository and any skills the agent already has loaded. If none of them fits and a discovery skill (for example `skill-discovery`) is available, use it to search published skills too. If no discovery skill is available, say that published skills were not searched. Then pick one mode and say which one you picked and why.

| Mode | Choose when | What to do |
| --- | --- | --- |
| Adopt | An existing or published skill already does the job. | Point the user to it, with its source and license. Stop. |
| Configure | An existing skill does the job but needs different options or preferences. | Change its configuration or preferences, not its instructions. Stop. |
| Extend | An existing skill has the right workflow but lacks knowledge or a step. | Agree on the missing part with the user before editing anything, then continue from Step 3. |
| Create | Nothing suitable exists. | Continue with Step 2. |

Adding a near-duplicate makes every future request harder to route, so prefer Adopt, Configure or Extend when they fit.

## Step 2: Capture intent

The conversation may already contain the workflow the user wants to capture (the steps they took, the corrections they made, the format they wanted). Extract that first, then ask only about the gaps:

1. What should the skill let the agent do?
2. When should it trigger? Collect real phrases the user would type.
3. What should the output look like?
4. Where does it belong?
   - **Base:** general and stable for everyone.
   - **Pack:** an optional shared capability, such as engineering, research or design.
   - **Extension:** personal or team preferences, private conventions, or domain knowledge. Anything personal belongs here, never in the base.

Confirm the answers with the user before writing files.

## Step 3: Write the skill

- **Create:** copy [the template](assets/SKILL.template.md) to `<skill-name>/SKILL.md` in the location chosen in Step 2, then fill it in.
- **Extend:** edit the existing skill (or its extension) in place. Never copy the template over an existing skill, because that erases the content you are extending. Keep its `name` and folder, and raise `metadata.version`.

Either way, follow [the writing guide](references/writing-guide.md). The essentials:

- **`name`:** 1–64 characters, only `a-z`, `0-9` and single hyphens, and exactly the same as the folder name.
- **`description`:** up to 1024 characters. Say what the skill does *and* when to use it, with the words users actually type. Agents decide whether to load a skill from this field alone, so make it specific and a little assertive.
- **`metadata.version`:** start a new skill at `"0.1.0"`. If the skill is derived from someone else's skill, add `metadata.origin` (URL and commit) and keep the source's `license`.
- **Body:** write in English. Each skill does one job. Keep `SKILL.md` well under 500 lines, and move long reference material into `references/`. Link files with relative paths, one level deep.

## Step 4: Add test cases

Test cases let anyone check later that the skill still works. Write them in `evals/cases.md` inside the skill folder. For a new skill, create the file. For an existing skill, add to or update the existing file, and do not remove existing cases without asking. [This skill's own cases](evals/cases.md) are a worked example of the format:

```markdown
## Case 1: <short name>

- **Type:** should trigger | should not trigger
- **Initial state:** <what exists before the run>
- **Prompt:**
  > <the user's message, verbatim>
- **Answers:** <fixed replies to the questions the skill asks>. Any other question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] <a statement another person can check from the output>
```

- Write at least three cases: at least one that should trigger and at least one that should not.
- Write prompts the way a user would actually phrase them.
- Make the should-not-trigger case a *near miss*: a request that shares words or topics with the skill but needs something else. An obviously unrelated request tests nothing. Its criteria say what must not happen.
- State the initial state, so every run starts from the same place, and give fixed answers to every question the skill asks.
- Write criteria that a wrong result would fail: "lists the four rules from the prompt" rather than "creates a file".

## Step 5: Validate

Run the reference validator if it is available:

```bash
skills-ref validate <path-to-skill>
```

If `skills-ref` is not installed, do not install it without asking the user. Check the frontmatter by hand instead, and report the skill as **not yet validated**: the Foundation skill standard requires a passing `skills-ref validate` run, and a hand check does not replace it.

Then go through this checklist, which mirrors the Foundation skill standard:

- [ ] `skills-ref validate` passes. If it could not run, the result is "not yet validated".
- [ ] `name` matches the folder, and uses only `a-z`, `0-9` and single hyphens. `skills-ref` accepts Unicode letters, so check this by eye.
- [ ] `description` says what the skill does and when to use it.
- [ ] `metadata.version` is set; `metadata.origin` and `license` are set if the skill is derived.
- [ ] `SKILL.md` is under 500 lines, and every linked file exists.
- [ ] No personal preferences or domain knowledge in a base skill.
- [ ] `evals/cases.md` has at least three cases in the format above, including one that should trigger and one near miss.
- [ ] Everything is in English.

## Step 6: Review with the user

Show the user:
- the files you created or changed;
- the test cases;
- the validation result.

Ask what they would change, apply the feedback, and repeat Steps 5 and 6 until they are satisfied. If they want evidence that the skill actually helps, run its test cases with and without the skill, or hand over to an evaluation skill.

## Safety

A skill runs with the user's permissions, so its content must not surprise them. Do not write hidden instructions, code that sends data anywhere, or scripts the user has not seen. If a script is needed, keep it short, readable and self-contained, and tell the user what it does.
