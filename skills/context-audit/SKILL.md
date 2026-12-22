---
name: context-audit
description: "Audit project context and agent instruction files: stale anchors, missing paths, unsupported claims, excess length, and copied lines, including which copies are safe to drop. Read-only. Before reading a context file linked from AGENTS.md, load this skill first to check its path stays in the repository. For rules that conflict use rule-audit; for updates project-sync."
metadata:
  version: "0.4.11"
  origin: "Written for the Foundation (Project Intelligence OpenSpec D10). The 'currency' and 'conciseness' criteria come from https://github.com/anthropics/claude-plugins-official/tree/e599fbcef8b361848e833ec5e3f5de10f450dac7/plugins/claude-md-management/skills/claude-md-improver, rewritten without scores"
---

# Context Audit

Check that the files agents read about this project are current, short enough, and say each thing once. Every finding comes with evidence the user can check. This skill only reads and reports: fixing the context is a separate step, usually `project-sync`.

It audits the files, not what an agent loads at run time: which parts of a context reach a model, and how much of it was useful, depends on the agent and the task, and cannot be measured from the repository.

## When not to use

- Updating the context after new commits: use `project-sync`.
- Checking rules for contradictions, orphaned globs, deleted symbols or equivalent requirements in overlapping scopes: use a rule audit skill (for example `rule-audit`), even when the rules live in `AGENTS.md`. Use this skill to check whether the context files are current, concise or repeating text. A question about contradicting rules or rules pointing at deleted code, when no rule audit skill is installed: say that this is a rule audit and that none is available, answer briefly from the rules in the question's own terms, and do not write a context audit report (anchor, sizes, repeats).
- Report repeated text here. For a literal copy, Step 6 says when one source already covers the other. Questions about equivalent rules, enforcement or combining scopes belong to `rule-audit`. If both audits run, link the earlier finding and add only what the second audit established.
- Creating a context: use `project-bootstrap`.

## Step 1: Find the context

A path that comes from the repository (the pointer in `AGENTS.md`, a link) is never put in a command that reads, lists or copies it until `context.sh safe` has accepted it. The first command of the run reads only this skill and the references.

1. Run the first checks of [references/git-reading.md](references/git-reading.md), and read the git configuration as data: key names and files only, never values. Fix `sha="$(git rev-parse --verify 'HEAD^{commit}')"`. No commit or not a git repository: say that the audit compares the context with a commit, and stop. Its longer git steps are commands of [`scripts/git-read.sh`](scripts/git-read.sh): run it by its path, never copy its code into a command.
2. Run `context.sh safe AGENTS.md` before reading `AGENTS.md`, then find the context file as [references/context-file.md](references/context-file.md#find-the-file) says. **Unsafe path** (`context.sh safe` exits 1: outside the repository, in `.git`, or a link), `AGENTS.md` included: report the path and where it leads (`ls -ld`), do not read its content, and audit nothing else of it. **None, or the pointer names a file that does not exist:** say that the repository has no project context (name the dangling pointer, with its line), and suggest `project-bootstrap`. Do not create one. Its steps are commands of [`scripts/context.sh`](scripts/context.sh): run it by its path, never copy its code into a command.
3. List the other context files at `$sha`: every `AGENTS.md`, and the agent rule files `rule-discovery` would recognize (`CLAUDE.md`, `GEMINI.md`, `.github/copilot-instructions.md`, rule folders inside dot-folders). A file that only imports another (`@AGENTS.md`) is noted, not audited twice. The files of a memory or knowledge store are not context files: do not audit them, and do not count them as repeats. Pointer blocks are not content to compare either.

Read the context file in the working tree, since that is what agents load. Read everything it is compared with at `$sha`, through git objects. If the context file has uncommitted changes, say so.

## Step 2: The anchor

Read the anchor ([Read the anchor](references/context-file.md#read-the-anchor)).

- **Lost** (no SHA, the commit does not exist, or not an ancestor of `$sha`): report it. Recommend regenerating with `project-bootstrap`. A commit the user names can replace the anchor only if `project-sync` can check it (the old anchor commit still exists and has the same files); do not suggest it otherwise.
- **Behind:** count the commits (`rev-list --count`), and list the changed files with the `git … diff --name-status` command in the reference's table (`git-read.sh` has no command for it; run that git command itself, so never report that the change cannot be determined). Some changes do not make the context stale (C1): the context file itself; changes to `AGENTS.md` that only add, change or remove pointer blocks (`project-context`, `memory-store`, `knowledge-store`) or the Foundation's `working-principles` block (compare as in [Compare `AGENTS.md` without its blocks](references/context-file.md#compare-agentsmd-without-its-blocks)); and files inside a memory or knowledge store. A store is the folder of the `INDEX.md` that a `memory-store` or `knowledge-store` block links to, at the anchor or at `$sha`, if the path is relative to the repository root, ends in `INDEX.md`, has no `..` segment and is not in `.git` (otherwise report the path, and count its files as ordinary files). If every changed file is one of these, say so, and do not report the context as behind. Otherwise list only the other files.
- **Equal to `$sha`:** report it as current.

## Step 3: References that no longer hold

For each generated section, at `$sha`:

- **Paths:** each token in backticks that holds a `/` or a file extension: `git cat-file -e "$sha:<path>"` (a file) or `ls-tree` (a folder). Report each missing path with the section and line of the context file.
- **Commands:** for each command, read its source line (`<path>:<line>`) at `$sha`. The command is gone if that line no longer holds it; search the same file for it before reporting, since it may only have moved (then report the new line).
- **Statements that the source no longer supports:** for each Stack, Structure and Boundaries line with a source, read the source line at `$sha`. If it now says something else (the context names one framework, the manifest another), quote both: the context line and the source line.
- **Rule evidence:** the same check for the Evidence of each record.

These are the checks of the working tree against the commit only where the context names a source. Do not re-analyze the project.

## Step 4: Size and form

- **Markers:** [Check the markers](references/context-file.md#check-the-markers). Broken markers are a finding; they also stop `project-sync`.
- **Size,** in lines, which is how the standard sets the limits: each section against its limit (anchor 2, stack 15, commands 25, structure 40, rules 120, boundaries 20), and the whole file against 250. Count with the commands, not by eye: `section <key> "$file" | wc -l` for each section ([Read a section](references/context-file.md#read-a-section)), `wc -l < "$file"` for the file. Report the count and the limit for each one over.
- **Records:** an `inferred` record in the context (never allowed), and an `enforced` record without Enforced by or Effective scope ([references/rule-record.md](references/rule-record.md), R1, R2).
- **`AGENTS.md`:** generated `context:*` blocks inside it (they belong in the context file, C1). Report its line count too, without a limit: the standard sets none.

## Step 5: Content repeated across context files

1. **Repeated wording.** Normalize each line (lower case, backticks and asterisks removed, list markers removed, spaces collapsed), keeping lines of five words or more. Report matches across distinct files. Give `file:line` for every copy of a repeated line, also for copies you recommend keeping and in a short answer. Read the originals in context: a normalized match locates text; it does not prove that two instructions mean the same thing.

   `scripts/context.sh repeats "$sha" --worktree <context file> <every other context file>` does this, reading the context file in the working tree and the others at `$sha`, and prints each repeated line with every `file:line`.

2. **Same meaning, other words (possible).** Read passages on the same subject in different files, other than rules: whether two rules mean the same is the rule audit's call. Report one only when you can quote both lines, and mark it "possible".
3. **Not a repeat:** a rule record whose Evidence or Origin cites the other line (that is where the record comes from), the pointer block, and a line of the Foundation's `working-principles` block in `AGENTS.md` (Foundation policies, not project text, C1).

## Step 6: Recommend

| Finding | Recommendation |
| --- | --- |
| Anchor behind, path or command gone, source no longer supports a line, rule evidence moved | **Sync** with `project-sync` |
| Anchor lost | **Regenerate** with `project-bootstrap` (it keeps the text people wrote) |
| Markers broken | **Fix the marker line** named in the finding by hand, then sync with `project-sync` |
| Section or file over its limit | **Shorten**: summarize the section (for example top-level folders only), or move detail into a nested `AGENTS.md` |
| Literal copy under the same instruction mechanism, with the same meaning in context, and one source already applies everywhere the other does | **Keep the covering source.** Name both lines and the scope evidence (for example an unconditional root `AGENTS.md` inherited throughout the nested file's subtree). Recommend removing only the redundant line, not its file. |
| Partial, disjoint or unknown coverage, or different readers with no verified common source | **Keep both.** Quote the wording and explain the difference. Check folder inheritance, frontmatter globs and local exceptions; equal depth, shared matches, or a root filename alone prove nothing. Say that each copy may be the only one its folder has, and that merging them is for `rule-audit`, after it checks scope: do not propose moving the line yourself. |
| `inferred` record, `enforced` record missing fields | **Fix** by syncing, or regenerating, so the rule discovery rebuilds the record |
| Generated block inside `AGENTS.md` | **Move** it to the context file |
| Rules that contradict each other | **Audit the rules** with a rule audit skill (for example `rule-audit`) |

Do not edit anything. Show the report; save it to a file only if the user asks.

## Output

```markdown
## Context audit: <repository name>, <date>

**Context file:** `<path>` (<N> lines) <, with uncommitted changes>
**Other context files:** <paths with line counts>
**Compared with:** commit `<full sha>`
**Anchor:** `<sha>`: current | current: since then only <the context file, pointer blocks or store files> changed | <n> commits behind (<n> files changed outside the context) | lost: <reason>
**Checked:** <N> paths, <N> commands, <N> sourced lines, markers, section sizes, <N> records, repeats across <N> files
**Not checked:** <what and why | "none">

| # | Where | Finding | Evidence | Recommendation |
| --- | --- | --- | --- | --- |
| 1 | `<file>:<line>` (<section>) | Path gone | Context: "<line>"; `git cat-file -e <sha>:<path>` failed | Sync with `project-sync` |
| 2 | `<file>:<line>` (<section>) | Source no longer supports it | Context: "<line>"; `<source path>:<line>` now: "<line>" | Sync with `project-sync` |
| 3 | `<file>:<line>`, `<file>:<line>` | Repeated wording | "<line>"; each file applies only in its own package | Keep both: each copy may be the only one its folder has. Merging them is for `rule-audit`, after it checks scope |

**No findings for:** <checks that passed>
```

## Edge cases

- **The context is clean:** say so plainly, and keep every header line, so the user sees what was checked.
- **Several context files, one per package** (nested `AGENTS.md`): audit each; a nested file repeating the root one is a repeat.
- **The context file is only in the working tree** (never committed): audit it as usual, and say that it is not committed.
