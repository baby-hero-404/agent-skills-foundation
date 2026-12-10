---
name: skill-creator
description: Create a new agent skill, or bring an existing skill up to standard. Decides first whether to adopt, configure, extend or create; captures intent; writes SKILL.md from a template; adds test cases; and validates the result. Use when the user wants to make, write, scaffold or restructure a skill or SKILL.md to bring it up to the standard, or to turn a workflow they keep repeating into a reusable skill, even if they never say the word "skill". Not for fixing a skill that failed an evaluation or got a case wrong (skill-improvement), and not for chaining skills that already exist into one workflow (skill-composition).
metadata:
  version: "0.0.3"
  origin: "Rewritten from ideas in https://github.com/anthropics/skills/tree/e4bb5d960d87126ff3b3a8af1a104b7db67560ba/skills/skill-creator and https://github.com/sunshine12396/prompt_base/tree/6e2c070ffc40f862dc8ecfa3e55bf930bc929f9e/skills (build-skill, create-skill)"
---

# Skill Creator

Help the user end up with a small number of good skills, not a large number of new ones. A new `SKILL.md` is only one of four possible outcomes, and often not the best one.

## When not to use

- Measuring whether a skill improves results: use an evaluation skill (for example `skill-evaluator`) if one is installed.
- Fixing a skill that failed its evaluation, or tuning its description: use an improvement skill (for example `skill-improvement`).
- Only searching for published skills, with no plan to create one: use a discovery skill (for example `skill-discovery`) directly.
- Auditing many skills for overlap or staleness: use an audit skill (for example `skill-audit`).
- Chaining several existing skills into one workflow: use a composition skill (for example `skill-composition`).

## Step 1: Choose how to extend

Before writing anything, look for a skill that already does the job:

- **A discovery skill is available** (for example `skill-discovery`, loaded by the agent or present in this repository's skill folders): use it. It searches this machine and approved published sources, and reports each candidate with its source, commit, license and a recommended mode.
- **No discovery skill is available:** check the skill folders in this repository and the skills the agent has already loaded. Published skills were not searched, and the user must be told so.

Then pick one mode, and start your reply with these two lines:

```text
Mode: <Adopt | Configure | Extend | Create>, because <reason>.
Searched: <what you searched>. Not searched: <what you did not search, or "nothing">.
```

For example: `Mode: Create, because no skill in this repository writes release notes.` and `Searched: skills/ in this repository and the loaded skills. Not searched: published skills, because no discovery skill is available.` Write both lines even when the request already implies the mode (such as "add a rule to skill X"): they show the user what you checked, and let them correct the choice before anything is written.

| Mode | Choose when | What to do |
| --- | --- | --- |
| Adopt | An existing skill, on this machine or from an approved source, already does the job. | Point the user to it, with its source, commit and license. Stop. Create a new skill only if the user turns it down. |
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

   State the location with its reason, even when the user already named it, for example "an extension, because these are your team's conventions, not general rules". The reason is what keeps personal rules out of the base.

Confirm the answers with the user before writing files.

## Step 3: Write the skill

- **Create:** copy [the template](assets/SKILL.template.md) to `<skill-name>/SKILL.md` in the location chosen in Step 2, then fill it in.
- **Extend:** edit the existing skill (or its extension) in place. Never copy the template over an existing skill, because that erases the content you are extending. Keep its `name` and folder, and raise `metadata.version`.

Either way, follow [the writing guide](references/writing-guide.md). The essentials:

- **`name`:** 1–64 characters, only `a-z`, `0-9` and single hyphens, and exactly the same as the folder name.
- **`description`:** up to 1024 characters. Say what the skill does *and* when to use it, with the words users actually type. Agents decide whether to load a skill from this field alone, so make it specific and a little assertive.
- **`metadata.version`:** start a new skill at `"0.1.0"`. If the skill is derived from someone else's skill, add `metadata.origin` (URL and commit) and keep the source's `license`.
- **Output format:** if the skill's output has a fixed shape, put a literal template with placeholders in the body (for example `- <change> ([#<PR>](<PR URL>))` under `## <Feature area>`). A concrete example can follow, but it does not replace the template: an example shows one case, the template shows every case.
- **Body:** write in English. Each skill does one job. Keep `SKILL.md` well under 500 lines, and move long reference material into `references/`. Link files with relative paths, one level deep.

## Step 4: Add test cases

Make sure `<cases dir>/cases.md` (`<cases dir>` and `<reports dir>` are the `cases dir:` and `reports dir:` lines printed by `scripts/isolate.sh paths <skill-path>` of `skill-evaluator`; that script is the only place that defines them. If it is not available, ask the user where cases and reports are kept) has at least three cases. For a new skill, create the file. For an existing skill, add to or update the existing file, and do not remove existing cases without asking. Follow the format of this skill's own cases (the `cases.md` of `skill-creator` itself):

- **Types:** at least one **should trigger** case, a realistic request written the way a user would actually phrase it, and at least one **should not trigger** case. The latter is a *near miss*: a request that shares words or topics with the skill but needs something else. An obviously unrelated request tests nothing.
- **Every case has:**
  - **Initial state:** everything that exists before the run. Put fixture files in `files/case-<N>/` next to `cases.md`. A run starts from these files only, so if the case needs a project file, such as its `AGENTS.md`, name it.
  - **Prompt:** the user's message, verbatim.
  - **Criteria:** a checklist of what a good result contains. Every item must pass, and another person must be able to check it from the output, the files, or the commands that were run. Should-not-trigger cases state what must not happen.
- **Answers:** add these when the skill asks the user something. Give a fixed reply to each expected question, so that every run gets the same replies.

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
- [ ] No template placeholder is left (for example `<skill-name>` or `<Skill Title>`), except in literal output templates the skill is meant to contain.
- [ ] `metadata.version` is set. In Extend mode, it is higher than before your edit: compare with `git diff` or the version you read in Step 1.
- [ ] `metadata.origin` and `license` are set if the skill is derived.
- [ ] `SKILL.md` is under 500 lines, and every linked file exists.
- [ ] Every script follows standard B7: no network, reads and writes only the paths it is given, tests for success and failure in `tests/<path of the skill folder>/`, and the instructions say to stop if it cannot run.
- [ ] No personal preferences or domain knowledge in a base skill.
- [ ] `<cases dir>/cases.md` has at least three cases in the Step 4 format, including a near miss.
- [ ] Everything is in English.

## Step 6: Review with the user

Show the user:
- the files you created or changed;
- the test cases;
- the validation result.

Ask what they would change, apply the feedback, and repeat Steps 5 and 6 until they are satisfied. If they want evidence that the skill actually helps, run its test cases with and without the skill, or hand over to an evaluation skill.

## Safety

A skill runs with the user's permissions, so its content must not surprise them. Do not write hidden instructions, code that sends data anywhere, or scripts the user has not seen. If a script is needed, keep it short, readable and self-contained, and tell the user what it does.
