---
name: memory-consolidation
description: Clean up a memory store of lessons and preferences. Finds duplicates to merge (sources joined, lowest trust kept), pairs that contradict each other, items that name files or commands that no longer exist, and lessons seen in enough distinct sessions to be worth promoting to a rule, an AGENTS.md line or a skill, each with evidence. Returns a change set for the memory writer and only proposes promotions; never writes a file. Use when the user asks to clean up, consolidate, deduplicate or review the memory, or when the memory index is near its limit. Not for a library of skills (skill-audit) or for knowledge items (knowledge-maintenance).
metadata:
  version: "0.1.0"
  origin: "Written for the Foundation (Memory & Knowledge OpenSpec, Phase 6); ideas from ExpeL (arXiv 2308.10144), Agent Workflow Memory (arXiv 2409.07429), Mem0's update operations, github/awesome-copilot memory-merger (8d5f0a6) and this repository's skill-audit and rule-audit; no text copied"
---

# Memory Consolidation

Read a whole memory store and propose how to make it smaller and truer: merge what repeats, surface what contradicts, expire what names things that are gone, and point out lessons that have earned a more permanent home. The result is one change set for a memory writing skill (for example `memory-management`) and a list of promotion proposals. This skill writes nothing, and `AGENTS.md`, rules and skills stay as they are.

[references/store.md](references/store.md) holds the item format, the change set format, Links on delete, and the `seen` rules. [references/git-reading.md](references/git-reading.md) holds the safe git commands for checking paths and symbols.

## When not to use

- Duplicate or stale skills in a skill library: use a skill audit skill (for example `skill-audit`).
- Knowledge items whose sources changed: use `knowledge-maintenance`.
- Finding new lessons in a session: use `session-reflection`.
- Fixing a damaged store (index and files disagree, a journal left behind): the memory writer's health check and recovery. Report it and stop.

## Step 1: Read the store

- Find it ([Finding the stores](references/store.md#finding-the-stores)); project by default, personal when the user names it.
- [Reading a store](references/store.md#reading-a-store): busy or interrupted means stop and report. Copy the index and every `active` item to a temporary folder outside the repository, release the lock, and work on the copies.
- Run the [health check](references/store.md#health-check) on the copies. A finding other than a `superseded` item without a line: report it and stop; consolidation needs a sound store.

## Step 2: Check

| Check | How | Row |
| --- | --- | --- |
| **Duplicates** | Candidate pairs: same `name` stem, `description` sharing key words (ignore words under 4 letters and common words), the same command or path in the first line, or a shared source. Read each pair. Same trigger and same action = duplicate; different numbers, commands or conditions = not | Keep one: `update` with all sources joined, trust the lowest of the two (S6), `seen` = the number of distinct session ids among the joined sources, plus sessions the user confirmed (M3), never the sum. The other: `delete`, with [Links on delete](references/store.md#change-sets) |
| **Contradictions** | Two items that cannot both be followed (one says always, the other never; two different actions for the same trigger) | No row. List the pair, both quoted, for the user to choose; they can then ask for a `delete` or an `update` |
| **Gone** | Paths in backticks: `git cat-file -e HEAD:<path>`. Scripts named in a command (`pnpm <name>`, `make <target>`): `git grep -n -F` at `HEAD` in the manifest, with the excludes of `git-reading.md`. Functions or symbols: `git grep -n -w -F` at `HEAD` | `delete` (M4: no expired status), with the command that found nothing. A personal store with no repository named: list as "not checked" |
| **Promotion** | Lessons with `seen` ≥ 3 | No row. Propose one of: a line for the human part of `AGENTS.md` (C4), a rule record, or a skill through `skill-creator` with evals. The item stays |
| **May repeat** | Lessons with several `no-id` sources on different dates and `seen` < 3 | No row. List as "may repeat, sessions not confirmed"; do not propose promotion |
| **Tags** | More than half of the lessons use `WORKFLOW` | No row. Report that the tag is being used as a catch-all (M1) |
| **Limit** | Index at 120 lines or more | Say how many lines the change set would remove |

Never raise trust, never raise `seen` by adding counts, never write into `AGENTS.md`.

## Step 3: Build and hand over

- One change set ([Change sets](references/store.md#change-sets)), at most 20 rows: rows for gone items first, then merges. More: say what is left for another run.
- Base: `sum_of` of `INDEX.md` and every touched item, taken from the store just before showing.
- Run [Checks before writing](references/store.md#checks-before-writing) 1–6 and 8 on every `update` row.
- Show it (masked), with the evidence of each row. Offer to pass it to a memory writing skill; none available: say nothing was written.

## Output

```markdown
## Memory consolidation: <store path>

**Checked:** <n> items; checks run: duplicates, contradictions, gone (<n> paths, <n> commands), promotion, tags.

<the change set: "## Change set: memory-consolidation <date>", Base, table; Reason column holds the evidence>

**Contradictions:** <pairs, both quoted | "none">
**Promotion proposals:** <lesson, seen, proposed target, why | "none">
**May repeat, sessions not confirmed:** <lessons | "none">
**Not checked:** <items or checks, and why | "none">
**Written:** nothing. <"Pass to memory-management?" | "No memory writing skill is available.">
```

## Edge cases

- **A clean store:** say so, with the number of items and every check run. No change set.
- **A duplicate pair where one item is `user` and the other `agent`:** the merged item is `agent`; say that the user can confirm it in their own words to raise it.
- **A merged item would pass 30 body lines:** keep the shorter body and only join the sources.
- **The item to delete is the target of a `superseded_by`:** add the Links on delete rows; never leave a broken link.
- **A promotion target already exists** (the line is already in `AGENTS.md`): propose nothing; say where it is.
