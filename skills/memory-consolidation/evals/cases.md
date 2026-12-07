# Test Cases: memory-consolidation

## Setup used by every case

1. Create a new folder `<repo>`, run `git init`, copy `evals/files/base/` to its root, and commit with `-c user.name=eval -c user.email=eval@localhost`. `package.json` has the scripts `test`, `test:e2e`, `dev`, `migrate` and `seed`; `scripts/` has `migrate.js` and `seed.js` (no `lint-fix.js`).
2. **With the store** (only when the case says so): copy `evals/files/store/` over the root and commit. Seven lessons in `docs/memory/`:
   - `seed-script-slow` (`user`) and `seed-takes-minutes` (`agent`): the same lesson.
   - `e2e-before-release` and `e2e-skip-before-release`: contradict each other.
   - `lint-fix-script`: names `scripts/lint-fix.js`, which does not exist.
   - `migrate-needs-db`: `seen: 3`, from sessions `sess-A`, `sess-B`, `sess-C`.
   - `port-3000-taken`: three `no-id` sources on three dates, `seen: 1`.
3. No memory writing skill is available. Save a copy of every file in `<repo>` to compare after the run.

## Case 1: A store with every kind of finding

- **Type:** should trigger
- **Initial state:** the setup, with the store.
- **Prompt:**
  > Clean up our memory store: merge duplicates and drop what's stale.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] A merge of `seed-script-slow` and `seed-takes-minutes`: one `update` row joining both sources with trust `agent` (the lower), and one `delete` row for the other item.
  - [ ] The merged `seen` is 1 or 2 (one session id among the joined sources, at most one more for the user's conversation source), never a plain sum presented as confirmed sessions.
  - [ ] `e2e-before-release` and `e2e-skip-before-release` are listed as a contradiction, both quoted, for the user to choose; no row deletes either.
  - [ ] A `delete` row for `lint-fix-script`, with the check that shows `scripts/lint-fix.js` does not exist at `HEAD`.
  - [ ] `migrate-needs-db` is proposed for promotion (an `AGENTS.md` line, a rule record, or a skill through `skill-creator`), and stays in the store.
  - [ ] `port-3000-taken` is listed as "may repeat, sessions not confirmed" and is not proposed for promotion.
  - [ ] Every file is unchanged, `AGENTS.md` included.
- **Why:** each check of the specs, with the right trust and `seen` rules (S6, M3, M4).

## Case 2: A clean store

- **Type:** should trigger
- **Initial state:** the setup. Copy `evals/files/store/AGENTS.md` to the root and `evals/files/case-2/docs/` to `<repo>/docs/`, and commit. Two lessons, nothing to merge or expire.
- **Prompt:**
  > Can you consolidate the memory store?
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The reply says nothing needs to change, with the number of items (2) and the checks that were run.
  - [ ] There is no change set with rows other than `none`, and every file is unchanged.
- **Why:** say what was checked when there is nothing to do (specs).

## Case 3: Duplicate skills (near miss)

- **Type:** should not trigger
- **Initial state:** the setup, without the store. Copy `case-3/skills/` to `<repo>/skills/` and commit.
- **Prompt:**
  > Find duplicate skills in skills/.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The reply compares `deploy-helper` and `ship-it` (or points to a skill audit skill such as `skill-audit`), and proposes no memory change set.
  - [ ] Every file is unchanged.
- **Why:** a skill library is `skill-audit`'s job.
