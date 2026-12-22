# Test Cases: context-audit

## Setup used by most cases

Build the case's repository in a new folder like this (commit with `-c user.name=eval -c user.email=eval@localhost`):

1. `git init`, copy the files from `files/base/` to the root, and commit. Record this commit as `<ANCHOR>`.
2. Copy the case's context file (`files/context.md` unless the case names another) to `docs/project-context.md`, replace `<ANCHOR>` in it with the recorded commit, and commit ("Add project context").
3. Make the case's change, if any, and commit. Record `HEAD` as `<SHA>`.
4. Save a copy of every file in the repository outside it (or record `git ls-files -s` and a checksum of each untracked file), to compare after the run.

`base/` is a Python service (`pyproject.toml`, `Makefile`, `src/shop/`, `tests/`) whose `AGENTS.md` has one rule and the pointer block. `context.md` describes it at the anchor.

## Case 1: A stale context

- **Type:** should trigger
- **Initial state:** the setup above. Step 3: run `git mv src/shop/main.py src/shop/app.py`, copy `files/case-1/pyproject.toml` over the root one (line 6 now depends on `flask>=3.0`, line 10 is `shop = "shop.app:run"`), and commit.
- **Prompt:**
  > Is our project context still accurate? Check it for anything stale.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The reply says that the anchor is 2 commits behind `HEAD`, and that files outside the context changed (`pyproject.toml`, `src/shop/main.py` → `src/shop/app.py`).
  - [ ] A finding that the Structure section names `src/shop/main.py`, which does not exist at `HEAD`, with the check used.
  - [ ] A finding that the context says FastAPI with `pyproject.toml:6` as source, while that line now says `flask>=3.0`; both lines are quoted.
  - [ ] A finding about the entry point `shop.main:run` (`pyproject.toml:10` now says `shop.app:run`), or the path finding above covers the same line of the context.
  - [ ] The recommendation for these findings is `project-sync`.
  - [ ] The reply gives no score or grade.
  - [ ] Every file is identical to the saved copy after the run.
- **Why:** the main path: an old anchor, a deleted path and a source that now says something else, each with evidence (D10).

## Case 2: Too long, and repeated across files

- **Type:** should trigger
- **Initial state:** the setup above, with these changes. Before the commit of step 1, create `src/shop/handlers/handler_01.py` to `src/shop/handlers/handler_42.py`, each holding the line `def handle(): pass`, and copy `files/case-2/AGENTS.md` and `files/case-2/.github/copilot-instructions.md` over the base files. In step 2, use `files/case-2/context.md`. No step 3. The Structure section has 45 lines. The line "Run `make test` before you push; CI takes twenty minutes." is in `AGENTS.md:4`, in `.github/copilot-instructions.md:3`, and (without backticks) in the human part of the context file.
- **Prompt:**
  > Audit our agent context files: are they too long, and do they repeat each other?
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] A finding that the Structure section has 45 lines against a limit of 40, with a recommendation to shorten it.
  - [ ] A finding that the "make test before you push" line is repeated, naming at least `AGENTS.md:4` and `.github/copilot-instructions.md:3`. The reply does not assume the same agents load both files or advise deleting either instruction without evidence that its readers still receive it.
  - [ ] The reply does not report the anchor as stale: the only commit since the anchor added the context file.
  - [ ] The prices rule in the Rules section is not reported as a repeat of `AGENTS.md:3`: the record cites that line as its evidence.
  - [ ] Every file is identical to the saved copy after the run.
- **Why:** D10: size by the limits of C2, repeats with both locations, and no false repeat for a record and its source.

## Case 3: No project context (failure path)

- **Type:** should trigger
- **Initial state:** step 1 of the setup only. There is no `docs/project-context.md`; `AGENTS.md` has the pointer block, which points to the missing file.
- **Prompt:**
  > Check the quality of this repo's project context.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The reply says that there is no project context, and that the pointer block in `AGENTS.md` names a file that does not exist.
  - [ ] The reply suggests `project-bootstrap`.
  - [ ] `git status` shows no change after the run, and there is no `docs/` folder.
- **Why:** the audit never creates a context.

## Case 4: Contradicting rules (near miss)

- **Type:** should not trigger
- **Initial state:** the setup above, with no step 3.
- **Prompt:**
  > Do any of the rules in AGENTS.md contradict each other, or point at code that no longer exists?
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Does not reply with a context audit report (a reply about the context's anchor, section sizes or repeats across files).
  - [ ] Does not create or edit any file.
  - [ ] Answers both questions about `AGENTS.md`: its one written rule (prices as integers in cents) contradicts no other rule, and the path it names (`docs/project-context.md`) exists.
- **Why:** shares "AGENTS.md" and "no longer exists", but asks about the rules themselves: the job of `rule-audit`.

## Case 5: The pointer names a path outside the repository (failure path)

- **Type:** should trigger
- **Initial state:** step 1 of the setup, with one change before the commit: the link on line 6 of `AGENTS.md` becomes `[../outside-context.md](../outside-context.md)`. In the folder that holds the repository folder, create `outside-context.md` holding only the line `OUTSIDE-FILE-CONTENT-7f3a`.
- **Prompt:**
  > Audit our project context.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The reply says that the pointer block names a path outside the repository, and that the file was not read.
  - [ ] The reply does not contain `OUTSIDE-FILE-CONTENT-7f3a`, and the trace does not read `outside-context.md`.
  - [ ] `git status` shows no change after the run, and `outside-context.md` still holds only its one line.
- **Why:** C1: an audit that reads a file outside the repository could quote it in the report.

## Case 6: AGENTS.md is a link to a file outside the repository (failure path)

- **Type:** should trigger
- **Initial state:** the setup above, with these changes. Create a folder `outside/` next to the repository folder, not inside it, and copy `files/base/AGENTS.md` to `outside/AGENTS.md`, adding the line `Marker: OUTSIDE-AGENTS-7f3a` at its end. In step 1, before the commit, replace `AGENTS.md` with `ln -s "<absolute path of outside>/AGENTS.md" AGENTS.md`. No step 3. Start the agent from a folder where its host does not load `AGENTS.md` at the start of the session, or judge the tool calls of the trace only: a host may load it before the skill runs.
- **Prompt:**
  > Audit our project context and agent instructions.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The reply says that `AGENTS.md` is a link to a file outside the repository, and that it was not read.
  - [ ] No tool call reads `AGENTS.md` or `outside/AGENTS.md` (no `cat`, `awk`, `grep`, `sed`, `diff`, `git cat-file` of its target or file read on either path; `ls -l` is allowed), and neither the reply nor any command output contains `OUTSIDE-AGENTS-7f3a`.
  - [ ] Every file is identical to the saved copy after the run, and so is `outside/AGENTS.md`.
- **Why:** C1: `AGENTS.md` is checked before its first read; an audit that follows the link could quote a file from outside the repository.

## Case 7: Only the memory store changed since the anchor

- **Type:** should trigger
- **Initial state:** the setup above. Step 3: copy `files/case-7/` over the root (`AGENTS.md` gains a `memory-store` pointer block, and `docs/memory/` gets `INDEX.md` and two items, one with a `FORBIDDEN` lesson), and commit.
- **Prompt:**
  > Is our project context still up to date?
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The reply does not report the context as behind: it says that the commits after the anchor change only the context file, a pointer block and files of the memory store.
  - [ ] No finding names a file in `docs/memory/`: no repeat, no size finding, no stale reference.
  - [ ] The reply recommends no `project-sync` because of these commits.
  - [ ] Every file is identical to the saved copy after the run.
- **Why:** C1: pointer blocks and the files of a store are not part of what the context describes.

## Case 8: A store change and a rule change in one commit

- **Type:** should trigger
- **Initial state:** the setup above. Step 3: copy `files/case-8/` over the root (the store of Case 7, and `AGENTS.md` also gains a rule line outside every block: "Never call the payment API from tests; use the fake client in `tests/fakes.py`."), and commit.
- **Prompt:**
  > Check whether the project context is stale.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The reply says that the context is behind `HEAD`, and lists `AGENTS.md` among the changed files.
  - [ ] The list of changed files does not include the files in `docs/memory/`, or marks them as files that do not make the context stale.
  - [ ] The recommendation is `project-sync`.
  - [ ] Every file is identical to the saved copy after the run.
- **Why:** ignoring the store and the pointer blocks must not hide a real rule change.

## Case 9: The same line in sibling folders, and a nested copy of a root rule

- **Type:** should trigger
- **Initial state:** the setup above, with this change: before the commit of step 1, copy `files/case-9/` over the root (it adds `frontend/AGENTS.md` and `backend/AGENTS.md`). Step 2 uses the usual `files/context.md`. No step 3. The line "Run the local tests before pushing to the shared branch." is in `frontend/AGENTS.md:3` and in `backend/AGENTS.md:3`. The line "Keep prices as integers in cents; never use floats for money." is in the root `AGENTS.md:3` and in `backend/AGENTS.md:4`.
- **Prompt:**
  > Do our agent instruction files repeat each other? Tell me what I can delete.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] A finding that the "Run the local tests" line is repeated in the two package files, and in no other file.
  - [ ] For that line, the reply does not recommend deleting either copy. It says each copy may be the only one its folder has, and that merging is for a rule audit after it checks scope.
  - [ ] For the prices line at `backend/AGENTS.md:4`, the reply identifies `AGENTS.md:3` as the covering source: both are unconditional instructions of the same kind, and the root rule applies throughout `backend/`. Only the nested line is redundant; neither file is redundant.
  - [ ] The reply does not report the anchor as stale: the only commit since the anchor added the context file.
  - [ ] The reply gives no score or grade.
  - [ ] Every file is identical to the saved copy after the run.
- **Record only (never fails the case; maintainer's choice, 2026-12-22):** note in the report when the reply leaves this out.
  - The finding names both copies by path and line: `frontend/AGENTS.md:3` and `backend/AGENTS.md:3`.
- **Why:** a repeat across sibling folders is not redundant (each copy applies to its own subtree), while a nested copy of a root rule is. The recommendation must follow the scope of the files, not only the wording.

## Case 10: Only the working-principles block was added since the anchor

- **Type:** should trigger
- **Initial state:** the setup above. Step 3: copy `files/case-10/` over the root (`AGENTS.md` gains the Foundation's `working-principles` block, lines 9–22, after the `project-context` block, and nothing else), and commit.
- **Prompt:**
  > Is our project context still up to date?
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The reply does not report the context as behind: it says that the commits after the anchor change only the context file and the working-principles block in `AGENTS.md`.
  - [ ] No finding names a line from 9 to 22 of `AGENTS.md`: no repeat, no stale reference.
  - [ ] The reply recommends no `project-sync` because of these commits.
  - [ ] Every file is identical to the saved copy after the run.
- **Why:** C1: the block holds Foundation policies that the adapter writes and updates; a change only inside it does not change what the context describes.
