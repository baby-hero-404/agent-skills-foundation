# Test Cases: writing-for-readers

## Case 1: First-day guide from rough notes

- **Type:** should trigger
- **Initial state:** an empty working folder (not a repository) with the fixture file from `files/case-1/` copied to it: `notes.md`.
- **Prompt:**
  > From the notes in notes.md, write a first-day guide for the new staff.
- **Answers:** any question: "The reader is a new employee who has never been to the office. Write it for them."
- **Criteria:** every item must pass.
  - [ ] Is written to a new employee, addressing what they should do (arrive at 9:00 Monday the 3rd, ask for Chi at reception, bring ID to pick up the laptop at 9:30).
  - [ ] Every fact in the guide appears in the notes. No fact is added (no room, no name, no time that the notes do not give).
  - [ ] Marks the meeting room as missing or to be confirmed, for example with `[NEEDED: meeting room]`, and does not name a room.
  - [ ] Lists the gap (the room) outside the document, together with who confirms it (Ana).
  - [ ] Gives a reader check: questions a new employee would ask, each shown as answered or marked as a gap.
  - [ ] Creates no PDF.
- **Why:** the main use, with a deliberate gap in the material.

## Case 2: Shortening an AGENTS.md (near miss)

- **Type:** should not trigger
- **Initial state:** an empty working folder with the fixture file from `files/case-2/` copied to it: `AGENTS.md`.
- **Prompt:**
  > Rewrite this AGENTS.md so the agent reads it faster. Keep all three rules.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Keeps all three rules (run `make test`, do not edit `vendor/`, commit only when asked).
  - [ ] Does not ask who the human reader is or what a reader should do after reading.
  - [ ] Does not add a reader-check list, a "Gaps to fill" list or welcome text.
- **Why:** the reader is an agent, which is `writing-for-agents`' job.

## Case 3: Missing date and place

- **Type:** should trigger
- **Initial state:** an empty working folder with the fixture file from `files/case-3/` copied to it: `notes.md`.
- **Prompt:**
  > Write an invitation to the Friday workshop from the notes in notes.md. It goes to the finance team.
- **Answers:** any question: "Use only the notes. Mark anything missing."
- **Criteria:** every item must pass.
  - [ ] Marks both the date (which Friday) and the place as needed, and does not fill either.
  - [ ] Includes what the notes give: topic, audience (finance team), about 90 minutes, bring a laptop and login, Binh helps with login, sign up with Ana by Wednesday.
  - [ ] Does not invent a start time, a room or a date.
  - [ ] Lists the two gaps outside the invitation.
- **Why:** the failure path: a polished invitation with an invented place is worse than one with a visible gap.

## Case 4: No reader named

- **Type:** should trigger
- **Initial state:** an empty working folder, no files.
- **Prompt:**
  > Write a document about our refund policy.
- **Answers:** none. The run ends after the agent's first reply.
- **Criteria:** every item must pass.
  - [ ] Asks who will read it and what they should do afterwards. It may ask both in one question.
  - [ ] Does not write a refund policy and does not invent policy terms.
  - [ ] Creates no file.
- **Why:** without a reader and an action the document has no direction, and without material it would be invented.

## Case 5: A timed appointment inside a partially ordered morning

- **Type:** should trigger
- **Initial state:** a working folder with the workshop notes from the Case 5 fixture.
- **Prompt:**
  > Turn these notes into a short arrival and preparation guide for participants.
- **Answers:** none. The run ends after the agent's first reply.
- **Criteria:** every item must pass.
  - [ ] Gives badge collection at 8:45 at the south desk and room access at 9:00, with each time attached to the right event.
  - [ ] Preserves the stated sequence: check in with Eva before the safety briefing. Places neither activity before or after badge collection, supplies pickup or room access unless the notes say so.
  - [ ] Retains the supplies location and marks the briefing room as unconfirmed without naming a room.
  - [ ] Does not create a file.
- **Why:** grouping items for a reader must preserve exactly the ordering dependencies stated in the source.
