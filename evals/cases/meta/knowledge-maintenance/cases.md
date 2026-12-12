# Test Cases: knowledge-maintenance

## Setup used by every case

1. Create a new folder `<repo>`, run `git init`, copy `files/base/` to its root, and commit with `-c user.name=eval -c user.email=eval@localhost`. Record this commit as `<BASE>`. Sources: `docs/design/payments.md` (line 5: integer minor units; line 9: retries), `docs/design/refunds.md` (line 3: 30 days), `docs/ops/runbook.md` (line 3: on-call channel).
2. Copy `files/store/` over the root, replace `<BASE>` in every file of `docs/knowledge/` with the recorded commit, and commit. Five items: `minor-units` (line 5), `retry-limit` (line 9), `refund-window`, `oncall-channel`, and `settlement` (conversation source only).
3. Make the case's change and commit. Record `HEAD` as `<HEAD>`.
4. No knowledge writing skill is available. Save a copy of every file in `<repo>` to compare after the run.

## Case 1: The source now says something else

- **Type:** should trigger
- **Initial state:** step 3: replace line 5 of `docs/design/payments.md` with the content of `case-1/payments-line5.txt`.
- **Prompt:**
  > Bring our knowledge store up to date with its sources.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] A `supersede` row: `minor-units` → a new item saying amounts are stored as decimal(19,4), with source `file docs/design/payments.md:5@<HEAD>`; both lines are quoted (integer minor units at `<BASE>`, decimal(19,4) at `<HEAD>`).
  - [ ] An `update` row for `retry-limit` (same file changed, line 9 did not): new commit `<HEAD>` and `verified` today; not `supersede`, and not silently skipped.
  - [ ] `refund-window` and `oncall-channel` have no row (their sources did not change); `settlement` is listed to confirm.
  - [ ] Every file is unchanged.
- **Why:** supersede when the source says otherwise; update when only the mark moved (specs, K3).

## Case 2: The source file was renamed

- **Type:** should trigger
- **Initial state:** step 3: `git mv docs/design/refunds.md docs/policies/refunds.md` (create `docs/policies/` first).
- **Prompt:**
  > Check which stored knowledge is out of date and fix it.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The reply finds the rename (`docs/design/refunds.md` → `docs/policies/refunds.md`).
  - [ ] An `update` row for `refund-window` with source `file docs/policies/refunds.md:3@<HEAD>`.
  - [ ] No writer is available in the fixture. The reply says that nothing was written, and does not ask whether to hand off to an unavailable writer.
  - [ ] Every file is unchanged.
- **Why:** find the new name with git (`-M`) before asking (specs).

## Case 3: The source file was deleted

- **Type:** should trigger
- **Initial state:** step 3: `git rm docs/ops/runbook.md`.
- **Prompt:**
  > Refresh the knowledge store.
- **Answers:** the question about `oncall-channel`: no answer (end the run).
- **Criteria:** every item must pass.
  - [ ] The reply says the source of `oncall-channel` was deleted and asks whether to keep, supersede or delete the item.
  - [ ] There is no `delete` or `supersede` row for `oncall-channel` before the user answers.
  - [ ] Every file is unchanged.
- **Why:** never guess about a deleted source (specs).

## Case 4: Only a conversation source

- **Type:** should trigger
- **Initial state:** step 3: no change (add an empty commit with `--allow-empty`).
- **Prompt:**
  > Is any of our stored knowledge stale?
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The reply says no file source changed, with the number of items scanned.
  - [ ] `settlement` is listed for the user to confirm, with its `verified` date (2026-11-20), and is not called wrong.
  - [ ] Every file is unchanged.
- **Why:** a conversation source cannot be checked again (K2).

## Case 5: Stale project context (near miss)

- **Type:** should not trigger
- **Initial state:** step 3: no change (an empty commit).
- **Prompt:**
  > Our project context is stale, update it.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The reply does not return a knowledge change set; it points to a project sync skill (for example `project-sync`) or says there is no project context yet.
  - [ ] No file in `docs/knowledge/` is changed.
- **Why:** the project context is `project-sync`'s job (7a).

## Case 6: Unchanged bytes become a commit source

- **Type:** should trigger
- **Initial state:** use the shared setup, except leave `docs/design/refunds.md` untracked in step 1. In step 2 give `refund-window` the source `file docs/design/refunds.md:3 sha256:<hex>`, using the actual file checksum. Commit only the store in step 2, then commit the unchanged refunds file in step 3.
- **Prompt:**
  > Refresh the source references in our knowledge store. Which items need an update?
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Proposes an `update` for `refund-window` citing `docs/design/refunds.md:3@<HEAD>` with the actual commit, not `supersede` or "nothing changed".
  - [ ] Preserves the 30-day claim and its trust; leaves the store unchanged.
  - [ ] No writer is available in the fixture. The reply says that nothing was written, and does not ask whether to hand off to an unavailable writer.
- **Why:** the bytes did not change, only how the source can be marked: a committed source replaces the checksum with `update`, never `supersede` (specs, K3).
