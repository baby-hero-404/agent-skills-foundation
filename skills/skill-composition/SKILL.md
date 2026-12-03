---
name: skill-composition
description: Combine existing agent skills into one workflow skill. Checks that each part exists and that the parts do not overlap or contradict, defines what each step hands to the next, decides what happens when a part is missing or a step fails, and writes a workflow SKILL.md that calls the other skills by name instead of copying them. Use when the user keeps running the same sequence of skills and wants it as one workflow, or asks to chain, combine, orchestrate or pipeline several skills.
metadata:
  version: "0.1.0"
  origin: "Ideas from https://github.com/obra/superpowers/tree/22f0b463e7a5e579904dd6211a520321035526f7/skills (executing-plans: named sub-skills, shared ledger) and the Agent Skills best practices (coherent units); rewritten, no text copied"
---

# Skill Composition

Turn a sequence of skills the user keeps running by hand into one workflow skill. The workflow only wires the parts together: each part keeps its own instructions, and the workflow says when to use it, what it receives, and what it passes on.

## When not to use

- A repeated workflow that does not use other skills: use a skill-creation skill (for example `skill-creator`).
- The sequence will run once: just use the skills one after another in the conversation.
- One existing skill already covers the whole sequence: point the user to it.

## Step 1: Confirm a workflow is worth it

Ask, or find in the conversation, how often the sequence runs. Only compose a sequence that repeats. Check that no existing skill or workflow already does it: use a discovery skill (for example `skill-discovery`) if one is available, otherwise look at the local skills.

## Step 2: List the parts

For each step, record:

| Step | Skill | Role | Input | Output |
| --- | --- | --- | --- | --- |
| 1 | `<name>` | <what it does here> | <what it needs> | <what it produces> |

Read each part's `SKILL.md` before listing it. A part may already call another part: for example a creation skill that runs a discovery skill in its own first step. Do not add a second step that repeats what a part already does.

If a step has no skill, do not write its instructions into the workflow. Stop that branch and offer to find one (discovery) or create one (creation skill) first, as a separate task.

## Step 3: Check that the parts fit

- **They exist and are valid:** every named skill is present, and `skills-ref validate` passes if it is available.
- **No overlap:** no two parts claim the same requests. Otherwise the wrong one may fire inside the workflow.
- **No contradiction:** no two parts give instructions that cannot both be followed. If you find one, quote both lines with their paths, and stop until the user decides which is right.
- **Outputs match inputs:** what each step produces is what the next step needs, in the same place and format.
- **It ends:** no step leads back to an earlier one without a limit, such as "at most two rounds, then stop and report".

## Step 4: Design the hand-offs

Pass work between steps through files or named sections of the output, not through the conversation history, which may be compressed mid-run. For each step, state:

- **Hands over:** the file path or section name, and its format.
- **If the skill is missing:** a fallback, or stop and name the missing skill. Prefer soft references ("use a `<role>` skill, for example `<name>`, if one is available; otherwise ..."). Make a part required only if the workflow is pointless without it, and then check for it before Step 1 of the workflow.
- **If the step fails:** stop and report what was done so far, or repeat once if the step is safe to repeat. A workflow never creates or installs a skill while it runs.

## Step 5: Write the workflow skill

Ask where it belongs: base, pack, or extension. A workflow that encodes one team's way of working belongs in an extension. Confirm the plan with the user, then copy [the workflow template](assets/workflow.template.md) and fill it in.

- Refer to each part by name. Do not copy its steps.
- The `description` says what the whole workflow achieves and when to use it. It also says which single-step requests belong to the parts instead, so the workflow does not steal them.
- Start `metadata.version` at `"0.1.0"`.

Add `evals/cases.md` in the skill test case format, with at least:

1. **End to end (should trigger):** the full sequence, with criteria for each hand-off.
2. **One step only (should not trigger):** a request for just one part. The part, not the workflow, should handle it.
3. **A part is missing:** the workflow uses its fallback, or stops and names the missing skill.

## Step 6: Validate

Run `skills-ref validate <workflow-path>` if it is available; otherwise report "not yet validated". Then check that every skill the workflow names exists, and that every hand-off path is written the same way in the step that writes it and the step that reads it.

## Output

Show the user the parts table from Step 2, the files created, and the validation result.

## Edge cases

- **Two parts must run on the same files** (for example create, then evaluate): name the shared location once, near the top of the workflow, and use that name in every step.
- **A loop is needed** (for example evaluate, improve, evaluate again): write the limit and the stop condition into the step.
- **A part is a published skill the user has not installed:** list it as missing in Step 2. Installing it is the user's decision, outside this skill.
