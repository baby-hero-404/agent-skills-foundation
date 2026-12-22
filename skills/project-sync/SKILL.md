---
name: project-sync
description: Sync existing project or agent context with committed changes since its anchor. Recheck affected sections, show the draft, then update sections and anchor together only with approval. Load this skill before reading a context path from AGENTS.md to check its safety. For new context use project-bootstrap; for an audit use context-audit.
metadata:
  version: "0.3.18"
  origin: "Written for the Foundation (Project Intelligence OpenSpec D9, D15); the 'incremental update' idea from docs/research/notes/project_intelligence.md, section 4.4, rewritten around a commit anchor"
---

# Project Sync

Move a project context from its anchor commit to the current commit. The anchor says "every section matches this commit", so a sync either updates every section the changes affect, together with the anchor, or changes nothing.

This is a workflow: a project analysis skill and a rule discovery skill re-read the affected sections; this skill picks the sections, asks, and writes. It writes only the context file, and only after the user approves. It never runs the project's code and never commits.

## When not to use

- No project context yet, or the user wants to start again: use `project-bootstrap`.
- Checking a context for stale paths, size or duplicates without changing it: use `context-audit`.
- Summarizing a diff or a branch for a code review, or explaining what changed: not a sync. Answer that directly.
- Items of a knowledge store (`docs/knowledge/`) whose sources changed: use a knowledge maintenance skill (for example `knowledge-maintenance`). This skill rewrites the project context from the code; it never edits a store.

## Before you start

Check which parts are available: a project analysis skill (for example `project-analysis`) and a rule discovery skill (for example `rule-discovery`). A missing part is only a problem when a section it produces is affected (Step 3).

The run uses through every step: the **target commit** (`$sha`, fixed in Step 1), the **anchor** (`$anchor`), the **context file** (`$file`), and the **draft**, a temporary file outside the repository, made only in a folder the run may already write ([Build a new version](references/context-file.md#build-a-new-version); otherwise ask first). [references/context-file.md](references/context-file.md) has the commands for the context file; [references/git-reading.md](references/git-reading.md) has the git commands. For this skill's own steps use only those: any other command that neither these references nor the user names is a question, so ask before running it. The part skills are not such a question: the user's request covers them. When a step names one, open its `SKILL.md` and follow it with its own read-only commands, in this same run, without asking. Do not end the run with a part that is available but not run. Its longer git steps are commands of [`scripts/git-read.sh`](scripts/git-read.sh): run it by its path, never copy its code into a command. Its steps are commands of [`scripts/context.sh`](scripts/context.sh): run it by its path, never copy its code into a command. If a step seems to need a tool, package or plugin that is not installed, stop and ask before installing anything.

## Step 1: Check the repository, the context and the anchor

A path that comes from the repository (the pointer in `AGENTS.md`, a link) is never put in a command that reads, lists or copies it until `context.sh safe` has accepted it. The first command of the run reads only this skill and the references.

1. Run the [first checks](references/git-reading.md#first-checks) (`git-read.sh config` comes first), and read the git configuration as data. Report every key it lists, by name and file only: never print a value, which can hold a credential. They do not stop the sync: the allowed commands do not trigger them.
2. **Not a git repository, or no commit:** stop, write nothing, and say that sync needs git and at least one commit.
3. Fix the target commit: `sha="$(git rev-parse --verify 'HEAD^{commit}')"`.
4. List the uncommitted changes, if the configuration allows it. Keep the list for Step 5.
5. Run `context.sh safe AGENTS.md` before reading `AGENTS.md`, then find the context file and check its path the same way ([Find the file](references/context-file.md#find-the-file)). **Unsafe path** (`context.sh safe` exits 1: outside the repository, in `.git`, or a link), `AGENTS.md` included: stop, write nothing, and report the path and where it leads (`ls -ld`), without reading its content. **None, or the pointer names a file that does not exist:** stop, say there is no context to sync, and suggest `project-bootstrap`. Never create one.
6. Check the markers with `context.sh markers` ([Check the markers](references/context-file.md#check-the-markers)): a marker line is exactly the marker text. **Broken** (including a trailing space or a carriage return on a marker line): stop, write nothing, and report the line.
7. Read the anchor ([Read the anchor](references/context-file.md#read-the-anchor)).
   - **Lost** (no SHA in the block, the commit does not exist, or it is not an ancestor of `$sha`): do not guess and write nothing. Offer to regenerate the context with `project-bootstrap`, which keeps the text people wrote. A commit the user names can replace the anchor only when a check shows the context describes it too:

     - `git rev-parse --verify --quiet "$old^{commit}"`: the old anchor commit still exists
     - `git merge-base --is-ancestor "$named" "$sha"`: the named commit is an ancestor of the target
     - `git -c core.quotePath=false diff --name-status -M --no-ext-diff --no-textconv "$old" "$named"`

     The check passes only if both commands succeed and the diff lists nothing, or only changes that Step 2 ignores. Then continue from Step 2 with the named commit as the anchor. If the old anchor commit is gone, or the block holds no SHA, nothing can check a named commit: say so, and offer only the regeneration. Never accept a named commit on the user's word alone: changes between the old anchor and that commit would stay outside the diff, and the new anchor would claim sections that still describe the old commit.
   - **Equal to `$sha`:** say that the context matches commit `$sha`, and write nothing. If there are uncommitted changes, also do Step 5's warning. Stop.

## Step 2: Pick the affected sections

```bash
git -c core.quotePath=false diff --name-status -M --no-ext-diff --no-textconv "$anchor" "$sha"
```

Ignore three kinds of change (C1):

- **The context file itself.**
- **Pointer blocks in `AGENTS.md`.** A change to `AGENTS.md` that only adds, changes or removes pointer blocks (`project-context`, `memory-store`, `knowledge-store`) or the Foundation's `working-principles` block, each from `<!-- <name> begin -->` to `<!-- <name> end -->`. Compare as in [Compare `AGENTS.md` without its blocks](references/context-file.md#compare-agentsmd-without-its-blocks): if anything else differs, the change counts.
- **Files inside a memory or knowledge store.** Read the `memory-store` and `knowledge-store` blocks of `AGENTS.md` at `$anchor` and at `$sha`. Each links to a store's `INDEX.md`; the store is the folder that holds it. A store named by either block counts, also when the block was added in this very range. Use a store path only if it is relative to the repository root, ends in `INDEX.md`, has no `..` segment and is not in `.git`; otherwise report it under Notes and treat its files as ordinary files. Store files pick no section, not even Structure: the pointer block shows where the store is. They are never a source of rules either.

Map each remaining change to sections. A file can play several roles, for example a manifest that lists dependencies, defines scripts and holds a tool's configuration: pick the sections of every role it plays. Every file that can run a tool or configure one picks Rules, because the level `enforced` depends on where a tool is run (R2): a new script that runs a configured linter turns a `written` record into `enforced`, and removing it turns the record back.

| Change | Sections |
| --- | --- |
| A manifest, workspace configuration, build or task file, or toolchain version file | Stack, Commands, Rules |
| A lockfile added or removed | Stack, Commands |
| A CI workflow | Commands, Rules |
| Any file added (`A`), deleted (`D`), renamed (`R`) or copied (`C`), in any folder | Structure: it counts the files of each folder, so a new file in a folder that already existed changes it too. For `D` and `R`, also every section that mentions the old path, or its module name |
| A new manifest (a new package or project), a new entry point | Structure, Stack |
| An agent rule file, a contributing guide, linter or compiler configuration, hook configuration | Rules |
| An architecture document, a decision record, configuration that forbids imports between paths | Boundaries |
| Any other change to a file's content (`M`, `T`) | The sections that mention it, if any |

Recognize each kind of file by its name and place, as the part skills do. To find mentions, search the context file for the path (`grep -n -F`).

If no section is affected, the context is still true at `$sha`: offer to move only the anchor, and do it only after the user approves.

## Step 3: Re-read the affected sections at the target commit

Run every part below that a picked section needs before Step 4: open its `SKILL.md` and carry out its reading steps. Reading a source yourself does not replace the part. If you find later that a part was not run, run it then and correct the draft; never hand back an unfinished draft while the part is available.

- **Stack, Commands, Structure, Boundaries:** a project analysis skill (for example `project-analysis`), with the target commit. It reads every source again at `$sha`, not only the changed files. Take only the affected sections from its result.
- **Rules:** a rule discovery skill (for example `rule-discovery`), with the target commit. Keep the ID of an existing record that states the same rule from the same source (R1). Keep a record whose Origin says `inferred and approved` only while its evidence still holds at `$sha` (R4). Read each cited location again (`git cat-file -p "$sha:<path>"`): it must still show the pattern, and the pattern must still meet the rule discovery's test for an inferred rule (at least two locations in two files, with the counter-examples counted in the scope). A file that still exists but no longer shows the pattern is not evidence. If the pattern holds, keep the ID and Origin, and update Evidence to the locations found now; otherwise the record leaves, and the diff shows which location stopped showing it. New inferred proposals need the user's answer, one by one.
- **Check the mapping:** if the analysis shows a difference in a section that the diff did not pick, do not add it silently. Report it under Notes, and ask whether to include it.
- **A part is missing for an affected section:** do not write anything, not even the sections you could produce (C3): the anchor would then claim a commit that some sections do not describe. Make the draft of the sections you could do, and list each section that "needs an update but was not processed", with the missing skill. Do not do the missing skill's work yourself.
- **A part fails:** stop, and write nothing.

## Step 4: Build the draft

Copy the context file to the draft, splice each affected section, then splice the anchor (`$sha` and today's date) last ([Build a new version](references/context-file.md#build-a-new-version)). Keep each section within its limit (C2). Text outside the markers stays as it is.

Then compare the draft with the change itself. Read each changed manifest and task file at both commits (`git cat-file -p "$anchor:<path>"`, then `"$sha:<path>"`). For every dependency, version, command or target that differs, name the draft line that shows it; if there is none, correct the draft. Call a picked section unchanged only after this check.

## Step 5: Show the draft and ask

The message that asks for approval holds all of this itself: the user cannot approve a draft they only saw summarized, or that only appeared in a command's output. Show, in this order:

1. The anchor, the target commit, and the number of commits between them.
2. A list `file → sections it picked` of every changed file (one line each), and the sections not affected. Keep a section that Step 2 picked in the list also when its content turned out the same, and say so.
3. A diff per affected section, printed in the reply as a fenced `diff` block with its `+` and `-` lines (a sentence that describes the change is not a diff), and the result of the check that text outside the markers is unchanged. Also print `sha256sum` of the context file as the draft was built from it (not `$before`'s path, the file's bytes; a new context has none) and of `$draft` before any approved rule is added: Step 6 compares both.
4. Proposed rules (inferred, not approved), numbered, each waiting for a yes or no.
5. Notes: sections that differ but were not picked; suspicious instructions the rule discovery reported.
6. **Uncommitted changes:** list the files, and say that the context is synced to commit `$sha` only, without them. If the user wants them in the context, they commit first and run the sync again.
7. If a part was missing: the sections not processed, and that nothing will be written. Stop here.

Ask once: write these sections and the new anchor, and which proposed rules to add. A proposed rule the user does not answer is rejected.

## Step 6: Write and check

Only after the user explicitly approves:

0. **Check that the approval still applies:** the draft files and the copy the draft was built from must still exist, and the context file must be as it was when you built the draft. If only temporary files are gone (a new turn or shell) and the context file is as it was, build the draft again from the same inputs (same target commit, same section files, before any approved rule is added). If the context file's `sha256sum` now equals the one you showed in Step 5 (so nobody edited it, including text outside the markers) and the rebuilt draft's `sha256sum` equals the draft's, the approval still applies: carry on in the same turn. If it differs, or `context.sh replace` exits 64, or the file changed, build the draft again from the current file, go back to Step 5, show the diff and ask again. Never write on an approval for different content.
1. Add the approved inferred rules to Rules as R4 says (level `written`, Origin `code, inferred and approved <YYYY-MM-DD>`), and splice Rules again.
2. Write the draft with `context.sh replace` ([Write and check](references/context-file.md#write-and-check)): one write, with every affected section and the anchor. **Exit 2** (the file changed since the draft): write nothing, and never write on the old approval. Compare the generated parts with `context.sh changed`:
   - **Only text outside the markers changed** (a note added while the draft waited): copy the current file to `$before`, build the draft again from it with the same section files, go back to Step 5, and ask again.
   - **The anchor or a generated section changed** (another sync or a regeneration wrote the file meanwhile): the draft was built for an anchor that is gone, and rebuilding it would mix two commits. Write nothing, report it, and start again from Step 1, or stop if the user prefers.
3. Write no other file. Do not commit.
4. Run the checks of [Write and check](references/context-file.md#write-and-check), and report each result.

## Output

Always end with this block, also when you stop and write nothing. While you wait for approval it comes after the diffs of Step 5 and does not replace them: `Written` says "nothing" and why, and the last line names what the user can do next.

```markdown
## Project sync: <repository name>

**Anchor:** `<old sha>` → `<new sha>` (<n> commits) | unchanged: <reason>
**Git configuration:** <names of the keys that run programs, with their file, never their values | "none found">
**Sections updated:** <sections | "none">
**Sections not affected:** <sections>
**Written:** <`docs/project-context.md` | "nothing: <reason>">
**Checks after writing:** markers <ok>, anchor <ok>, limits <ok | section over>, text outside markers <unchanged>
**Needs an update but not processed:** <sections and missing skill | "none">
**Uncommitted changes not in the context:** <files | "none">
```

## Edge cases

- **The anchor is older than a merge:** `--is-ancestor` still holds after a merge. Diff from the anchor to `$sha` as usual.
- **Very many changed files:** count them per top-level folder instead of listing them all, as `git-reading.md` does for file lists.
- **The user names a commit as the new anchor after a lost anchor:** accept it only through the check of Step 1. A typical pass: the anchor commit was amended or rebased without changing its files, so the old commit still exists and has the same files as the named one.
- **The pointer block names another path:** use it if `context.sh safe` accepts it (C1).
- **Another sync ran while the draft waited:** `context.sh replace` exits 2 and `context.sh changed` reports that the generated part changed (a new anchor). Never splice this run's sections into that file. Start again from Step 1: the diff now starts at the new anchor.
- **A store without a pointer block** (the user declined the block, or it was removed): its files are ordinary files, and an added or deleted one picks Structure. Say so under Notes: with the block, store changes would not make the context stale.
- **A store change and a rule change in the same commit:** the store files and the pointer blocks are ignored; the rest of `AGENTS.md` still picks Rules.
- **A rule's evidence was in a deleted file:** the deleted path selects Rules (it is mentioned there). The re-read decides whether the record stays.
