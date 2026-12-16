# Rule Standard

| | |
| --- | --- |
| Purpose | Supports [VISION](../../docs/VISION.md) section 3 (`core/standards/rule-standard.md`), section 4.2 (`rule-discovery`, `rule-audit`), and section 5 (Architecture Requirements: project rules belong to the Project Context). |
| Source | Decisions D4, D7, D9, D15 and D16 of the [Project Intelligence OpenSpec](../../docs/openspecs/project-intelligence/proposal.md#decisions), and the [project context comparison](../../docs/research/project-context-comparison.md) |
| Status | **Approved** (2026-12-04). Changed after the review of 2026-12-04, **pending approval**: R4 (evidence that no longer holds), C1 (a safe path for the pointer block; `AGENTS.md` checked before its first read), C2 (exact marker lines), C3 (unchanged since the draft, replaced at once; a generated part changed meanwhile restarts the run). Changed on 2026-12-07 for the [Memory & Knowledge OpenSpec](../../docs/openspecs/memory-knowledge/tasks.md#phase-0-contract-chung) (Phase 0, questions 4 and 6), **approved** 2026-12-07: C1 (pointer blocks declared by Foundation standards, store files not part of the context), C4 (the boundary with memory and knowledge stores). Changed on 2026-12-16 for the [Working Principles OpenSpec](../../docs/openspecs/working-principles/proposal.md) (D7), **approved** (maintainer, 2026-12-16; Phase 4): C1 (the `working-principles` block, a declared block with content that the adapter writes). |

A **rule record** describes one rule of one project: what it says, where it applies, what enforces it, and the evidence for it. `rule-discovery` produces rule records. `project-bootstrap` and `project-sync` store them in the project context. `rule-audit` and `context-audit` check them.

This standard has two parts: the record (R1–R6) and the project context file that holds the records (C1–C4).

## R1. Fields

| Field | Required | Meaning |
| --- | --- | --- |
| ID | Always | A short kebab-case name, unique in the project, such as `no-db-in-handlers`. Never changed after the record is created, even when the wording changes. The ID of a removed record is never given to a different rule. |
| Rule | Always | One sentence in the imperative, checkable by reading code or config: "Do not query the database from a handler", not "keep handlers clean". |
| Scope | Always | `whole project`, or one or more path globs. |
| Level | Always | `enforced`, `written` or `inferred` (R2). |
| Enforced by | `enforced` only | The tool and its rule or key, the config file and line, and **where the tool is run**: a CI step, a pre-commit hook or a script, with file and line. |
| Effective scope | `enforced` only | The globs where the tool actually applies the rule, after overrides and packages that turn it off. |
| Evidence | Always | File and line, or config key, read at the context's anchor commit. An `inferred` rule needs at least two locations in the code. |
| Origin | Always | The file the rule was taken from, or `code` for an `inferred` rule. After approval, R4 adds the approval date. |
| Conflicts with | Only when it applies | The ID of a record that contradicts this one. |

## R2. Levels

- **`enforced`:** a tool checks the rule, and the record shows where the tool is run. A tool configured but never run (no CI step, hook or script calls it) does not enforce anything: that rule is `written`.
- **`written`:** a person wrote the rule down (a rule file such as `AGENTS.md`, a linter config nobody runs, a contributing guide), or approved it (R4). Nothing checks it.
- **`inferred`:** derived from patterns in the code, with at least two locations as evidence. It means **not yet approved**. An `inferred` record is only ever shown to the user as a proposal. It is never written to the project context.

The level answers "what makes this rule hold". The origin answers "where the rule came from". Keep the two apart.

## R3. Splitting a record

A written rule and a tool that checks it become one `enforced` record only when the rule's Scope lies inside the tool's Effective scope. Otherwise, split them:

- one `enforced` record for the part inside the Effective scope;
- one `written` record for the rest, with its own ID.

Example: `AGENTS.md` says "no `any` type" for the whole project, ESLint enables the rule in `packages/api/**`, and `packages/web/` turns it off. That gives two records: `no-explicit-any-api` (`enforced`, `packages/api/**`) and `no-explicit-any` (`written`, whole project except `packages/api/**`).

## R4. Lifecycle

| Change | What happens to the record |
| --- | --- |
| The user approves an `inferred` rule | Level becomes `written`. Origin becomes `code, inferred and approved <YYYY-MM-DD>`. The evidence stays. |
| The user rejects an `inferred` rule | Nothing is written. |
| A tool starts enforcing a `written` rule | Level becomes `enforced`, with Enforced by and Effective scope. Split it if R3 requires. |
| The tool stops running, but its config remains | Level goes back to `written`: the config still states the rule. |
| Every source of the rule is removed (rule file lines, config) | The record is removed. |
| The evidence no longer holds at a new anchor commit: a cited file or line is gone, or its content no longer states the rule or shows the pattern. Read the content again; a file that still exists is not evidence by itself | The record is removed or updated in the same write as the new anchor. A removed ID is not reused. |

Approval is per rule. Approving the Stack, Commands or Structure of a context does not approve any `inferred` rule.

## R5. Conflicts

When two sources contradict each other, for example `AGENTS.md` says "tabs" and the formatter config says "spaces", record both. Quote each source in its Evidence, and point each record at the other in Conflicts with. Do not choose one: the user does. `rule-audit` reports every pair.

## R6. Markdown form

One record is a list item. The first line holds ID, Level, Scope and the rule. The other fields follow on lines indented by two spaces:

```markdown
- **`<id>`** · `<level>` · Scope: <globs | whole project> — <rule>
  Enforced by: <tool and rule>, configured in `<file>:<line>`, run by `<file>:<line>`. Effective scope: <globs>.
  Evidence: <`file:line`, …>. Origin: <file | code, inferred and approved YYYY-MM-DD>.
  Conflicts with: `<id>`.
```

The `Enforced by` line appears only for `enforced` records. The `Conflicts with` line appears only when R5 applies.

Examples:

```markdown
- **`no-explicit-any-api`** · `enforced` · Scope: `packages/api/**` — Do not use the `any` type.
  Enforced by: ESLint `@typescript-eslint/no-explicit-any`, configured in `packages/api/eslint.config.js:12`, run by `.github/workflows/ci.yml:31`. Effective scope: `packages/api/**` except `packages/api/legacy/**`.
  Evidence: `packages/api/eslint.config.js:12`. Origin: `packages/api/eslint.config.js`.
- **`no-db-in-handlers`** · `written` · Scope: `src/handlers/**` — Do not query the database from a handler; call a service.
  Evidence: `AGENTS.md:14`. Origin: `AGENTS.md`.
- **`tests-next-to-code`** · `written` · Scope: `src/**` — Put each test file next to the file it tests.
  Evidence: `src/user/service.test.ts`, `src/order/repo.test.ts`. Origin: code, inferred and approved 2026-12-04.
```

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

**The working-principles block.** The Foundation declares one block with content: `working-principles`, from `<!-- working-principles begin -->` to `<!-- working-principles end -->`. The adapter writes it, only when the user installs with `--principles` ([adapters/README.md](../../adapters/README.md)); it holds the Foundation's safety policies and working principles, not the project's own rules. The bullets above apply to it too, with these differences:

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
