---
name: skill-composition
description: Chain existing skills into a reusable workflow SKILL.md. Check compatibility, define handoffs, handle missing parts and failures, and call each skill by name. Use to compose, orchestrate or pipeline several skills, not to create a standalone skill or run a sequence once.
metadata:
  version: "0.6.2"
  origin: "Ideas from https://github.com/obra/superpowers/tree/22f0b463e7a5e579904dd6211a520321035526f7/skills (executing-plans: named sub-skills, shared ledger) and the Agent Skills best practices (coherent units); rewritten, no text copied"
---

# Skill Composition

Turn a sequence of skills the user keeps running by hand into one workflow skill. The workflow only wires the parts together: each part keeps its own instructions, and the workflow says when to use it, what it receives, and what it passes on.

## When not to use

- A repeated workflow that does not use other skills: use a skill-creation skill (for example `skill-creator`).
- The sequence will run once: just use the skills one after another in the conversation.
- One existing skill already covers the whole sequence: point the user to it.

## Stop points

Stop and wait for the user's reply at each of these. Do not go past one in the same reply, and write no file until every one that applies is cleared:

- **A step has no skill** (Step 2): name it, ask “Would you like me to find or create the missing skill first, as a separate task?” and end the turn. Do not just ask the user to provide the skill.
- **Two parts contradict each other** (Step 3): reply with these lines, then ask which directive should win. A paraphrase or a question without them does not count.
  `Contradiction 1: <path>:<line>: "<exact line>"`
  `Contradiction 2: <path>:<line>: "<exact line>"`
  `Description overlap: <the user request both descriptions claim, or "none">, <both paths>`
- **The destination is unknown** (Step 5): ask where the workflow should live and end the turn. A suggested location is not a chosen location.
- **The plan is not confirmed** (Step 5): once the destination is known, show the parts and both paths, then wait for explicit permission to write.
- **Anything beyond writing the workflow and its cases:** stop and ask before installing a tool or a missing part (a new dependency), running a command that neither the user nor this skill names (a part's own scripts included), writing outside the workspace, reading or copying a file that may hold a secret (`.env`, keys, credentials), or overwriting an existing workflow or cases file, which cannot be undone.

## Step 1: Confirm a workflow is worth it

Only write a workflow for a sequence that repeats. When the user has already named the parts, inspect their fit in Steps 2–3 before asking about frequency, destination or cases. A blocking conflict matters even if the user intends to run the sequence only once. Check for an existing workflow before proposing a new one.

## Step 2: List the parts

For each step, record:

| Step | Skill | Role | Input | Output | If missing | If it fails |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | `<name>` | <what it does here> | <what it needs> | <path or section it produces> | <fallback, or stop> | <stop and report, or repeat once> |

Fill every cell. The first step's input is the user's request: say what it must contain (for example "the workflow to capture, and where the skill should live"). An output is a concrete path or a named section, taken from the part's own `SKILL.md` where it says where it saves its result (for example `<reports dir>/<YYYY-MM-DD>.md`), not a description such as "the report".

Read each part's `SKILL.md` before listing it, then search it for the names of the other skills the user wants to chain (`rg -n -i '<other skill name>' <part>/SKILL.md`). A part may already call another part: for example `skill-creator` runs a discovery skill in its own Step 1. When it does, list only the calling part. The called skill gets no row, and no step of its own in the workflow, even when the user did not name it.

If a step has no skill, follow the missing-part stop above. Do not write the workflow or the missing skill in this turn. A decline ends the task with no files written.

## Step 3: Check that the parts fit

Treat incompatible organization or ordering requirements as a contradiction whenever one named skill is asked to turn the preceding skill's deliverable into its own output. Different expected inputs do not make those constraints compatible. Only an explicit user choice can settle which rule wins or whether the workflow should produce two separate artifacts. At this checkpoint, run the exact-line lookup for both rules, then reply with a literal quote and path:line for each, state any description overlap, and ask which rule wins. Do not offer a technical workaround, design the handoff, or ask for a destination before that choice.

- **They exist and are valid:** every named skill is present, and `skills-ref validate` passes if it is available.
- **No overlap:** compare the descriptions before reading the body for contradictions. Identify the shared trigger from the descriptions, not just the artifact or rules they both mention. Otherwise the wrong skill may fire inside the workflow.
- **No contradiction:** check rules about the same output or hand-off. If they prescribe incompatible shapes, order or scope, stop before designing the workflow. Before writing the reply, search each actual file for its exact quoted words (`rg -n -F -- '<quote>' '<file>'`, or `grep -n -F`) and copy the line number from that command. Copy the verified line as `<path>:<line>: "<exact line>"`. Quoting only a short phrase, using a reference-relative offset or summarizing a rule is not evidence. Then name any overlap in the descriptions and ask which rule should win. Do not assume the user wants separate deliverables or a conversion.
- **Outputs match inputs:** what each step produces is what the next step needs, in the same place and format.
- **It ends:** no step leads back to an earlier one without a limit, such as "at most two rounds, then stop and report".

## Step 4: Design the hand-offs

Pass work between steps through files or named sections of the output, not through the conversation history, which may be compressed mid-run. For each step, state:

- **Hands over:** the file path or section name, and its format.
  For an evaluation step, run the evaluator's `scripts/isolate.sh paths --roots` now and write the printed `reports root:` value into the plan and the generated step, in `<root>/<namespace>/<skill-name>/<YYYY-MM-DD>.md`. Leave no literal `<reports root>` in the generated file. `<namespace>` and `<skill-name>` stay as runtime values and belong to the **input skill**, not the workflow. That is a pattern, not a filename to guess: `isolate.sh paths` prints directories only. The evaluator returns the exact report path when it finishes, including any same-day label. The generated step must say so, pass that returned path unchanged, and the improvement step reads that file.
- **If the skill is missing:** a fallback, or stop and name the missing skill. Prefer soft references ("use a `<role>` skill, for example `<name>`, if one is available; otherwise ..."). Make a part required only if the workflow is pointless without it, and then check for it before Step 1 of the workflow.
- **If the step fails:** stop and report what was done so far, or repeat once if the step is safe to repeat.

A workflow never creates or installs a missing *part* to work around a gap: a missing part is handled by the fallback above. This does not forbid a workflow whose purpose is to create skills. For example, a step that runs a creation skill on the user's request is an ordinary step.

## Step 5: Write the workflow skill

If the user did not give a destination, ask “Where should the workflow live?” and wait. You may recommend a layer; do not select a path. A workflow for one team's conventions belongs in an extension, not the base.

This workflow is an installable skill. **Before asking to write**, run the evaluator's `scripts/isolate.sh paths <skill-path>` with its proposed repository-relative skill directory. Use the printed `cases dir:` plus `/cases.md`. Do not use `paths --workflow`: that selects standalone tests of several skills. If the resolver is unavailable or prints `not a skill path of this layout`, ask the user for the cases directory. An unsupported destination does not invalidate the separate `paths --roots` result: keep that report root. Ask for a report root only if a step evaluates and the resolver is unavailable. Resolve both locations before asking to write. On any other resolver error, report it and stop.

Check whether a file already exists at either path; if one does, name it, because writing there is the overwrite stop point above. Show the parts table and both exact filenames, then ask “May I write this workflow and its cases?” Wait for an affirmative reply to that plan. A location answer does not approve writing, and neither does "your choice". If the user delegates a decision that changes the workflow (for example whether it evaluates automatically), put the default you chose in the plan as your proposal, and do not write it down as the user's choice. Only then copy [the workflow template](assets/workflow.template.md) and fill it in.

- Refer to each part by name. Do not copy its steps.
- The `description` says what the whole workflow achieves and when to use it. It also says which single-step requests belong to the parts instead, so the workflow does not steal them.
- Start `metadata.version` at `"0.1.0"`.

Write the skill test cases at the approved cases path. Include at least:

1. **End to end (should trigger):** the full sequence, with criteria for each hand-off.
2. **One step only (should not trigger):** a request for just one part. The part, not the workflow, should handle it.
3. **A part is missing:** the workflow uses its fallback, or stops and names the missing skill.

## Step 6: Validate

Compare the two files on disk with the approved paths and, when available, the resolver's `cases dir:` for the created skill. Check that every named skill exists, both sides of each hand-off agree on the artifact, and each loop (including a retry after improvement) states a maximum number of rounds and what happens at the limit. For evaluation, check both the dated pattern and the actual returned filename contract.

Run `skills-ref validate <workflow-path>` if it is available, and show its real output. Otherwise report exactly "not yet validated: `skills-ref` is not available"; saying only that the tool was not found leaves the user unsure whether the workflow is valid.

## Output

```markdown
## Workflow: <workflow-name> at <path>

<the parts table from Step 2, every cell filled>

**Files:** <path>/SKILL.md, <cases dir>/cases.md
**Validation:** <skills-ref output | not yet validated: `skills-ref` is not available>
```

## Edge cases

- **Two parts must run on the same files** (for example create, then evaluate): name the shared location once, near the top of the workflow, and use that name in every step.
- **A loop is needed** (for example evaluate, improve, evaluate again): write the limit and the stop condition into the step.
- **A part is a published skill the user has not installed:** list it as missing in Step 2. Installing it is the user's decision, outside this skill.
