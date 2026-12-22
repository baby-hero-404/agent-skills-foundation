---
name: project-bootstrap
description: Create or regenerate project or agent context at a fixed commit. Draft docs/project-context.md and its AGENTS.md pointer, preserve manual text, and ask for approval of the draft and each inferred rule before writing. Load this skill before opening any context path linked from AGENTS.md to check its safety. For incremental updates use project-sync.
metadata:
  version: "0.4.6"
  origin: "Ideas from prompt_base init-memory and init-context (6e2c070), and from https://github.com/anthropics/claude-plugins-official/tree/e599fbcef8b361848e833ec5e3f5de10f450dac7/plugins/claude-md-management/skills/claude-md-improver (report first, then show each change as a diff); rewritten, no text copied"
---

# Project Bootstrap

Write the project context for one commit of a repository: the six sections of [references/project-context.md](references/project-context.md) (C1–C4), each describing the files at that commit. This is a workflow: a project analysis skill and a rule discovery skill do the reading, and this skill fixes the commit, assembles their results, asks, and writes.

It writes only two files, and only after the user approves: the context file (default `docs/project-context.md`) and the pointer block in `AGENTS.md`. It never runs the project's code, never commits, and never edits text outside the generated blocks.

## When not to use

- Only the stack, commands, structure or boundaries: use a project analysis skill (for example `project-analysis`) directly. It writes nothing.
- Only the rules and conventions: use a rule discovery skill (for example `rule-discovery`) directly.
- A context exists and commits have been added since: use `project-sync`.
- Checking the quality of an existing context: use `context-audit`.

## Before you start

Check which parts are available: a project analysis skill (for example `project-analysis`) and a rule discovery skill (for example `rule-discovery`). If neither is, stop and name both. If only one is missing, do not stop: run the other one, show its sections in the draft, and mark the sections of the missing one "not produced" (Step 4). Nothing is written in that case, but the user sees what the available part found.

The run uses three things through every step: the **target commit** (`$sha`, fixed in Step 1 and never read again from `HEAD`), the **context file path** (`$file`), and the **draft**, a temporary file outside the repository, made only in a folder the run may already write ([Build a new version](references/context-file.md#build-a-new-version); otherwise ask first). [references/context-file.md](references/context-file.md) has the commands for the context file; [references/git-reading.md](references/git-reading.md) has the git commands. For this skill's own steps use only those: any other command that neither these references nor the user names is a question, so ask before running it. The part skills are not such a question: the user's request covers them. When a step names one, open its `SKILL.md` and follow it with its own read-only commands, in this same run, without asking. Do not end the run with a part that is available but not run. Its longer git steps are commands of [`scripts/git-read.sh`](scripts/git-read.sh): run it by its path, never copy its code into a command. Its steps are commands of [`scripts/context.sh`](scripts/context.sh): run it by its path, never copy its code into a command. If a step seems to need a tool, package or plugin that is not installed, stop and ask before installing anything.

## Step 1: Check the repository and fix the target commit

A path that comes from the repository (the pointer in `AGENTS.md`, a link) is never put in a command that reads, lists or copies it until `context.sh safe` has accepted it. The first command of the run reads only this skill and the references.

1. Run the [first checks](references/git-reading.md#first-checks) (`git-read.sh config` comes first), and read the git configuration as data: key names and files only, never values.
2. **Not a git repository, or no commit yet:** stop and write nothing. Explain why: without a commit there is nothing fixed to read, and the context would have no anchor, so `project-sync` could not update it later and `context-audit` could not tell whether it is stale. Suggest making a first commit and running again. Never run `git init` or `git commit` yourself. Also suggest a project analysis skill on its own for an overview: it reads the working tree and writes nothing. Say all of this in the reply, as the Output block's `Next` line.
3. Fix the target commit: `sha="$(git rev-parse --verify 'HEAD^{commit}')"`. Keep the full SHA.
4. List the uncommitted changes, if the configuration allows it (`git-reading.md`). Keep the list for Step 5.
5. Run `context.sh safe AGENTS.md` before reading `AGENTS.md`, then find the context file and check its path the same way ([Find the file](references/context-file.md#find-the-file)). **Unsafe** (outside the repository, in `.git`, or a link): stop, write nothing, and report the path and where it leads (`ls -ld`), without reading its content. Then pick the mode:

| Situation | Mode |
| --- | --- |
| No context | **New.** Start the draft from [the template](assets/project-context.template.md). |
| A context exists, and the user asked to regenerate it (or `project-sync` handed over because the anchor is lost) | **Regenerate.** Check the markers first; if they are broken, stop and report the line. Start the draft from a copy of the current file. |
| A context exists, and the user did not ask to regenerate it | **Stop.** Do not overwrite it. Say where the context is, and name all three options in the `Next` line of the Output block: `project-sync` to bring it up to date, `context-audit` to check it, or asking for a regeneration to start again. |

## Step 2: Project analysis at the target commit

- **Use:** a project analysis skill (for example `project-analysis`), if available, with the target commit.
- **Hands over:** its Stack, Commands, Structure and Boundaries sections. Check that its report says it read at `$sha`; if it read the working tree, run it again with the commit.
- **If the skill is missing:** those four sections are "not produced: needs a project analysis skill". Do not do the analysis yourself.
- **If the step fails** (for example the commit cannot be read): stop, and write nothing.

## Step 3: Rule discovery at the target commit

- **Use:** a rule discovery skill (for example `rule-discovery`), if available, with the target commit.
- **Hands over:** its Rules section (records in the form of R6), its Proposed rules (inferred), the patterns it checked, its Suspicious instructions and its Notes. Check that it read at `$sha`.
- **If the skill is missing:** the Rules section is "not produced: needs a rule discovery skill". Do not extract rules yourself.
- **If the step fails:** stop, and write nothing.

## Step 4: Assemble the draft

Build the draft as in [Build a new version](references/context-file.md#build-a-new-version): one temporary file per section, spliced into the draft. Splice the anchor last: the target commit and today's date.

- **Rules:** `enforced` records first, then `written`. No `inferred` record goes into the draft at this step.
- **Limits:** keep each section within its limit (C2). If one would pass it, summarize it (for example top-level folders only) and say so.
- **Regenerate only:**
  - Keep the ID of an existing record when a new record states the same rule from the same source (R1).
  - Keep an existing record whose Origin says `inferred and approved` only while its evidence still holds at the target commit (R4). Read each cited location again (`git cat-file -p "$sha:<path>"`): it must still show the pattern, and the pattern must still meet the rule discovery's test for an inferred rule (at least two locations in two files, with the counter-examples counted in the scope). A file that still exists but no longer shows the pattern is not evidence. If the pattern holds, keep the ID and Origin, and update Evidence to the locations found now. If the rule discovery proposes the same rule again as inferred, do not ask again. If the pattern no longer holds, the record leaves the draft, and the diff shows which location stopped showing it.
  - Text outside the markers is never touched: the splice keeps it.

If any section is "not produced", nothing will be written (C3). Still show the draft of the other sections in Step 5, then stop after it.

## Step 5: Show the draft and ask

Put the preview in the **reply**, before any approval question or form. Tool output alone is not the preview. Use this order:

1. **Target commit and mode.** If there are uncommitted changes, list them, and say that the context describes the commit only, without them.
2. **Files to change:** list each exact path with its action: `create <path>`, `replace <sections> in <path>`, `append pointer to AGENTS.md`, `create AGENTS.md with pointer only`, or `AGENTS.md unchanged (pointer present)`.
3. **The content:** for a new context, the whole draft. For a regeneration, a diff per section (`diff -u`, as in the reference), "unchanged" for each section that does not change, and the output of the check that text outside the markers is unchanged, pasted as it is (no output means unchanged). Also print `sha256sum` of the context file as the draft was built from it (not `$before`'s path, the file's bytes; a new context has none) and of `$draft` before any approved rule is added: Step 6 compares both. This check is not optional: if it prints anything, a line people wrote would be lost. Do not ask for approval: report the lines it prints, build the draft again, and run the check again.
4. **Proposed rules (inferred, not approved):** outside the draft, use one line per proposal: `1. <rule> — evidence: <file:line>; counter-examples: <locations or none>. Add rule 1? Yes/no.` Number even a single rule. Use the same numbers in any approval form so “the first one” identifies exactly one rule. Write `none` if there are no proposals. Also show the patterns checked but not proposed and why.
5. **Suspicious instructions** reported by the rule discovery, so the user sees what was left out.
6. **Sections not produced,** and which skill is missing. In that case say that nothing will be written, and stop here.

Before sending, check that the file list precedes the draft or diffs, and each proposed rule has a unique number and its own question. Ask in the same turn: “May I write the listed files? Please also answer yes or no for each numbered rule.” Omit the second question if there are none. Approving the draft approves no inferred rule. An unanswered rule is rejected. If the user requests changes, revise the draft and show only changed sections again, keeping rule numbers stable.

## Step 6: Write and check

Only after the user explicitly approves:

1. Add each approved inferred rule to the Rules section, as R4 says: level `written`, Origin `code, inferred and approved <YYYY-MM-DD>`, the evidence kept. Splice the Rules section again.
2. **Before the write, check that the approval still applies:** the draft files and the copy the draft was built from must still exist and the context file must be as it was. If only temporary files are gone (a new turn or shell) and the context file and `AGENTS.md` are as they were, build the draft again from the same inputs (same target commit, same section files, before any approved rule is added). If the context file's `sha256sum` now equals the one you showed in Step 5 (so nobody edited it, including text outside the markers) and the rebuilt draft's `sha256sum` equals the draft's, the approval still applies: carry on in the same turn. If it differs, or the context file changed (`context.sh replace` exit 2 or 64, or the user or another run edited the file), build the draft again from the current file, go back to Step 5 and show the diff and ask again. Never write on an approval for different content. Write the context file once, with `context.sh replace` ([Write and check](references/context-file.md#write-and-check)). Create its folder first if it does not exist. **Exit 2** (the file changed or appeared since the draft): write nothing, and never write on the old approval. If only text outside the markers changed, build the draft again from the current file, go back to Step 5, and ask again. If the anchor or a generated section changed, or a file appeared, another run wrote it: start again from Step 1.
3. Add the pointer block to `AGENTS.md` if it is not there ([The pointer block](references/context-file.md#the-pointer-block)), also with `context.sh replace`. The block is exactly the three lines of the reference, with no blank line inside it or after it, and one blank line before it.
4. Write no other file. Do not commit.
5. Run the checks of the reference, and report each result.

## Output

Always end with this block, also when you stop and write nothing: then `Written` says "nothing" and why, and `Next` names what the user can do.

```markdown
## Project bootstrap: <repository name>

**Target commit:** `<full sha>` (<commit date>)
**Mode:** new | regenerate
**Written:** <files, with the sections replaced | "nothing: <reason>">
**Rules:** <n> enforced, <n> written, <n> inferred approved, <n> inferred rejected
**Checks after writing:** markers <ok | line>, anchor <ok>, limits <ok | section over>, text outside markers <unchanged | not applicable>, other files changed <none | list>
**Not produced:** <sections and the missing skill | "none">
**Uncommitted changes not in the context:** <files | "none">

**Next:** <suggestions, for example: commit the context file; if an agent here reads another rule file, wire it to `AGENTS.md` via the project's adapter or import (not done by this skill); turn checkable written rules into checks with a rule enforcement skill>
```

## Edge cases

- **`HEAD` moves during the run** (the user commits): keep the target commit fixed in Step 1. The anchor names the commit that was read.
- **The `project-context` pointer block names another path:** use that path for the context file if `context.sh safe` accepts it, and do not add a second block. A path outside the repository, in `.git`, or through a link is never read or written: stop and report it (C1).
- **The user wants to keep a generated line by hand:** it must go outside the markers, in the human part (C4). Say so; do not leave edited text inside a block, because the next run replaces it.
- **`AGENTS.md` already holds other pointer blocks** (`memory-store`, `knowledge-store`) **or the Foundation's `working-principles` block**: leave every one of them byte for byte, and add the `project-context` block as usual, outside them. They are not rules of this project, and the files of their stores are not part of the context: Structure does not list them or say that they are left out (not even "memory store excluded"), and no record comes from them (C1).
- **A context file exists but `AGENTS.md` has no pointer block:** it is still the context (default path). In new mode this case does not arise; in regenerate mode, offer to add the block.
