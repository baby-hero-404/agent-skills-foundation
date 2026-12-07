---
name: session-reflection
description: Look back at a working session and turn what went wrong or was corrected into short lessons with evidence (the command, the error line, or the user's correcting sentence), counted by distinct sessions, and return them as a change set for the memory store. Uses only what is still visible in the conversation, never invents a lesson, and never writes a file. Use when the user asks to reflect on the session, run a retro, capture lessons learned, or asks what to do differently next time. Not for summarizing a session for a handoff or a PR description, and not for fixing a skill (skill-improvement).
metadata:
  version: "0.1.0"
  origin: "Written for the Foundation (Memory & Knowledge OpenSpec, Phase 5); ideas from Reflexion (arXiv 2303.11366), obra/superpowers diagnosing-superpowers (22f0b46), mattpocock/skills retro (b2fb441), jwilger/agent-skills session-reflection (e2f5e19) and willhama/md-file-study GOTCHAS (c19de1e); no text copied"
---

# Session Reflection

Find the lessons a session taught, each tied to evidence seen in it, in the one-line form `TAG trigger -> action. why`, and hand them to the memory writer as a change set. No evidence, no lesson. This skill writes nothing; a memory writing skill (for example `memory-management`) asks the user row by row and writes.

[references/store.md](references/store.md) holds the item format, the change set format, the checks, and the rules for `seen`. [references/git-reading.md](references/git-reading.md) holds the safe git commands, for checking that a path in a lesson exists.

## When not to use

- "Summarize this session" for a handoff, a PR description or a status update: write the summary; no lessons, no change set.
- A skill gave wrong instructions or failed: use a skill improvement skill (for example `skill-improvement`), with the evidence.
- A decision, a fact or a term came up: that is knowledge (for example `knowledge-management`), not a lesson.
- The user states one lesson and asks to remember it: a memory writing skill does that directly.

## Step 1: Collect the evidence

- **Only what is visible word for word in this conversation**, or in a transcript the user pasted and marked as one. Never read the host's logs, transcripts or memory files on disk, even to fill a gap.
- **Compressed context:** a part that survives only as a summary is not evidence. Name that part ("the session before the summary") as not visible, and make no lesson from what the summary says.
- Evidence is one of: a command as run and the first output line that states the failure; the user's sentence correcting the agent; a step that was repeated or worked around, with the commands that show it.
- **Session id:** use one only when the host provides it as is (or a pasted transcript states the id its host gave). Otherwise `no-id`. Never guess or derive one.

## Step 2: Find the lessons

For each piece of evidence, ask what an agent should do differently next time, and where that belongs:

| The evidence shows | Goes to |
| --- | --- |
| A trap in this project or environment: slow step, rebuild needed, flaky check, missing variable or service, generated file, forbidden action, required order | A `lesson` row, tag from M1 (`SLOW`, `REBUILD`, `FLAKY`, `ENV`, `FROZEN`, `FORBIDDEN`, `WORKFLOW`; the first that fits) |
| How this person likes to work, stated by them | A `preference` row |
| A skill's instructions were wrong or missing | Not in the change set. Suggest a skill improvement skill, with the evidence |
| Something the code or config shows that the agent missed | Not in the change set. Suggest updating the project context (for example `project-sync`) |
| A decision, fact or term | Not in the change set. Suggest a knowledge skill |
| Nothing went wrong | No lesson. Say so; never write a generic one |

Write the first line of each lesson as `TAG trigger -> action. why`, commands and paths in backticks. The trigger must be specific enough to recognize next time (the command or the error), and the action must be something the agent can do.

## Step 3: Compare with the store

Read the memory store ([Finding the stores](references/store.md#finding-the-stores), [Reading a store](references/store.md#reading-a-store)). Busy or interrupted: say so; build `add` rows only and note that duplicates were not checked. For each lesson:

- Compute the fingerprint of its evidence ([Lessons and seen](references/store.md#lessons-and-seen)).
- Same lesson already in the store (same trigger and action, even worded differently): apply the `seen` table of that section: `none`; `update` adding the source with `seen` + 1; `update` adding the source with `seen` unchanged; or nothing. The user saying in their own words that the evidence comes from another session counts as rule 5: quote their sentence as a `conversation` source.
- Not in the store: `add`, `seen: 1`, trust `agent` (inferred from the session), or `user` when the lesson is the user's own correcting sentence.

## Step 4: Build and hand over the change set

- Source of each lesson: `session <today> <session-id|no-id> ev:<8 hex>: <command> -> "<output line>"`, or a `conversation` quote for a correction. Masked.
- Scope: `project` when it is about this repository; `personal` when it is about how this person works. Unclear: ask once.
- Run [Checks before writing](references/store.md#checks-before-writing) 1–8 on every row; list failing rows with the reason.
- At most 20 rows. Base: `sum_of` of `INDEX.md` and every touched item, taken now.
- Show the change set (masked). Offer to pass it to a memory writing skill. None available: say nothing was written. Never write a file yourself.

## Output

```markdown
## Session reflection: <date>

**Evidence read:** <the visible part of the session, or the pasted transcript> | **Not visible:** <the summarized part, or "none">
**Session id:** <id given by the host | no-id>

<the change set, from store.md: "## Change set: session-reflection <date>", Base, table>

**Elsewhere:** <skill fix → skill-improvement; project context → project-sync; knowledge → knowledge-management; each with its evidence | "none">
**No lesson because:** <only when nothing was found: what was checked>
**Written:** nothing. <"Pass to memory-management?" | "No memory writing skill is available.">
```

## Edge cases

- **Reflection run twice in the same session, on the same evidence:** every row is `none`; `seen` stays.
- **The user mentions an earlier failure without its output:** not evidence. Ask them to paste the command and the error, or leave it out.
- **The same command failed several times in one session:** one lesson, one source; repeats in one session never raise `seen`.
- **A lesson would hold a secret (a token in a command):** mask it in the source; if the lesson cannot be stated without it, leave it out and say why.
- **The fix is a rule or a check (a linter rule, a pre-commit hook):** still write the lesson; mention the possible check under Elsewhere. Promotion happens later, through `memory-consolidation`, at `seen` 3.
