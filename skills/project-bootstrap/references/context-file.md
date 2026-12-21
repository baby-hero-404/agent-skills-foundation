# Working with the Project Context File

Shared by `project-bootstrap` (the source copy), `project-sync` and `context-audit`, together with `scripts/context.sh`. Every copy is identical: change the sources in `project-bootstrap`, then copy them to the others (compare with `sha256sum`). The rules behind these commands are C1–C4 in [project-context.md](project-context.md).

Run every command from the repository root. `scripts/context.sh` in the skill's folder does every mechanical step: run it by its path (`bash <skill folder>/scripts/context.sh <command>`, below: `context.sh`), never copy its code into a command, and if it is missing or fails to run, say so and stop. Keep temporary files outside the repository (`mktemp`), and remove them at the end.

## Contents

- [Find the file](#find-the-file)
- [Check the markers](#check-the-markers)
- [Read the anchor](#read-the-anchor)
- [Read a section](#read-a-section)
- [Build a new version](#build-a-new-version)
- [Write and check](#write-and-check)
- [The pointer block](#the-pointer-block)
- [Compare `AGENTS.md` without its blocks](#compare-agentsmd-without-its-blocks)

## Find the file

The context file is read in the working tree: it is the file that will be written. Every path is checked before it is read or written, `AGENTS.md` included (C1): `context.sh safe <path from the root>` exits 0 only for a `.md` file inside the repository, outside `.git`, that is not a link and is not reached through one. Exit 1: do not read or write the file. Report the path and where it leads (it prints `ls -ld`, never the content), and stop.

`context.sh find` does the search, in this order, and prints `file: <path>` or the reason there is none:

1. `AGENTS.md` is checked **before it is read**. Unsafe (for example a link to a file outside the repository): it is not read, and the run stops. An agent host may have loaded `AGENTS.md` at the start of the session; that is not a read by this run, and its content is still not used.
2. A block between `<!-- project-context begin -->` and `<!-- project-context end -->` in `AGENTS.md` holds a Markdown link to the context file; the link is checked, then used.
3. No pointer block: `docs/project-context.md`, after the check, if it exists.
4. **The pointer names a file that does not exist:** the repository has no project context. Report the pointer and the missing path.
5. Neither: the repository has no project context. A `note:` line names any other file holding `<!-- context:anchor begin -->`: report it, and ask before treating it as the context.

## Check the markers

A marker line is exactly the marker text: no space before or after it, no carriage return, nothing else on the line. Every line that looks like a marker must be one of the 12 expected lines, in order: `begin` then `end` for each key `anchor`, `stack`, `commands`, `structure`, `rules`, `boundaries`.

`context.sh markers <file>`. Exit 1 means a missing marker, a `begin` with no `end`, a duplicated marker, an `end` before its `begin`, an unknown key, or a marker line with anything else on it; it shows each marker line with `$` at its end (a trailing space shows before the `$`, a carriage return as `^M`). Stop, write nothing, and report the line (C3). Never guess where a section ends. The other commands match marker lines exactly, so they work only after this check passes.

## Read the anchor

`context.sh anchor <file> <target commit>` prints the anchor commit and the number of commits since it. Exit 1, "anchor lost": no 40-character SHA in the block, a commit that does not exist, or a commit that is not an ancestor of the target (after a rebase or a squash).

## Read a section

- `context.sh section <key> <file>`: the content of one section (`| wc -l` for its size).
- `context.sh outside <file>`: everything people wrote, with the marker lines.
- `context.sh inside <file>`: everything skills wrote: the anchor and the six sections, with their markers.
- `context.sh sizes <file>`: every section against its limit; exit 1 when one is over.

Limits in lines (C2): `anchor` 2, `stack` 15, `commands` 25, `structure` 40, `rules` 120, `boundaries` 20. The whole file should stay under 250 lines.

## Build a new version

Never edit the context file in place. Build the new version in a temporary file, show it, and replace the file only after approval. Keep `$before`: it is the version the draft was built from, and the write checks against it.

Make the temporary files only where the run may already write: the temporary or scratch folder the agent's sandbox or the user already allows. If the only place is outside what is allowed, it is an effect outside the workspace: name the folder and ask before creating anything there, and end the turn.

```bash
before="$(mktemp)"; draft="$(mktemp)"
cp "$file" "$before"; cp "$file" "$draft"     # a new context starts from the template instead, and $before stays unset
```

Write the content of each changed section to its own temporary file, then `context.sh splice "$draft" <key> <that file>`. Splice the anchor last, with two lines: ``Commit: `<full sha>` `` and `Written: <YYYY-MM-DD>`.

Before showing the draft, run `context.sh check-draft "$before" "$draft"` (for a new context, the template instead of `$before`), and paste its output into the reply (C3). It prints a `diff -u` per changed section ("unchanged" otherwise), then compares the text outside the markers. Exit 1, "CHANGED": a line people wrote outside the markers would be lost or changed. Do not show the draft as ready and do not write it. Report the lines it prints, and build the draft again from `$before`.

## Write and check

Only after the user approved the draft, replace the file in one step (C3): `context.sh replace "$file" "$draft" "$before"` (a new file: `context.sh replace "$file" "$draft" new`; it creates the folder). It checks the path, writes nothing if the file changed since the draft was built (the check and the write hold one lock, `.project-context.lock` beside the file, so two writes from the same draft cannot both pass; an editor outside the script does not take it), and renames a complete file over the old one, so a failure leaves the old file whole; it never writes through a link.

- **Exit 0:** written. This is the only write to the context file.
- **Exit 2:** the file changed (or appeared) after the draft was built, or another write holds the lock (the message says which; for the lock, wait and try again, and remove it only if no write is running). Nothing was written. Never write on the old approval. Find out what changed with `context.sh changed "$before" "$file"`:
  - **Exit 0, only text people wrote changed** (for example a note added while the draft waited): copy the current file to `$before` again, build the draft again from it with the same section files, show the diffs again (including text outside the markers), and ask again.
  - **Exit 1, the anchor or a generated section changed**, or the markers are broken, or a file appeared where there was none (another sync or a regeneration wrote it meanwhile): the section files describe a base that is gone. Do not rebuild with them: the result would mix two commits. Write nothing, report it, and start again from Step 1 of the calling skill (read the anchor again, list the changes again), or stop if the user prefers.
- **Any other exit:** nothing was replaced. Report it and stop.

Never write the context file with `cp`, `>` or an editor: those write through a link, and a failure halfway leaves half a file. Then run `context.sh verify "$file" "$before" <target commit>` (a new file: the template instead of `$before`) and report each line: the markers, the anchor holds the target commit, every section within its limit, the text outside the markers unchanged, and no `.project-context.*` temporary file left. Also check that the list of uncommitted changes (`git-read.sh status` of `git-reading.md`, when it runs) shows only the files this run wrote, plus those that were changed before the run.

Then remove the temporary files outside the repository.

## The pointer block

```markdown
<!-- project-context begin -->
Project context (generated, read before changing structure, commands or rules): [docs/project-context.md](docs/project-context.md)
<!-- project-context end -->
```

- First run `context.sh safe AGENTS.md`. Exit 1 (for example `AGENTS.md` is a link): do not write it. Show the three lines, and ask the user to add them.
- `AGENTS.md` exists without the block: build the new version in a temporary file (a copy of `AGENTS.md`, one blank line, the block), and write it with `context.sh replace AGENTS.md <new version> <copy taken when the draft was built>`. Change nothing else in the file. Exit 2 (`AGENTS.md` changed while the draft waited): run `context.sh safe AGENTS.md` and read it again. If the block is there now, add nothing; otherwise build the new version again from the current file, show it, and ask again.
- `AGENTS.md` does not exist: `context.sh replace AGENTS.md <file holding only the block> new`.
- The block exists: leave it as it is, and use the path it names, after `context.sh safe`.

## Compare `AGENTS.md` without its blocks

A change to `AGENTS.md` does not make the context stale (C1) when it only adds, changes or removes blocks that the context does not describe: the pointer blocks (`project-context`, `memory-store`, `knowledge-store`) and the Foundation's `working-principles` block. Every skill that reads this file decides it the same way:

1. Read the two blobs of `AGENTS.md`, at the anchor and at `$sha` ([git-reading.md](git-reading.md)).
2. In each, drop every line from a `<!-- <name> begin -->` marker to its `<!-- <name> end -->` marker, both included.
3. In what remains, drop every blank line: whoever adds a block (this skill or an installer) also adds a blank line before it.
4. Compare. Equal: the change does not count. Any other difference: it counts.
