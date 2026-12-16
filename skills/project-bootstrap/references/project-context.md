# Project Context

A copy of sections C1–C4 of the Foundation rule standard (`core/standards/rule-standard.md`, approved 2026-12-04; C1, C2 and C3 changed after the review of 2026-12-04, pending approval; C1 and C4 changed and approved on 2026-12-07), so that the skill works where the standard is not installed. Shared by `project-bootstrap`, `project-sync` and `context-audit`; every copy is identical. When the standard changes, copy the sections again.

## C1. Where the project context lives

| File | Owner | Content |
| --- | --- | --- |
| `AGENTS.md` at the repository root | The user | Their own instructions, plus pointer blocks that skills add only with the user's approval |
| `docs/project-context.md` (default path) | Skills, inside marked blocks; the user, everywhere else | The six sections of C2 |

The `project-context` pointer block is how skills find the context file. If it names another path, use that path, but only if it is safe:

- **Inside the repository.** A path relative to the repository root, ending in `.md`, with no `..` segment, and not in `.git`. The real folder that holds it, after following links, is inside the repository and outside `.git`.
- **Not a link.** The file itself is not a symlink. Skills never read or write through a link.

The same checks apply to `AGENTS.md`, before a skill first reads it to find the pointer block, and again before it adds the block. If a check fails, do not read or write the file: report the path and where it leads, and stop. A pointer to a file that does not exist means the repository has no project context yet.

```markdown
<!-- project-context begin -->
Project context (generated, read before changing structure, commands or rules): [docs/project-context.md](docs/project-context.md)
<!-- project-context end -->
```

**Pointer blocks.** A pointer block is three lines: a begin marker, one line with a link, and an end marker. The Foundation standards declare three: `project-context` (above), and `memory-store` and `knowledge-store` (S2 of the memory standard). Every declared pointer block is metadata: not a rule, and not part of the user's instructions.

- **Changes.** A change to `AGENTS.md` that only adds, changes or removes declared pointer blocks does not make the project context stale. A change anywhere else in the file still counts.
- **Rules.** Skills that read rules skip every declared pointer block and do not follow its link. The files of a memory or knowledge store are not a source of rules either.
- **Stores.** The files inside a store that a declared block points to are not part of what the context describes: a commit that changes only those files and pointer blocks does not make the context stale, and Structure (C2) does not list them. The pointer block shows where the store is.
- **Markers.** Marker lines follow C2: exactly the marker text, nothing else on the line. A missing, duplicated or reversed marker means the block is broken: write nothing to it, and report the line.
- **One block each.** A skill adds or changes only its own block, after the user approves, and leaves every other block byte for byte.

**The working-principles block.** The Foundation declares one block with content: `working-principles`, from `<!-- working-principles begin -->` to `<!-- working-principles end -->`. The Foundation adapter writes it, only when the user installs with `--principles`; it holds the Foundation's safety policies and working principles, not the project's own rules. The bullets above apply to it too, with these differences:

- **Rules.** Skills that read rules do not record its lines as rules of the project, and do not report a project rule as repeating or contradicting one of them. They may say the block is present.
- **Owner.** No skill adds, changes or removes it; only the adapter does.

`AGENTS.md` is loaded by most agents in every session. Agents that read another file (for example `CLAUDE.md`) need that file to import or point to `AGENTS.md`. Keeping the generated sections out of `AGENTS.md` keeps the always-loaded file short, and keeps text derived from the repository out of the instructions loaded in every session.

## C2. Sections and limits

Each section is a block between `<!-- context:<key> begin -->` and `<!-- context:<key> end -->`. A marker line holds exactly the marker text: no space before or after it, no carriage return, nothing else. A limit counts the lines between the two markers.

| Section | Key | Limit | Content |
| --- | --- | --- | --- |
| Anchor | `anchor` | 2 | The full SHA of the commit the context describes, and the date it was written. Always a real commit, never uncommitted changes. |
| Stack | `stack` | 15 | Languages, package manager, main frameworks, each with the manifest it was read from. |
| Commands | `commands` | 25 | Build, test, single test, lint, run. Each with its source (`Makefile:12`, `package.json` scripts), and marked "not run" until the user allows running it. |
| Structure | `structure` | 40 | Main folders with their purpose, and the entry points. A large subsystem points to its own nested `AGENTS.md` instead of being listed in depth. |
| Rules | `rules` | 120 | Rule records in the form of R6. No `inferred` records. |
| Boundaries | `boundaries` | 20 | Module boundaries the project declares, with where they are declared. Never the result of checking them. |

The whole file, human text included, should stay under 250 lines. When a section would pass its limit, summarize it (for example top-level folders only) instead of passing it. `context-audit` reports any section over its limit.

## C3. Writing the file

- **Only between markers.** Skills replace the content between a section's markers and never touch text outside them. That text belongs to the user and stays byte for byte, including when the context is regenerated. Before the draft is shown, compare the text outside the markers in the draft with the current file, and show the result; if they differ, the draft is not shown as ready and is not written.
- **All or nothing.** The anchor and every section that changes are written together, in one write, after the user approves (D9). If any part cannot be produced, nothing is written and the anchor does not move.
- **Unchanged since the draft, replaced at once.** Right before writing, compare the file with the copy the draft was built from. If it changed while the draft waited for approval, write nothing. If only text outside the markers changed (someone added a note), build the draft again from the current file, show the diff again, and ask again. If the anchor or a generated section changed (another run wrote the file), the draft was built on a base that is gone: do not rebuild it, because the result would mix two commits. Start the run again from the anchor, or stop. Write the new version to a temporary file in the same folder and rename it over the file, so that a failure leaves the old file whole. A new file is created only if no file has appeared at its path.
- **Broken markers stop the write.** A missing marker, a begin without an end, a duplicated marker, an end before its begin, an unknown key, or a marker line with anything else on it (a trailing space, a carriage return): write nothing, and report the line. Never guess where a section ends.
- **Read at the anchor.** Every section describes the files at the anchor commit, not the working tree (D15).

## C4. What only people write

Facts that cannot be derived from the code stay in the human part, in `AGENTS.md` or outside the markers: tests known to fail for environmental reasons, commands that are slow or must not be interrupted, files that must never be edited by hand and how to regenerate them, and decisions with their reasons. Skills may suggest such a line to the user, but they do not write it inside a marked block.

The human part keeps the short lines that must be loaded in every session. The detailed version, with its source and lifecycle, lives in the memory or knowledge store (`memory-standard.md`, `knowledge-standard.md`). A line in the human part may link to its item.
