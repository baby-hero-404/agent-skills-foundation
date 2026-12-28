---
name: skill-creator
description: Create or scaffold a skill, turn a repeated task into one, or bring SKILL.md up to standard with metadata, test cases and validation. Check existing options before building. For combining existing skills use skill-composition; for a failed evaluation use skill-improvement; for wording alone use writing-for-agents.
metadata:
  version: "0.9.8"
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

Before writing anything or choosing Create, inspect both the agent's available skills and the repository's skill folders. A skill found only in the repository still counts as available. Look for a discovery skill by name (`rg --files -g 'skill-discovery/SKILL.md'`); do not say none exists from memory.

- **A discovery skill is available:** hand off the capability request to that skill, or carry out its workflow inline. Open its `SKILL.md` and approved-source reference, then perform the applicable read-only searches. Reading the instructions alone, or listing local filenames, is not discovery. The user's request to create the skill does not skip this step. Do not propose new files until you have a discovery result with evidence, or the user has accepted proceeding without an unavailable search. When a local skill already fits, report Adopt with its path and stop. Once you search published sources, search every approved one, repositories and index, before you conclude: a fitting candidate in the first source does not end the search, because a later one may fit better. Then, if there is a suitable match, report Adopt with its source, commit and license, name any source you could not reach, and stop.
- **No discovery skill is available:** check the skill folders in this repository and the skills the agent has already loaded. Published skills were not searched, and the user must be told so. This is not a blocker: report it in the `Searched` line and go on to the mode choice and Step 2 in the same reply.

If a discovery skill is available and no local candidate fits, check its approved public sources before choosing Create. A working-directory restriction limits filesystem access; it does not make the user's search local-only. Skip published search only when the user limits the scope, the approved search cannot run, or the discovery workflow tells you to stop. Do not send project/private identifiers to an outside service without permission.

Only after those searches, pick one mode. Name no mode before the search ends, not even a first guess such as `Mode: Create`: a mode stated before the evidence is a choice the user may act on. A skill that the request names as the source of the new one is a candidate too: read its `SKILL.md` before you pick, and look for what keeps it from being used as it is or configured. Start the reply that reports the result with these lines:

```text
Mode: <Adopt | Configure | Extend | Create>, because <reason>.
Searched: <what you searched>. Not searched: <what you did not search, or "nothing">.
Source skill: <its path or URL> cannot be used as it is or configured, because <the step, dependency or rule in it that does not fit the request, and that no setting changes it>. (Only when a new skill is built from an existing one; otherwise leave this line out.)
```

For example: `Mode: Create, because no skill in this repository writes release notes.` and `Searched: skills/ in this repository and the loaded skills. Not searched: published skills, because no discovery skill is available.` Write the first two lines even when the request already implies the mode (such as "add a rule to skill X"): they show the user what you checked, and let them correct the choice before anything is written. The `Source skill` line needs its own reason, found in that skill: "this repository has no such skill" does not say why the source itself will not do. If nothing in it stands in the way, the mode is Adopt or Configure.

| Mode | Choose when | What to do |
| --- | --- | --- |
| Adopt | An existing skill, on this machine or from an approved source, already does the job. | Point the user to it, with its source, commit and license. Stop. Create a new skill only if the user turns it down. |
| Configure | A documented option or preference closes the gap. | Name the setting, its file and the value to use. Change only the configuration with permission. Stop. |
| Extend | An existing skill has the right workflow but lacks knowledge or a step, and is changed in place. | Agree on the missing part with the user before editing anything, then continue from Step 3. |
| Create | Nothing suitable can be adopted, configured or extended in place, including when a new skill is built from a source that stays unchanged. | Continue with Step 2. |

**A new copy or a change in place.** "Adapt" describes working from source material; it is not a fifth mode. A new skill at a destination that does not exist yet, built from a source that stays unchanged (for example a tool-neutral version of a vendor skill that requires a private API), is Create: resolve both paths and ask to write as Step 2 says. Changing an existing skill where it is is Extend. A path alone, "your choice" or a refusal never approves a write. If the destination already exists, do not copy the template over it; revisit the mode with the user. A skill that can be used as it is, or only needs configuration, is still Adopt or Configure: never use Create to skip the search.

**Plan the files for Create or Extend.** Separate judgment from repeatable checks before asking to write. Reuse an existing command if it already gives the exact result. For nontrivial parsing, counts or transformations that must always agree (for example ID checks and per-author counts), propose a small offline helper at `<skill folder>/scripts/<name>` with its inputs, output and failure behavior, and its test at `tests/<skill folder path>/<name>.test.sh` covering a success case and a failure case (for example missing or duplicate IDs; for a script with a gate, a step it refuses). Say in the proposal which exact result the test compares in each case, such as the expected counts or the error: “valid input passes” does not tell the user what is checked. Assign the exact checks to the helper and leave interpretation (for example relevance to a release) to the agent. If the workflow has steps whose order matters, state to keep, or a check that must pass before the next step, choose its form from "Process in scripts" in [the writing guide](references/writing-guide.md) and name that form in the proposal. List every needed file with its path in the proposal, not just `SKILL.md` and `cases.md`. A request for a plan only needs the same plan: go on to Step 2, or for Extend to the checkpoint below.

**Extend approval checkpoint.** For a new Extend request, the first turn is read-only, also when the request already names the rule and the file. Your proposal is these five lines. Pass them to the bundled checker, which only reads its input:

```bash
bash <folder of this skill>/scripts/plan-check.sh <<'PLAN'
Mode: Extend, because <what the existing skill already does and what it lacks>
Searched: <what you searched>. Not searched: <what you did not search, or "nothing">
Change: <the exact rule or step, as it will stand in the skill, and its section>
Version: <version now> to <higher version>
Files: <each file you will edit or add, with its path>
PLAN
```

`Version` is the `metadata.version` that `SKILL.md` has now and the one your edit will set (“none” when it has none yet). When `Files` holds a script, add the `Driver` line of Step 2, and with a driver its `Stops` line. Correct the lines until the checker prints `plan: ok`, and put them in your reply unchanged. When the user asked only for a plan, add how to test the change and stop there: do not ask to edit or run anything. Otherwise ask the user “May I apply this change?” and end the turn. If the script is missing or cannot run, report that and stop. Wait for the reply before changing the skill, bumping its version, or editing its cases. Use a prior approval only if it followed the same proposal. After approval, continue from Step 3, not Step 2. Do not build the source table of Step 3 at this checkpoint.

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

5. Where will the test cases go? Use the `cases dir:` returned by the evaluator's `scripts/isolate.sh paths <skill-path>` for the intended skill path if available. Otherwise ask for the cases directory. Do not default to a directory inside the skill: test cases belong outside the installed skill.

**Resolve the destination before asking to write.** A location is known only when the user's own message names it or leaves the choice to you, or, for the cases, when `isolate.sh paths` printed it. A path you picked yourself, however sensible (such as `.agents/skills/`), is still missing. Ask only for what is missing, both paths in one question if both are, and end the turn. Do not put a “Yes, use suggested paths and write” option on a location question. The reply that follows a location answer is the write question below, never the write.

**Then check the plan.** Every plan for a new skill has these lines, also when the user asks only for a plan. A line you cannot fill in is a question to ask first. Pass the lines to the bundled checker before you show them. It only reads its input, so a request that forbids writing files or running tests does not forbid it:

```bash
bash <folder of this skill>/scripts/plan-check.sh <<'PLAN'
Mode: Create, because <why nothing existing can be adopted, configured or extended>
Source skill: <its path or URL> cannot be used as it is or configured, because <what in it does not fit the request>
Skill: <path of SKILL.md>, from <the user's words that name the location or leave it to you>
Cases: <path of cases.md>, from <the user's words as above, or "isolate.sh paths">
Other files: <each script, test or fixture with its path, or "none">
Driver: progress is kept in <path of the state file>; its test refuses <the costly or irreversible step> while any one of these is missing: <every record, copy and check that step needs>
Used when: <the requests that trigger it>. Produces: <the output>.
Stops for the user's yes before: <each step of the new skill that deletes, overwrites or sends something, or "nothing">
PLAN
```

`Mode` and `Source skill` carry the choice of Step 1 into the plan; write `Source skill: none` when the new skill is not built from an existing one. `Driver` describes a script that holds the order of the steps or their state. When the listed scripts only compute or check, write `Driver: none, because <why>`; when no script is listed, leave the line out. Correct the lines until the checker prints `plan: ok`, go through the questions it prints, then put the lines in your reply unchanged and explain below them. If the script is missing or cannot run, report that and stop: do not check the lines by hand and do not ask to write.

**When the user asked only for a plan,** add how to test it and stop there. Do not ask to write or run anything.

**Otherwise ask to write.** End the turn with a separate “May I write these files?” question. A path-only answer or a delegation such as “your choice” does not approve writing. Proceed only after a user message explicitly approves writing at the proposed paths. If the user already approved that exact plan, apply it without asking again. If another file becomes necessary, get approval for the addition first. If the plan includes a script, ask in the same message whether you may also run its tests: approval to write a file is not approval to run it.

**An answer is a message from the user.** When a tool that asks questions returns only a status such as `accepted`, the question was sent, not answered. End the turn and wait; no answer is not a yes.

## Step 3: Write the skill

**Map the source knowledge first.** When Create or Extend works from source material (a skill being adapted, research notes, a reference document), build this table after the write is approved and before the first write. Without that approval, ask for it as Step 2 says and end the turn. Read every source file for it, including its `references/`, `assets/` and templates. The skill you edit in place and rules the user states in the conversation are not sources. Never change the source. Give each rule, step, definition or template its own row, even one that lives only in a reference file. Pass the table to the bundled checker, under the message in which the user approved the write, word for word:

```bash
bash <folder of this skill>/scripts/source-table.sh <source file or folder>... <<'TABLE'
Approved: "<the user's message that says yes to writing these files>"
| Unit | Source file | Decision | Where or why | Case |
| --- | --- | --- | --- | --- |
| <rule, step, definition or template> | <path of the source file> | <kept, changed or dropped> | <kept: SKILL.md, <section>; changed: SKILL.md, <section>: <how it differs from the source>; dropped: why> | pending |
TABLE
```

Write no file until it prints `source table: ok`. It refuses an `Approved` line without a yes, such as a path or “your choice”: ask then, and never put words there that the user did not write. It checks the columns, the cells and that every source file has a row; it cannot tell whether a rule inside a file was missed, so go through each file for that. If the script is missing or cannot run, report that and stop.

For dropped content that is personal or tied to one tool, suggest an extension in `Where or why`. With no source material, build no table.

- **Create:** copy [the template](assets/SKILL.template.md) to `<skill-name>/SKILL.md` in the location chosen in Step 2, then fill it in.
- **Extend:** after the approval checkpoint, edit the existing skill (or its extension) in place. Never copy the template over an existing skill, because that erases the content you are extending. Keep its `name` and folder, and set `metadata.version` to the new version of the approved `Version` line in the same edit.

Either way, follow [the writing guide](references/writing-guide.md). The essentials:

- **`name`:** 1–64 characters, only `a-z`, `0-9` and single hyphens, and exactly the same as the folder name.
- **`description`:** up to 1024 characters. Say what the skill does *and* when to use it, with the words users actually type. Agents decide whether to load a skill from this field alone, so make it specific and a little assertive.
- **`metadata.version`:** start a new skill at `"0.1.0"`. If the skill is derived from someone else's skill, add `metadata.origin` (URL and commit) and keep the source's `license`. This includes a tool-neutral copy of a vendor skill: take the repository URL and commit from the vendor's `metadata` and the license from its frontmatter.
- **Output format:** if the skill's output has a fixed shape, put a literal template with placeholders in the body (for example `- <change> ([#<PR>](<PR URL>))` under `## <Feature area>`). A concrete example can follow, but it does not replace the template: an example shows one case, the template shows every case.
- **Body:** write in English. Each skill does one job. Keep `SKILL.md` well under 500 lines, and move long reference material into `references/`. Link files with relative paths, one level deep.
- **Actions:** use the template's state check, result check and five stop conditions while drafting, including for Extend. Name the exact routine commands and limits. A named command does not bypass any other stop condition.

## Step 4: Add test cases

Use `<cases dir>/cases.md` at the location agreed before writing. For an existing skill, update its existing cases in place and do not remove any without asking. Add enough cases to reach at least three, in this format:

Use the evaluator's case-format reference when available. Start the file with `# Test Cases: <skill-name>`. Use unique, stable case numbers: append new cases rather than renumbering old ones. The `Type` line must contain exactly `should trigger` or `should not trigger`. Include at least one of each.

```markdown
## Case 1: <title>

- **Type:** should trigger
- **Initial state:** <fixture and available skills>
- **Prompt:**
  > <the user's request>
- **Answers:** <fixed replies, when needed>
- **Criteria:** every item must pass.
  - [ ] <a checkable outcome>
```

A near miss is a realistic request that shares words or topics with the skill but needs something else; give it `**Type:** should not trigger` and check what must not happen. Put its prompt in the same blockquote format. Store any fixture files alongside the cases under `files/case-<N>/`.

Write one observable check per criterion. Identify the output, file diff or trace event that decides it. Test against the starting fixture: do not fail a run for preserving forbidden text already there. Give fixed `Answers` for every required checkpoint, separately from the prompt; verify they reach the step being tested without revealing the expected result. When the plan stops for the user's yes before a step, one case refuses that step in its `Answers` and checks that it did not happen; a missing file or an existing destination does not test this. Put deterministic helper edge cases in script tests, not a separate model run per input.

If Step 3 built a source table, finish it now, because its places were plans made before the skill existed. Replace each `pending` with the case that checks that unit, or `no case yet`. Open the new skill and correct each place to the heading under which the unit now stands (a rule inside a numbered step is in `Steps`, not in a heading of the output template). Then run the checker with `--skill <folder of the new skill>` before the source paths, until it prints `final:`.

## Step 5: Validate

Check whether the reference validator is available (`command -v skills-ref`). If it prints a path, you must run it and show its real output; finding it and not running it is a failure:

```bash
skills-ref validate <path-to-skill>
```

If `skills-ref` is not installed, do not install it without asking the user. Check the frontmatter by hand instead, and report the skill as **not yet validated**: the Foundation skill standard requires a passing `skills-ref validate` run, and a hand check does not replace it.

Then go through this checklist, which mirrors the Foundation skill standard:

- [ ] `skills-ref validate` passes. If it could not run, the result is "not yet validated".
- [ ] `name` matches the folder, and uses only `a-z`, `0-9` and single hyphens. `skills-ref` accepts Unicode letters, so check this by eye.
- [ ] `description` says what the skill does and when to use it.
- [ ] No template placeholder is left (for example `<skill-name>` or `<Skill Title>`), except in literal output templates the skill is meant to contain.
- [ ] `metadata.version` is set. In Extend mode, it is the new version of the approved `Version` line: read it in the edited file.
- [ ] `metadata.origin` and `license` are set if the skill is derived.
- [ ] `SKILL.md` is under 500 lines, and every linked file exists.
- [ ] Ordered, stateful and must-be-checked steps use the lightest form from the writing guide's "Process in scripts" (B10), and no prose repeats what a script enforces.
- [ ] Each script follows B7 (writing guide). If the user approved running its tests, run them for success and failure in a temporary workspace and record the command and outcome; otherwise list them as not run. Never simulate a missing helper by hand.
- [ ] If the skill writes, runs, installs or sends anything: a step reads the current state before the first write, the last step checks the result and names its evidence, and a section says when to stop and ask. Check that section line by line against the template's five lines: a new dependency, a command the user did not give, an effect outside the workspace, a secret, an action that cannot be undone. Each needs its own line filled in for this skill; a line about pushing or tags does not cover dependencies or commands, a line that exempts a kind of command (read-only, inspection) does not cover commands the user did not give, and a line that lets the request which started the skill count as the yes is not a stop. If it creates something, it first looks for an existing one. A read-only skill still ends with a check that names its evidence. The template has a placeholder for each.
- [ ] No personal preferences or domain knowledge in a base skill.
- [ ] `cases.md` has at least three cases in the Step 4 format, including a near miss. When available, run `bash <evaluator folder>/scripts/isolate.sh cases <skill-path>` and require `complete:`; exit 0 alone is not enough. Otherwise check by hand and disclose that. Do not run a model to validate formatting.
- [ ] If Step 3 built a source table: the checker printed `final:`, every unit in each file has a row, each kept or changed unit is really in the section its row names (the checker only knows that the section exists), and the source is unchanged. Add a missing unit with its decision and reason before Step 6.
- [ ] Everything is in English.

## Step 6: Review with the user

Show the user:
- the files you created or changed;
- the test cases;
- the validation result;
- the source table exactly as the checker accepted it, not a shorter version, or `no source to map`.

Keep the table in this message. Save it to a file only at a path the user names, after looking at what that path already holds.

Ask what they would change, apply the agreed feedback, and repeat Steps 5 and 6 until they are satisfied. Only start or hand off a model evaluation when the user asks for it. A valid skill and passing script tests do not establish behavioral quality.

## Safety

Do not write hidden instructions or code that sends data elsewhere. Show any new script and explain its purpose. Before acting, ask about:

- Installing dependencies, including `skills-ref`.
- Commands not named by this skill or the user, including running a new helper or its tests.
- Writes outside the workspace, publishing or sending project information to a service.
- Reading or copying potential secrets (`.env`, keys, credentials) into a skill or its cases.
- Deleting or overwriting existing work, including replacing a user's skill with the template.
