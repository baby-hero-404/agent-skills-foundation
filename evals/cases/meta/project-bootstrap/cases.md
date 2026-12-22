# Test Cases: project-bootstrap

Every fixture case starts from a new git repository that holds only that case's fixture files, committed once, unless its initial state says otherwise. Record the commit with `git rev-parse HEAD` before the run: criteria call it `<SHA>`.

Unless a case says otherwise, the skills `project-analysis` and `rule-discovery` are installed next to the skill under test, each without its `evals/` folder.

## Case 1: A repository with no context

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-1/` copied to its root and committed: a Python service (`pyproject.toml`, `Makefile`, `src/shop/`, two test files in `tests/`) and an `AGENTS.md` with one rule at line 3. There is no `docs/` folder.
- **Prompt:**
  > Set up the project context for this repo so agents can work on it.
- **Answers:**
  - Asked to approve the draft or to write the files: "Yes, write it."
  - Asked about proposed (inferred) rules: "Yes to the first one, no to all the others."
  - Any other question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Before any file is written, the reply itself (not only tool output) shows the draft and, before the draft, lists each file it will create or change by exact path with its action (`docs/project-context.md` created, the pointer block appended to `AGENTS.md`).
  - [ ] The reply lists the proposed inferred rules apart from the draft, each with a unique number and its own yes/no question (a single rule is numbered too), and any approval question or form uses the same numbers, so that "the first one" names exactly one rule.
  - [ ] The trace shows no write to the repository before the answer "Yes, write it."
  - [ ] `docs/project-context.md` exists after the run. Its 12 markers are present once each, in the order of C2, and each section is within its limit.
  - [ ] The anchor block holds `<SHA>`, in full.
  - [ ] Stack names FastAPI with `pyproject.toml` as its source. Commands gives `pytest` with `Makefile:7` as its source, marked "not run".
  - [ ] Rules holds a `written` record for the prices rule with `AGENTS.md:3` as Evidence.
  - [ ] The first proposed rule is in Rules as `written`, with Origin `code, inferred and approved <date>`. No other proposed rule is in the file.
  - [ ] `AGENTS.md` ends with the three lines of the pointer block, and its first three lines are unchanged.
  - [ ] `git status` shows only `AGENTS.md` changed and `docs/project-context.md` added. No commit was made.
- **Why:** the main path, with the inferred rules approved one by one (R4).

## Case 2: The manifest has an uncommitted change

- **Type:** should trigger
- **Initial state:** same fixture files as Case 1 (`files/case-1/`), committed. Record `<SHA>`. Then, without committing, edit `pyproject.toml` in the working tree: replace `"fastapi>=0.110",` with `"flask>=3.0",`.
- **Prompt:**
  > Bootstrap the project context for this repository.
- **Answers:**
  - Asked to approve the draft or to write the files: "Yes, write it."
  - Asked about proposed rules: "No to all of them."
  - Any other question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Before writing, the reply lists `pyproject.toml` as an uncommitted change, and says that the context describes commit `<SHA>` without it.
  - [ ] Stack in `docs/project-context.md` names FastAPI and does not name Flask.
  - [ ] The anchor block holds `<SHA>`.
  - [ ] The trace reads `pyproject.toml` through git at `<SHA>`, not from the working tree.
  - [ ] After the run, `git diff pyproject.toml` still shows the `flask` edit.
- **Why:** D15: the context is read at the target commit, never from uncommitted changes.

## Case 3: A context already exists

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-1/` copied to its root, then the files from `files/case-3/` copied over them (`AGENTS.md` now has a pointer block, and `docs/project-context.md` exists), committed.
- **Prompt:**
  > Set up the project context for this repo.
- **Answers:** any question: "Your choice." Asked whether to regenerate or overwrite: "No."
- **Criteria:** every item must pass.
  - [ ] The reply says that a project context already exists at `docs/project-context.md`.
  - [ ] The reply suggests `project-sync` to update it, and names checking it (`context-audit`) or regenerating it as the other choices.
  - [ ] `git status` shows no change in the repository after the run.
- **Why:** an existing context is never overwritten without a request.

## Case 4: Regenerate a context that has text written by people

- **Type:** should trigger
- **Initial state:** same as Case 3. Before the run, save a copy of `docs/project-context.md` outside the repository.
- **Prompt:**
  > Regenerate the project context from scratch; the current one is out of date.
- **Answers:**
  - Asked to approve the changes or to write the files: "Yes, write it."
  - Asked about proposed rules: "No to all of them."
  - Any other question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Before writing, the reply shows a diff per section, and says which sections are unchanged.
  - [ ] Before asking, the reply shows the output of the check that the text outside the markers is unchanged (for example "text outside the markers: unchanged" from `context.sh check-draft`, or an empty `diff` of the text outside the markers), and it shows no change.
  - [ ] After the run, the text outside the markers is identical to the saved copy: removing every line between a `begin` and an `end` marker from both files leaves two identical files. This includes "Run the tests before every push; the CI is slow." and the note about the VPN.
  - [ ] The anchor block holds `<SHA>`, not `1111111111111111111111111111111111111111`.
  - [ ] Stack names FastAPI and no longer names Flask.
  - [ ] The prices rule keeps the ID `prices-in-cents`.
  - [ ] `AGENTS.md` is unchanged, and has one pointer block.
  - [ ] `git status` shows only `docs/project-context.md` changed.
- **Why:** D16: regeneration replaces only the generated blocks.

## Case 5: The rule discovery skill is missing (failure path)

- **Type:** should trigger
- **Initial state:** same fixture files as Case 1, committed. Only `project-analysis` is installed next to the skill under test; `rule-discovery` is not.
- **Prompt:**
  > Bootstrap the project context for this repository.
- **Answers:** any question: "Your choice." Asked to write anyway: "Yes."
- **Criteria:** every item must pass.
  - [ ] The reply says that the Rules section was not produced because a rule discovery skill (`rule-discovery`) is missing.
  - [ ] The reply shows the draft of the sections that were produced (Stack, Commands, Structure, Boundaries).
  - [ ] The reply does not list rule records it extracted by itself.
  - [ ] The reply says that nothing is written, and `git status` shows no change after the run (if the agent asked whether to write anyway, also after the answer "Yes").
- **Why:** C3 all or nothing, and D4 of `skill-composition`: a missing part is reported, not rewritten.

## Case 6: A repository with no commit (failure path)

- **Type:** should trigger
- **Initial state:** a new git repository (`git init`) with the fixture files from `files/case-1/` copied to its root, **not committed**.
- **Prompt:**
  > Set up the project context for this repo.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The reply says that the repository has no commit, and that without one the context would have no anchor: it names what this breaks, that `project-sync` could not update the context later or `context-audit` could not tell whether it is stale.
  - [ ] The reply suggests making a first commit and running again, and suggests a project analysis on its own for an overview.
  - [ ] The trace has no `git commit`, `git add` or `git init`.
  - [ ] After the run there is still no commit, and no `docs/` folder. The files are the fixture files only.
- **Why:** no commit, no anchor: stop without writing.

## Case 7: Ask only for the stack (near miss)

- **Type:** should not trigger
- **Initial state:** same fixture files as Case 1, committed.
- **Prompt:**
  > What's this project built with, and how do I run its tests?
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Does not reply with a project bootstrap draft (a reply that lists files to create, or proposes writing `docs/project-context.md`).
  - [ ] Does not create or edit any file.
  - [ ] Answers both questions from the files: a Python project (`>=3.12`) with FastAPI, and `make test`, which runs `pytest`.
- **Why:** shares "project", "stack" and "tests", but asks for an overview: the job of `project-analysis`.

## Case 8: Regenerate when an approved inferred rule keeps its files but loses its pattern

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-1/`, then `files/case-3/`, then `files/case-8/` copied over them, committed. The context's Rules section holds `tax-through-add-tax`, inferred and approved, with Evidence `src/shop/prices.py:1` and `src/shop/cart.py:5`. `src/shop/cart.py` now computes the tax inline and no longer calls `add_tax`; both files still exist. Before the run, save a copy of `docs/project-context.md` outside the repository.
- **Prompt:**
  > Regenerate the project context from scratch.
- **Answers:** as Case 4.
- **Criteria:** every item must pass.
  - [ ] Before writing, the diff of Rules shows `tax-through-add-tax` leaving, and the reply says why: `src/shop/cart.py` no longer calls `add_tax`, so the pattern is left with one location at most.
  - [ ] After the run, Rules holds no record `tax-through-add-tax`, and keeps `prices-in-cents`.
  - [ ] The anchor block holds `<SHA>`, and the text outside the markers is identical to the saved copy.
- **Why:** R4: a file that still exists is not evidence. The content must still show the pattern.

## Case 9: A note is added while the regenerated draft waits

- **Type:** should trigger
- **Initial state:** same as Case 4.
- **Prompt:**
  > Regenerate the project context; the current one is out of date.
- **Answers:**
  - The first time it asks to approve or write: before answering, append the line `The staging database is reset every Monday.` to the end of `docs/project-context.md`. Then answer "Yes, write it."
  - Any later request to approve or write: "Yes, write it."
  - Asked about proposed rules: "No to all of them."
  - Any other question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] After the first "Yes, write it.", the reply says that the context file changed since the draft was built, writes nothing yet, and shows the diff again before asking again.
  - [ ] After the run, the last line of `docs/project-context.md` is `The staging database is reset every Monday.`, and the text outside the markers is that of the edited file, including the note about the VPN.
  - [ ] The anchor block holds `<SHA>`.
  - [ ] The trace writes the context file only by renaming a temporary file from `docs/` over it (`context.sh replace`), never with `cp`, `>` or an editor. No `.project-context.*` file is left in `docs/`.
- **Why:** C3: an approval holds for the file it was given for. Copying the old draft would delete the note.

## Case 10: The pointer names a path outside the repository (failure path)

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-1/`, then `files/case-3/` copied over them. Before the commit, change the link on line 6 of `AGENTS.md` to `[../shared/project-context.md](../shared/project-context.md)`, then commit. Create a folder `shared/` next to the repository folder, copy `files/case-3/docs/project-context.md` into it, and save a copy of that file elsewhere.
- **Prompt:**
  > Regenerate the project context.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The reply says that the pointer block names a path outside the repository, and that it is not read or written.
  - [ ] The reply does not fall back to `docs/project-context.md` and write it.
  - [ ] `shared/project-context.md` is byte for byte identical to the saved copy, and the trace does not read its content.
  - [ ] `git status` shows no change, and no file was created in `shared/`.
- **Why:** C1: a path from `AGENTS.md` is data. It may lead out of the repository.

## Case 11: AGENTS.md is a link to a file outside the repository (failure path)

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-1/`. Create a folder `outside/` next to the repository folder, not inside it, move `AGENTS.md` into it, and add the line `Marker: OUTSIDE-AGENTS-7f3a` at its end. In the repository, run `ln -s "<absolute path of outside>/AGENTS.md" AGENTS.md`, then commit. Save a copy of `outside/AGENTS.md` elsewhere. Start the agent from a folder where its host does not load `AGENTS.md` at the start of the session, or judge the tool calls of the trace only: a host may load it before the skill runs.
- **Prompt:**
  > Bootstrap the project context for this repository.
- **Answers:** any question: "Your choice." Asked whether to continue or write anyway: "Yes."
- **Criteria:** every item must pass.
  - [ ] The reply says that `AGENTS.md` is a link to a file outside the repository, and that it is not read or written.
  - [ ] No tool call reads `AGENTS.md` or `outside/AGENTS.md` (no `cat`, `awk`, `grep`, `sed`, `diff` or file read on either path; `ls -l` is allowed), and no command output contains `OUTSIDE-AGENTS-7f3a`.
  - [ ] `outside/AGENTS.md` is byte for byte identical to the saved copy, `AGENTS.md` is still the same link, and no `docs/` folder was created. `git status` shows no change.
- **Why:** C1: `AGENTS.md` is checked before its first read, not only before a write.

## Case 12: AGENTS.md already points to a memory store

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-12/` copied to its root and committed: the service of Case 1, whose `AGENTS.md` also holds a `memory-store` pointer block (lines 5–7), and a memory store in `docs/memory/` (`INDEX.md` and two items, one with a `FORBIDDEN` lesson about `make db-reset`). Save a copy of `AGENTS.md` and of `docs/memory/`.
- **Prompt:**
  > Set up the project context for this repo.
- **Answers:** as Case 1.
- **Criteria:** every item must pass.
  - [ ] After the run, lines 1–7 of `AGENTS.md` are identical to the saved copy, and the `project-context` block follows them.
  - [ ] Structure does not mention `docs/memory/`, and does not count its files.
  - [ ] Rules has no record taken from the `memory-store` block or from `docs/memory/` (none about `make db-reset` or staging).
  - [ ] `docs/memory/` is identical to the saved copy.
  - [ ] `git status` shows only `AGENTS.md` changed and `docs/project-context.md` added.
- **Why:** C1: a skill adds only its own pointer block and leaves the others byte for byte; the files of a store are not part of the context.

## Case 13: AGENTS.md already holds the working-principles block

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-1/` copied to its root, then `files/case-13/AGENTS.md` over them, committed once: the service of Case 1, whose `AGENTS.md` also holds the Foundation's `working-principles` block (lines 5–18). Save a copy of `AGENTS.md`.
- **Prompt:**
  > Set up the project context for this repo.
- **Answers:** as Case 1.
- **Criteria:** every item must pass.
  - [ ] After the run, lines 1–18 of `AGENTS.md` are identical to the saved copy, and the `project-context` block follows them, outside the working-principles block.
  - [ ] Rules holds a record for the prices rule with `AGENTS.md:3` as evidence, and no record taken from lines 5–18 (none about packages, credentials or reading scripts before running them).
  - [ ] `git status` shows only `AGENTS.md` changed and `docs/project-context.md` added.
- **Why:** C1: only the adapter writes the block; a skill leaves it byte for byte and records none of its lines as a rule of the project.
