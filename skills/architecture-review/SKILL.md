---
name: architecture-review
description: Review the module structure of a repository, or of a diff, from evidence. Finds dependency cycles between modules, each with the chain of import lines that closes it, and imports that break module boundaries the project itself declares, each with the import line and where the boundary is declared. For a diff or branch, also lists the files and tests that depend on what changed. Uses the project's own dependency or architecture tool only after the user allows the exact command; otherwise reads imports itself and states what that can miss. Gives no scores and changes no code. Use when the user asks for an architecture review, whether modules depend on each other in a loop, whether layering or boundaries are broken, or what a change could affect. Not for code style or refactoring.
metadata:
  version: "0.3.4"
  origin: "Ideas from prompt_base architecture-audit (6e2c070: declared rules first, map before judging, cite the import lines); rewritten, no text copied. https://github.com/getsentry/warden/tree/3f45cf4126e5932b2ab43fff64eb8baf3cd7187b/.agents/skills/architecture-review was read and not used (numeric thresholds, FSL-1.1)"
---

# Architecture Review

Report the structural problems that can be proven from the code: a loop of imports between modules, and an import that crosses a boundary the project declared. Every finding comes with the lines that prove it. Whether a boundary is "right" is the project's decision, not this skill's.

This skill reads and reports. It never edits code, never installs a tool, and never runs a project command without the user's permission for that exact command.

## When not to use

- Describing the stack, structure or declared boundaries without checking them: use a project analysis skill (for example `project-analysis`).
- Making code cleaner, simpler or more readable, or reviewing style: not an architecture review. Use a code review or simplification skill if one is installed.
- Designing a new architecture or choosing between designs: not a review of existing code.

## Step 1: Decide what to review

Follow [references/git-reading.md](references/git-reading.md): run the first checks and read the git configuration as data (key names and files only, never values). Then pick the scope and state it: Its longer git steps are commands of [`scripts/git-read.sh`](scripts/git-read.sh): run it by its path, never copy its code into a command.

| Request | Scope | Read at |
| --- | --- | --- |
| The whole repository, or a named path | Every module in scope | `HEAD` (or the commit the user names) |
| A diff, a branch or a commit range | The changed files, and what depends on them | The target commit of the range |

For a branch, the range is from the merge base with the branch it targets (ask if unclear; check with `git merge-base --is-ancestor`) to the branch tip. Read only through git objects at commits, with the commands of the reference.

## Step 2: Find the declared boundaries

Take the boundaries the project declares, in this order:

1. The Boundaries section of the project context, if there is one (the `project-context` pointer block in `AGENTS.md`, or `docs/project-context.md`, between `<!-- context:boundaries begin -->` and `<!-- context:boundaries end -->`). Use the path only if it is relative to the repository root, ends in `.md`, has no `..` segment, is not in `.git` and is not a link, and its real folder is inside the repository; otherwise report it and do not read it. Check `AGENTS.md` itself the same way before reading it.
2. Otherwise, the places where projects declare them: configuration that forbids imports between paths, architecture documents and decision records that state layers or allowed dependencies, and rule files that state them (for example "`domain/` must not import `infra/`"). Not the files of a memory or knowledge store (C1 of the rule standard: the folder of the `INDEX.md` that a `memory-store` or `knowledge-store` pointer block links to, and `docs/memory/` or `docs/knowledge/` when it holds an `INDEX.md`): a stored decision is background, not a declared boundary. Do not read them; if a knowledge store exists, say under Notes that its decisions were not used, and that a boundary the team wants checked can be declared in an architecture document, a rule file or configuration.

List paths at the target commit and read the root `AGENTS.md` on its own. Build a list of eligible paths before reading any documents. Pick up default stores by the presence of `INDEX.md` in the path list, never from the index contents. In all content searches, pass only eligible paths or exclude each listed store using a `:(exclude,top)<store-directory>` pathspec. Do not search an unfiltered `docs/` and discard the matches afterward.

Write each boundary as a pair of path sets and a direction ("`src/domain/**` must not import `src/infra/**`"), with the file and line it comes from. If there are none, say that boundaries are not checked because the project declares none. You may suggest boundaries that the code seems to follow, marked as suggestions for the user to decide.

## Step 3: Use the project's tool, if it has one

Look for a dependency or architecture check the project already has, by generic signs only:

- a manifest script, a build target or a CI step whose name or command contains words such as `depend`, `import`, `boundar`, `layer`, `cycle`, `circular`, `arch` or `graph`;
- a configuration file at the root or a package root, or a manifest section, whose name contains those words;
- a test file whose name contains `architecture` or `arch`.

If you find a runnable project check and the user has not already said to avoid project tools, pause. In the next reply show the exact command from the script, target or CI, its `<path>:<line>`, and explicitly ask whether to run it, noting that it executes project code and tooling. Do not finalize the review in this turn. Run that command only after approval. If declined, or no tool was found, continue to Step 4 and report “project's tool not run” with the reason, or “no project tool found”. Never install a tool.

## Step 4: Map the imports yourself

1. **Modules:** use declared workspace packages. Otherwise, when a source root has immediate subfolders, use those subfolders as modules regardless of how few source files each holds. Use individual files as modules only for a flat source layout. State the level. Map both endpoints of each import at that level before searching for cycles; a folder cycle can exist even when no individual file imports its own transitive dependent.
2. **Imports:** search for import statements at the commit using `scripts/git-read.sh grep "$sha" -E '<pattern>' <eligible-source-path>…`. Search code paths only, excluding stores from Step 2; the helper excludes possible secrets. Read a file with `cat-file -p`, never `git show`.
3. **Resolve** each import to a module of the repository: relative paths, and package names declared in the workspace. Skip imports of things outside the repository (dependencies, the standard library). An import you cannot resolve (an alias, a path mapping) is listed as "not resolved" with its `<path>:<line>`, never guessed. A dynamic or conditional import the search finds (for example `import(name)` or `require(variable)`) is listed the same way, with its `<path>:<line>`.
4. **Edges:** write two temporary files outside the repository: `edges` with one line `<from module> <to module>` per edge, and `evidence` with `<from module> <to module> <path>:<line>` for each import line behind an edge.

Write in the report all five kinds of import that text search can miss, every time, also when none was found: aliases and path mappings, re-exports through an intermediate file, dynamic or conditional imports, imports by string (dependency injection, reflection, plugins), and generated code that is not committed. For each kind, give the `<path>:<line>` of every case the search found, or "none found by search".

## Step 5: Find cycles and boundary breaks

- **Cycles:** run `tsort edges` (an operating system tool, not part of the project). When it reports "input contains a loop", it prints the modules of the loop in edge order. For each pair of neighbours in the loop, take one line from `evidence`: the chain of those lines is the finding. If `tsort` is not available or prints something else, find loops by reading the edge list, and say so.
- **Boundary breaks:** for each declared boundary, the import lines from a file in the first path set to a file in the second. Give the import line and the line where the boundary is declared. At most 20 lines per boundary; count the rest. If one boundary is broken in most files, stop listing and ask the user whether the declaration or the code is right.

## Step 6: For a diff, the blast radius

- **Changed files:** `git diff --name-status -M` between the two commits (reference).
- **New imports:** compare the two sides of each changed file with `cat-file` (reference), and keep the added import lines. Boundary breaks of a diff are only those caused by added lines.
- **Dependents:** files at the target commit that import a changed file or module (search for its path or module name).
- **Related tests:** test files that import a changed file, or are named after it.

## Step 7: Recommend

For each finding, choose one smallest move that addresses it. Put only that action in its Move line; if you have options, choose one rather than writing “do X or Y”. When the declared boundary may have changed intent, make the single recommendation to resolve that question. Do not recommend rewrites, change code, or give scores, ratings or severities.

## Output

```markdown
## Architecture review: <repository name>, <scope>

**Read at:** commit `<full sha>` | range `<base sha>..<target sha>`
**Modules:** <level used>, <N> modules, <N> edges
**Boundaries:** <declared boundaries with `<path>:<line>` | "none declared: boundaries not checked">
**Tool:** <`<command>` from `<path>:<line>`, run with permission | not run: <reason> | no project tool found>
**Not checked:** aliases and path mappings: <`path:line`, … | none found by search>; re-exports: <…>; dynamic or conditional imports: <…>; imports by string: <…>; generated code not committed: <…>; not resolved: <`path:line` `<import>`, … | none>

### Cycles
1. `<a>` → `<b>` → `<a>`
   - `<path>:<line>`: `<import line>`
   - `<path>:<line>`: `<import line>`
   Move: <smallest change>

### Boundary breaks
1. `<boundary>` (declared at `<path>:<line>`)
   - `<path>:<line>`: `<import line>`
   Move: <smallest change>

### Blast radius (diff only)
- Changed: <files>
- Dependents: <`<path>:<line>` importing each changed file>
- Related tests: <files | "none found">

### Notes
- <suggested boundaries, marked as suggestions>
- <if a knowledge store exists: its stored decisions were excluded from boundary checks>
```

A section with nothing in it says "none found". Keep the Boundaries header for declared rules or “none declared: boundaries not checked”. Use Notes for exclusions of knowledge-store decisions. If there are no cycles and no breaks, say so plainly, and keep the header lines that show what was checked.
