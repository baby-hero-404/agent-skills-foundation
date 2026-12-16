---
name: knowledge-maintenance
description: Check a knowledge store against its sources. Find items whose source changed, was renamed or was deleted, and propose a read-only change set. Use for refreshing or maintaining stored knowledge, including asking what is stale. For correctness or trust use knowledge-validation. For a stale project context, point to project-sync without editing or creating context or changing AGENTS.md in this skill.
metadata:
  version: "0.1.14"
  origin: "Written for the Foundation (Memory & Knowledge OpenSpec, Phase 7); ideas from ERRAND (arXiv 2609.29545), Graphiti edge invalidation (736cc2a) and github/awesome-copilot docs-sync-audit (8d5f0a6); no text copied"
---

# Knowledge Maintenance

Check stored knowledge against the sources it cites, cheaply first and deeply only where something changed, and propose the smallest change set that brings the store back in line. Knowledge keeps its history: an item whose source now says something else is superseded, never edited into the opposite. This skill writes nothing; a knowledge writing skill (for example `knowledge-management`) asks the user row by row and writes.

**References.** Before Step 1, read these sections, and only these, in one command; never open a whole reference file:

`bash <this skill's folder>/scripts/store.sh read "store-core#The store script" "store-core#Project stores" "store-core#Items and the index" "store-core#Change sets" "store-core#Checks before writing" "store-core#Secrets and instruction-like lines" "store-core#Reading a store" "store-evidence#Sources and checking them again" "git-reading#Files that may hold secrets" "git-reading#First checks" "git-reading#Read the configuration as data" "git-reading#Allowed commands" "git-reading#Never run" "git-reading#A folder that is not a git repository" "git-reading#Reading at a commit"`

Read more the same way only when the run needs it: `"store-core#The personal store"` (a personal store). Links into `references/` below point into these sections. [`scripts/store.sh`](scripts/store.sh) does the mechanical steps (the table in [The store script](references/store-core.md#the-store-script)); never copy its code into a command. Use only the git commands the `git-reading` sections allow.

## When not to use

- The project context (`docs/project-context.md`) is stale after code changes: use `project-sync`. That skill rewrites context sections from the code; this one checks knowledge items against the sources they cite. Say so, name that skill, and stop: do not create or edit the project context in this run, even if the user then says "your choice".
- Checking item by item whether knowledge is still correct, trustworthy or free of secrets: use `knowledge-validation`. A question about which items are stale (their source changed since they were recorded) stays here, even when nothing needs changing.
- Lessons and preferences: use `memory-consolidation`.
- Recording a new decision: use `knowledge-management`.

## Step 1: Read the store

- Find it ([Finding the stores](references/store-core.md#finding-the-stores)); project by default, personal when the user names it.
- [Reading a store](references/store-core.md#reading-a-store): busy or interrupted means stop and report. `store.sh snapshot` copies the store to a new folder outside the repository and releases the lock; work on the copies. `superseded` items are history and are not checked.
- Run the [git-reading.md](references/git-reading.md) first checks before any git command. Its longer git steps are commands of [`scripts/git-read.sh`](scripts/git-read.sh): run it by its path, never copy its code into a command.

## Step 2: Find the changed sources (all active items, cheap)

For every active source, check the path before hashing or reading content: skip credential paths and links leading elsewhere, including through parent folders. Report the skipped source. A missing working-tree path is not proof of deletion for a commit-pinned source. Use the rename-aware comparison below before deciding it is gone.

| Source | Check | Result |
| --- | --- | --- |
| `file <path>:<line>@<commit>` | Verify the recorded commit with `git rev-parse --verify --quiet '<commit>^{commit}'`. Run `git -c core.quotePath=false diff --name-status -M --no-ext-diff --no-textconv <commit> HEAD` once per distinct recorded commit, **without a pathspec**. Match the recorded path in the result. Adding `-- <old-path>` hides rename destinations and can make a rename look like a deletion. | No line: unchanged. `M`: changed. `R<n> <path> <new>`: renamed; check the new path before reading it. `D` with no rename match: deleted. Commit gone: changed, compare with `HEAD` only. |
| `file <path>:<line> sha256:<hex>` | Compare `store.sh sum <path>` with the saved checksum. If equal and the path is inside this repo, check whether the regular file at that path in `HEAD` has the same SHA-256. | `absent`: deleted. Different working-file checksum: changed. Equal and also identical at `HEAD`: queue a source-mark update for Step 3. Otherwise unchanged. |
| `conversation …`, URL | none | Cannot be checked: list for confirmation, each with its `verified` date. Not wrong, only not checkable |

## Step 3: Re-read the changed ones (at most 20)

Order items needing a content check or source-mark update by `verified`, oldest first, and take the first 20. Name the rest as "not checked in this run".

For each, before reading: check the path against the credential list and that it is not a link leading elsewhere. Then:

- **Changed or renamed:** find the quote at `HEAD` with `git cat-file -p HEAD:<path> | grep -n -F -- '<quote>'` (or `grep -n -F` on the file for a `sha256` source). Mask both sides.
  - Quote found (same or another line), same meaning: `update` — new line, `@<HEAD commit>` (or new checksum), new path if renamed, `verified` today. Not `none`: an old mark would bring the item back next run. Never report such an item as "unchanged" or "no action needed": its source changed, so it always gets this row.
  - Quote gone and the place now says something else: `supersede` — state the new content, source and trust; mark the old item `superseded`. Quote the original source line from `git cat-file -p "<recorded-commit>:<old-path>"` and the corresponding current line from `git cat-file -p "HEAD:<new-path>"`, preserving each verbatim except for secret masking. Do not use an item's paraphrase as a quote from the old file. If the original bytes cannot be recovered, ask for the original.
    Give the proposed replacement a concrete item name and a complete source mark (`file <path>:<line>@<commit>` for a tracked line). If the new source unambiguously states the replacement, use it in the proposed row; do not ask the user to name or restate it. Approval belongs to the knowledge writer.
  - Quote gone and nothing replaces it: ask the user whether the item still holds; no row until they answer.
- **Deleted, no rename found:** ask the user: keep the item (it stays; say its source is gone), supersede it, or delete it. Never guess.
- **Source-mark update:** re-read the cited line in the verified `HEAD` blob. If it supports the item, propose `update` to its line and `@<HEAD commit>`; the content and trust do not change. A matching working file alone is not a commit source.

## Step 4: Build and hand over

- One change set ([Change sets](references/store-core.md#change-sets)), at most 20 rows, with a Base taken now. Run [Checks before writing](references/store-core.md#checks-before-writing) on every new or changed item.
- Every item re-read in Step 3 has exactly one row or one question. An item with no row and no question is a mistake: go back to Step 3.
- Show it (masked), with both quotes for every `supersede`. Say that a rejected `update` leaves the item to be checked again next run.
- Offer a handoff only if a knowledge writer is present in the available skill catalog. When there is no writer, end with “Nothing was written. No knowledge writing skill is available.” A suggested writer by name does not establish that it is available in the session.

## Output

```markdown
## Knowledge maintenance: <store path>

**Scanned:** <n> active items, <n> sources. Changed: <n>; renamed: <n>; deleted: <n>; cannot be checked: <n>.
**Checked in this run:** <names> | **Not checked in this run:** <names | "none">

<the change set: "## Change set: knowledge-maintenance <date>", Base, table; Reason holds both quotes for a supersede>

**Questions:** <deleted sources and quotes gone without replacement: keep, supersede or delete? | "none">
**To confirm:** <one line per item with only conversation or URL sources: `<name>`: verified <YYYY-MM-DD>, cannot be checked against a file | "none">
**Written:** nothing. <"Pass to knowledge-management?" | "No knowledge writing skill is available.">
```

## Edge cases

- **Nothing changed:** say "no file source changed", with the number of items and sources scanned. No change set. Still list the items **To confirm**, with their `verified` dates.
- **The source changed but the quoted line did not:** `update` (new commit or checksum and `verified`), never `supersede`.
- **Several items cite the same changed file:** read the file once; each item still gets its own row.
- **A rename and an edit in one commit:** use the new path, then compare the quote as for a change.
- **The source file is now in the credential list or is a link:** do not read it; ask the user what to do with the item.
