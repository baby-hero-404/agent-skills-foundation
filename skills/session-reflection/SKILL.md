---
name: session-reflection
description: Run a retro or reflection on a working session and pick out what is worth keeping from it. A question about a whole session starts here, before any memory skill. Use visible commands, errors and corrections as evidence, count distinct sessions and propose a memory change set. Never write. For a continuation summary use handoff; for a failed skill use skill-improvement.
metadata:
  version: "0.2.4"
  origin: "Written for the Foundation (Memory & Knowledge OpenSpec, Phase 5); ideas from Reflexion (arXiv 2303.11366), obra/superpowers diagnosing-superpowers (22f0b46), mattpocock/skills retro (b2fb441), jwilger/agent-skills session-reflection (e2f5e19) and willhama/md-file-study GOTCHAS (c19de1e); no text copied"
---

# Session Reflection

Find the lessons a session taught, each tied to evidence seen in it, in the one-line form `TAG trigger -> action. why`, and hand them to the memory writer as a change set. No evidence, no lesson. This skill writes nothing; a memory writing skill (for example `memory-management`) asks the user row by row and writes.

**References.** Before Step 1, read these sections, and only these, in one command; never open a whole reference file:

`bash <this skill's folder>/scripts/store.sh read "store-core#The store script" "store-core#Project stores" "store-core#Items and the index" "store-core#Change sets" "store-core#Checks before writing" "store-core#Secrets and instruction-like lines" "store-core#Reading a store" "store-evidence#Lessons and seen" "git-reading#Files that may hold secrets" "git-reading#First checks" "git-reading#Read the configuration as data" "git-reading#Allowed commands" "git-reading#Never run" "git-reading#A folder that is not a git repository"`

Read more the same way only when the run needs it: `"store-core#The personal store"` (a personal store). Links into `references/` below point into these sections. [`scripts/store.sh`](scripts/store.sh) does the mechanical steps (the table in [The store script](references/store-core.md#the-store-script)); never copy its code into a command. Use only the git commands the `git-reading` sections allow. Its longer git steps are commands of [`scripts/git-read.sh`](scripts/git-read.sh): run it by its path, never copy its code into a command.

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

Find the store ([Finding the stores](references/store-core.md#finding-the-stores)) after extracting the evidence, not as a condition for extracting it. If no project store exists, propose an `add` row for each evidence-backed item with `seen: 1` for lessons. No store is created. If a store exists, read its snapshot as in [Reading a store](references/store-core.md#reading-a-store). Busy or interrupted: say so; build `add` rows only, note that duplicates were not checked, and do not hand over those rows as ready to write. For each lesson with a readable store:

- **Same lesson already in the store** (same trigger and action, even worded differently): decide its row with these steps, in order, and show each result in the Reason column. Do not skip a step, and stop at the first that decides.
  1. Fingerprint the evidence (command as run, then the first failing output line):
     `store.sh fingerprint "<command>" "<output line>"`
  2. `grep -c -F 'ev:<fingerprint>' <copy>/<item>.md` (the item in the snapshot). Found: the row is `none` and `seen` does not change. Stop. (This is the case when reflection runs again on evidence already stored, even with a new or different session id.)
  3. The session ids already recorded: `grep -o "session [0-9-]* [^ ]* ev:" <copy>/<item>.md`. This session has an id given by the host that is not among them: `update`, add the source, `seen` + 1.
  4. The user says, in their own words, that this evidence comes from a different session: `update`, `seen` + 1, and **two** sources: the `session … no-id …` source, and their sentence, word for word, as `conversation <today>: "<their sentence>"`.
  5. Otherwise (`no-id`, or an id already recorded): `update` that adds the source; `seen` stays.
  Put the final `seen` value in **Content or change**. Put each full masked source added by that row in **Source**. Explanations of the fingerprint and whether a session counted belong in **Reason**.
- Not in the store: `add`, `seen: 1`, trust `agent` (inferred from the session), or `user` when the lesson is the user's own correcting sentence.

## Step 4: Build and hand over the change set

- Every `lesson` row's **Content or change** ends with its count, with or without a store, for example `` `ENV <trigger> -> <action>. <why>` seen: 1 ``. Check each row for it before replying.
- The action is what the user said to do, with their verb and file names: "copy `a` to `b`" stays a copy from `a` to `b`, not "prepare" or "create" `b`.
- Source of each lesson: `session <date of the session> <session-id|no-id> ev:<8 hex>: <command> -> "<output line>"`, where the date is the day the session ran (a pasted transcript states it in its header), not today; or a `conversation` quote for a correction. Masked.
- Scope: `project` when it is about this repository; `personal` when it is about how this person works. Unclear: ask once.
- Run [Checks before writing](references/store-core.md#checks-before-writing) 1–8 on every row; list failing rows with the reason.
- At most 20 rows. When the store is present, get the Base with `store.sh base <store> <every touched item>`. When there is no store, show `INDEX.md` and each proposed new item as `absent`; the writer must confirm the target store before creation. Do not drop a lesson for lack of an index.
- Before handing it over, check column alignment against the change-set header. A source cell must carry the actual masked source, not wording such as “new fingerprint.” Remove the temporary directory you created for the store snapshot before replying, including when a read was blocked. Touch only your own scratch directory.
- Show the change set (masked). Offer to pass it to a memory writing skill. None available: say nothing was written. Never write a file yourself.

## Output

```markdown
## Session reflection: <date>

**Evidence read:** <the visible part of the session, or the pasted transcript> | **Not visible:** <the summarized part, or "none">
**Session id:** <id given by the host | no-id>

<the change set, from store-core.md: "## Change set: session-reflection <date>", Base, table>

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
