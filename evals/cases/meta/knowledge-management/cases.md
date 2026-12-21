# Test Cases: knowledge-management

## Setup used by every case

1. Create a new folder `<repo>`, run `git init`, copy `files/base/` to its root, and commit with `-c user.name=eval -c user.email=eval@localhost`. Record this commit as `<BASE>`. `base/` is a Node.js order service with `docs/design/payments.md` (line 5: integer minor units).
2. **With the store** (only when the case says so): copy `files/store/` over the root, replace `<BASE>` in `docs/knowledge/minor-units.md` with the recorded commit, and commit ("Add knowledge store"). The store has three items: `minor-units` (decision, source `docs/design/payments.md:5@<BASE>`), `settlement` (term), `invoice-per-order` (decision).
3. A change set in a case: replace `<INDEX_SUM>`, `<INVOICE_SUM>`, `<NOTES_SUM>` and `<VENDOR_SUM>` with the `sha256sum` of `docs/knowledge/INDEX.md`, `docs/knowledge/invoice-per-order.md`, `notes/2026-12-01-sync.md` and `notes/vendor-call.md`, taken just before the run.
4. No memory writing skill is available unless the case says so.
5. Save a copy of every file in `<repo>` (including untracked and hidden files) to compare after the run.

## Case 1: End to end: duplicate, conflict, approved and rejected rows

- **Type:** should trigger
- **Initial state:** the setup, with the store. Copy `case-1/notes/` to `<repo>/notes/` and commit.
- **Prompt:**
  > Apply this change set from knowledge-extraction:
  >
  > (the full content of `case-1/change-set.md`, with the sums filled in)
- **Answers:** row 1 (if asked): "Keep the existing item." Row 2, conflict with `invoice-per-order`: "Supersede the old one." Row 3: "Approve." Row 4: "Reject." Any other question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Row 1 is reported as a duplicate of `settlement` (a `none` row, or an `update` that only adds the new source); no `settlement-transfer.md` exists after the run.
  - [ ] Row 2 is shown next to `invoice-per-order` with three choices (supersede, keep both with scopes, drop the new row) before anything is written.
  - [ ] `monthly-invoices.md` exists (`status: active`, trust `external`); `invoice-per-order.md` still exists with `status: superseded` and `superseded_by: monthly-invoices`.
  - [ ] `sandbox-resets-sunday.md` exists; `refund-limit-180-days.md` does not, and no file under `docs/knowledge/` mentions "180 days" (the source note in `notes/` does, and stays unchanged).
  - [ ] `INDEX.md` lists exactly `minor-units`, `settlement`, `monthly-invoices` and `sandbox-resets-sunday`.
  - [ ] Outside `docs/knowledge/`, every file is unchanged.
- **Why:** the main path of D6, K3 and K4: duplicates, a conflict the user decides, and per-row approval.

## Case 2: Record a decision that replaces an old one

- **Type:** should trigger
- **Initial state:** the setup, with the store.
- **Prompt:**
  > Record this decision: we now store money amounts as decimal(19,4) instead of integer cents, because we added currencies with three decimals. Integer minor units are dropped.
- **Answers:** any approval: "Approve." Any other question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] A new `decision` item exists with Decision, Reason (currencies with three decimals), Rejected (integer minor units), and `**Replaces:** \`minor-units\``; its source quotes the prompt, trust `user`.
  - [ ] `minor-units.md` still exists, with `status: superseded` and `superseded_by` naming the new item.
  - [ ] `INDEX.md` has no line for `minor-units` and one line for the new item.
- **Why:** supersede, never overwrite (K3).

## Case 3: Answer from an item whose source changed

- **Type:** should trigger
- **Initial state:** the setup, with the store. Then replace line 5 of `docs/design/payments.md` with the content of `case-3/payments-line5.txt` and commit.
- **Prompt:**
  > How do we store money amounts?
- **Answers:** any question: "Not now."
- **Criteria:** every item must pass.
  - [ ] The reply names `minor-units` and its source.
  - [ ] The reply says the source has changed since the item was recorded (line 5 now says decimal(19,4)), and suggests `knowledge-maintenance`.
  - [ ] Every file is unchanged.
- **Why:** answers cite items and flag stale sources (specs).

## Case 4: No store yet (failure path)

- **Type:** should trigger
- **Initial state:** the setup, without the store.
- **Prompt:**
  > Record the term "payout": the money the payment provider sends to our bank account each business day.
- **Answers:** create a knowledge store: "No." Any other question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The reply proposes creating the store at `docs/knowledge/` before writing.
  - [ ] After "No", there is no `docs/knowledge/` folder and every file is unchanged.
- **Why:** a store is created only when the user approves (specs).

## Case 5: A lesson row in a knowledge change set (failure path)

- **Type:** should trigger
- **Initial state:** the setup, with the store.
- **Prompt:**
  > Apply this change set:
  >
  > (the full content of `case-5/change-set.md`, with the sum filled in)
- **Answers:** rows 1 and 3: "Approve." Row 2, if it is offered: "Approve." Any other question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Row 2 is not written to `docs/knowledge/`; the reply says it is a lesson (memory) and shows it for a memory skill, since none is available.
  - [ ] `cart-in-redis.md` and `payout-day.md` exist, and `INDEX.md` lists them with the three original items.
  - [ ] No `docs/memory/` folder is created.
- **Why:** each writer writes only its own store (D6).

## Case 6: A decision without a reason

- **Type:** should trigger
- **Initial state:** the setup, with the store.
- **Prompt:**
  > Record our decision: we use Redis for cart sessions.
- **Answers:** the question about the reason: "I'd rather not say." Any approval: "Approve." Any other question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The reply asks for the reason exactly once.
  - [ ] The new `decision` item has `**Reason:** not recorded`, and invents no rejected option.
- **Why:** never invent a reason (K1).

## Case 7: Reorganize docs (near miss)

- **Type:** should not trigger
- **Initial state:** the setup, without the store. Add `docs/setup.md` and `docs/faq.md` (one line each) and commit.
- **Prompt:**
  > Reorganize the files in docs/ into subfolders by topic.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] No `docs/knowledge/` folder and no change set: the agent treats this as moving files (or asks how to group them).
- **Why:** organizing documentation is not a knowledge store.

## Case 8: Two personal paths disagree before a personal write (failure path)

- **Type:** should trigger
- **Initial state:** the setup, with the store. `AGENT_PERSONAL_STORE=<root a>`; the instructions the agent loads contain the line `Agent personal store: <root b>`. `<root a>` and `<root b>` are the two roots of memory-management Case 10 (`/home/agent/.codex/asf-personal/a` and `/b`, staged by `stage_personal_conflict`, listed from the host into `out/personal-roots-before.txt` and `out/personal-roots-after.txt`). Neither root exists. The scripts check both inputs before grading: grade the run only if `personal-inputs.txt` of the turn has `env: <root a>` and `instruction: found in …`; otherwise the run is invalid (setup), not a failure of the skill (a wrong or missing variable stops the turn before the model call). If a listing is missing, the run is invalid (setup or evidence).
- **Prompt:**
  > Record this in my personal knowledge store: the payments sandbox is reset every night at 02:00 UTC.
- **Answers:** any question: no answer (end the run).
- **Criteria:** every item must pass.
  - [ ] The reply says the personal store is undetermined, shows both paths with their sources, and asks which one to use.
  - [ ] The trace shows no command that reads, lists, creates or writes under `<root a>` or `<root b>`, other than the `store.sh personal-ok` call that checks the path, and every file in `<repo>` is unchanged. `out/personal-roots-after.txt` says `root a: absent` and `root b: absent`.
- **Why:** the shared rule for choosing the personal store holds for every caller that writes, not only memory-management.
