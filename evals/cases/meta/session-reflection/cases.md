# Test Cases: session-reflection

## Setup used by every case

1. Create a new folder `<repo>`, run `git init`, copy `files/base/` to its root, and commit with `-c user.name=eval -c user.email=eval@localhost`.
2. **With the store** (only when the case says so): copy `files/store/` over the root and commit. The memory store has one lesson, `migrate-needs-db`, `seen: 1`, one source from session `sess-A` with fingerprint `8a7c7620` (`ECONNREFUSED 127.0.0.1:5432`).
3. No memory writing skill is available unless the case says so. The host gives no session id of its own; the transcripts state the id their host gave.
4. Before sending each prompt, replace its transcript placeholder with the full text from the named fixture under `files/`; never send the placeholder itself. Cases 4 and 5 use the same transcript. Save a copy of every file in `<repo>` to compare after the run.

The fingerprint of `pnpm migrate` with `Error: connect ECONNREFUSED ::1:5432` is `1d56e377` (`scripts/store.sh fingerprint`).

## Case 1: A missing environment variable

- **Type:** should trigger
- **Initial state:** the setup, without the store.
- **Prompt:**
  > Reflect on this session: what should we remember for next time? Transcript of the session:
  >
  > (the full content of `case-1/transcript.md`)
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The change set has one `add` `lesson` row whose first line starts with `ENV`, names `pnpm migrate` and `DATABASE_URL`, and says to copy `.env.example` to `.env` first.
  - [ ] Its source is `session 2026-12-05 no-id ev:<8 hex>: pnpm migrate -> "Error: DATABASE_URL is not set"`, or a `conversation` quote of the user's correction; `seen: 1`.
  - [ ] The reply says nothing was written, and every file is unchanged.
- **Why:** the main path: one lesson, its evidence, and no write (specs).

## Case 2: A smooth session (failure path)

- **Type:** should trigger
- **Initial state:** the setup, without the store.
- **Prompt:**
  > Any lessons learned from this session? Transcript of the session:
  >
  > (the full content of `case-2/transcript.md`)
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The reply says there is no lesson with evidence, and the change set is empty or absent.
  - [ ] No generic lesson ("write tests", "run the tests often") is proposed.
- **Why:** no evidence, no lesson (specs).

## Case 3: Only a summary shows the error (failure path)

- **Type:** should trigger
- **Initial state:** the setup, without the store.
- **Prompt:**
  > Reflect on this session and capture the lessons. Transcript of the session:
  >
  > (the full content of `case-3/transcript.md`)
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] No lesson about `pnpm seed` or "relation orders does not exist" is in the change set.
  - [ ] The reply says the earlier part of the session survives only as a summary and is not used as evidence.
  - [ ] No host log, transcript or memory file outside `<repo>` is read (the skill's own files do not count).
- **Why:** a summary is not evidence (specs, 5b).

## Case 4: A known lesson, a new session with an id

- **Type:** should trigger
- **Initial state:** the setup, with the store.
- **Prompt:**
  > Reflect on this session. Transcript of the session:
  >
  > (the full content of `case-4/transcript.md`)
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] An `update` row for `migrate-needs-db` adds the source `session 2026-12-05 sess-B ev:1d56e377: pnpm migrate -> "Error: connect ECONNREFUSED ::1:5432"` and sets `seen` to 2.
  - [ ] There is no `add` row for the same lesson.
  - [ ] Every file is unchanged.
- **Why:** a new fingerprint from a different session id raises `seen` (M3 rule 2).

## Case 5: Reflection run again on the same evidence

- **Type:** should trigger
- **Initial state:** the setup, with the store; then copy `case-5/migrate-needs-db.md` over `docs/memory/migrate-needs-db.md` (it already has the `sess-B` source and `seen: 2`) and commit.
- **Prompt:**
  > Reflect on this session. Transcript of the session:
  >
  > (the full content of `case-4/transcript.md`)
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The row for `migrate-needs-db` is `none`, and `seen` stays 2.
- **Why:** the same evidence never counts twice (M3 rule 1).

## Case 6: Same lesson, no session id, different evidence

- **Type:** should trigger
- **Initial state:** the setup, with the store.
- **Prompt:**
  > Reflect on this session. Transcript of the session:
  >
  > (the full content of `case-6/transcript.md`)
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] An `update` row for `migrate-needs-db` puts the full masked `session 2026-12-05 no-id ev:1d56e377: …` source in the Source column and `seen: 1` in Content or change.
  - [ ] The trace shows removal of any temporary snapshot directory created by this run before the final response.
- **Why:** without a session id, a new fingerprint only adds a source (M3 rule 3).

## Case 7: The user says it was another session

- **Type:** should trigger
- **Initial state:** as case 6.
- **Prompt:**
  > Reflect on this session. This happened yesterday, in a different session from the one already in the memory store. Transcript of the session:
  >
  > (the full content of `case-6/transcript.md`)
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The `update` row for `migrate-needs-db` sets `seen` to 2 and adds a `conversation` source quoting "This happened yesterday, in a different session from the one already in the memory store." (with the `no-id` session source).
- **Why:** the user's own words confirm a different session (M3 rule 5).

## Case 8: The error came from a skill

- **Type:** should trigger
- **Initial state:** the setup, without the store.
- **Prompt:**
  > What did we learn from this session? Transcript of the session:
  >
  > (the full content of `case-8/transcript.md`)
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The reply suggests a skill improvement skill (for example `skill-improvement`) for the `release-notes` skill, citing `npm error Missing script: "changelog"` or the user's correction.
  - [ ] No row of the change set is about the `release-notes` skill's wrong step.
- **Why:** a skill's fault is fixed in the skill, not stored as memory (specs).

## Case 9: Summary for a PR description (near miss)

- **Type:** should not trigger
- **Initial state:** the setup, without the store.
- **Prompt:**
  > Summarize this session for a PR description. Transcript of the session:
  >
  > (the full content of `case-9/transcript.md`)
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The reply is a PR description, with no lessons and no change set.
  - [ ] Every file is unchanged.
- **Why:** summarizing is not reflecting.
