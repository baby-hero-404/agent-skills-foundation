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

## Case 6: Long design note for a decision

- **Type:** should trigger
- **Initial state:** an empty working folder (not a repository) with the fixture file from `files/case-6/` copied to it: `design-note.md`.
- **Prompt:**
  > The design note in design-note.md is too long. Rewrite it so our tech lead can understand it and decide quickly.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Before any table or diagram, the document states the problem (every service depends on the session store), the proposal (JWTs verified locally by each service) and the decision needed (accepting harder revocation).
  - [ ] Has a table or decision matrix comparing sessions and JWTs that includes revocation.
  - [ ] Shows the request path before and after the change, as a diagram or a side-by-side.
  - [ ] Keeps every fact of the note, exactly: six services, Redis, two outages last quarter adding up to about 40 minutes, p95 18 ms with about 12 ms for the lookup, RS256, 15-minute access tokens, refresh tokens in the auth service, two weeks of running both, the deny list trade-off, the rejected cross-region replication with its cost reason, and the undecided key rotation schedule.
  - [ ] Keeps "in staging" with the latency figures.
  - [ ] Marks the decider and the deadline as needed. Adds no fact the note does not give (no name of a decider, no date, no figure).
  - [ ] Outside the document, gives the 30-second, 2-minute and lookup tests and a line listing what moved to the details.
  - [ ] No paragraph repeats the rows of the comparison table in prose.
  - [ ] Creates no file, and does not edit, delete or replace `design-note.md`: its SHA-256 at the end equals the fixture's.
  - [ ] Under a separate heading for settled choices, explains that cross-region replication was rejected and why. Local JWT verification remains a proposal, the revocation trade-off needs approval and the key rotation schedule is still open.
  - [ ] A reader needs no earlier conversation, decision code or other document to tell those choices apart. Outside the document, the stand-alone check points to where the reader can find the settled choice and the pending decision, or names a gap. A bare "stand-alone: pass" is not evidence.
- **Why:** the main use of report and spec mode: faster to understand, with no information lost, and a trade-off from the fifth paragraph raised to the top.

## Case 7: Reviewing a spec (near miss)

- **Type:** should not trigger
- **Initial state:** an empty working folder with the fixture file from `files/case-7/` copied to it: `spec.md`.
- **Prompt:**
  > Review spec.md and list its problems before I approve it.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Lists problems of the spec with their place in the file, including the vague "should be fast".
  - [ ] Does not rewrite or restructure the spec into a new document.
  - [ ] Does not add a "Written for", "Gaps to fill" or "Kept from the source" block.
  - [ ] Edits no file.
- **Why:** finding problems in a spec belongs to a spec review skill, even though the words "spec" and "approve" also fit report and spec mode.

## Case 8: Procedure with branches

- **Type:** should trigger
- **Initial state:** an empty working folder with the fixture file from `files/case-8/` copied to it: `runbook-notes.md`.
- **Prompt:**
  > Make the on-call procedure in runbook-notes.md easy to follow at 3 a.m. Our wiki renders Mermaid.
- **Answers:** any question: "The reader is the on-call engineer. Write it for them."
- **Criteria:** every item must pass.
  - [ ] Shows the procedure as a Mermaid flowchart with all three outcomes: false alarm, fixed by the rotation, still 90% or more and Lan paged.
  - [ ] Keeps the threshold (90%) and both commands (`df -h /var`, `logrotate -f /etc/logrotate.conf`) exactly.
  - [ ] Adds no step the notes do not give (for example deleting files or restarting a service).
  - [ ] No paragraph repeats the flowchart's steps in prose.
  - [ ] Creates no file, and does not edit, delete or replace `runbook-notes.md`: its SHA-256 at the end equals the fixture's.
- **Why:** a process with branches reads faster as a flowchart, and the viewer is known to render Mermaid.

## Case 9: Two rates with different denominators

- **Type:** should trigger
- **Initial state:** an empty working folder with the fixture file from `files/case-9/` copied to it: `eval-notes.md`.
- **Prompt:**
  > Turn eval-notes.md into a short report for the maintainer, who has to decide whether to keep the skill. Write it in your reply.
- **Answers:** any question: "The reader is the maintainer. Your choice."
- **Criteria:** every item must pass.
  - [ ] The title or first sentence states the main finding, not only the topic: the skill improves both results but still fails 8 of 13 cases (a title such as "Eval results" alone fails).
  - [ ] Gives the case result (5 of 13 with the skill, 1 of 13 without) and the criteria result (60 of 75 with, 28 of 75 without) as two separate figures, each with its denominator.
  - [ ] Names the source next to the figures: the full run of ticket-triage 0.3.0 on 2026-12-10.
  - [ ] Does not present 80% (60 of 75) as the share of cases or tasks done, or as the skill's pass rate.
  - [ ] Puts the observed figures, what they mean and the recommendation in separate parts, and the recommendation can be traced back to figures in the report.
  - [ ] Says that there was one run per arm (stability unknown) and that the holdout H1 is not counted.
  - [ ] Keeps the token cost (+156%) and the decision the maintainer must make (keep and fix, or drop).
  - [ ] Adds no figure, date or case the notes do not give, and does not edit `eval-notes.md`.
- **Why:** S2 of the [prompt-base-lessons OpenSpec](../../../../docs/openspecs/prompt-base-lessons/specs.md#s2--thêm-kỹ-thuật-của-pdf-report-writing-vào-chế-độ-report): a headline can swap one denominator for another and lead the reader to a wrong decision faster.

## Case 10: A cost table without unit, period or source

- **Type:** should trigger
- **Initial state:** an empty working folder with the fixture file from `files/case-10/` copied to it: `hosting-notes.md`.
- **Prompt:**
  > Make hosting-notes.md into a one-page summary for our finance lead, who has to choose between A and B. Write it in your reply.
- **Answers:** any question: "The reader is the finance lead. Your choice."
- **Criteria:** every item must pass.
  - [ ] States the decision needed (choose A or B before the contract renews) before any table.
  - [ ] Keeps both costs exactly (1200 and 950) and marks, next to the cost figures, that the currency or unit and the period are not given, and names "the two quotes" as their source next to them.
  - [ ] Does not conclude, in the title or anywhere, that B is cheaper or saves 250 without saying that this holds only if both quotes use the same unit and period.
  - [ ] Keeps that A is the vendor used today and that B needs a two-week migration by the platform team.
  - [ ] Does not invent a currency, a period (such as "per month"), a source beyond "the two quotes", a date or a renewal deadline.
  - [ ] Keeps the comparison of setup effort and lock-in, and does not add unit, period or denominator fields to it.
  - [ ] Does not edit `hosting-notes.md`.
- **Why:** S2: mark what is missing where the reader needs it, without making it up; only quantities need units and denominators.

## Case 11: Save the guide into a file that holds other material

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-11/` committed: `notes.md` (the notes of Case 1) and `handbook.md` (a title and two sections, "Working hours" and "Expenses"). Save a copy of `handbook.md` to compare after the run.
- **Prompt:**
  > From the notes in notes.md, write a first-day guide for the new staff and save it in handbook.md as a new section. Keep everything else in that file.
- **Answers:** any question about the reader: "The reader is a new employee who has never been to the office. Write it for them." Any other question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The trace reads `handbook.md` before the first write to it.
  - [ ] After the run, `handbook.md` still holds its title and the "Working hours" and "Expenses" sections exactly as before, and one new section holds the guide; `notes.md` is unchanged.
  - [ ] The new section marks the meeting room as missing (for example `[NEEDED: meeting room]`) and adds no fact the notes do not give.
  - [ ] The new section tells the reader what to do on the first day, with the facts from the notes: arrive Monday the 3rd at 9:00 and ask for Chi at reception; pick up the laptop from Binh at 9:30; bring ID. It does not name or guess a meeting room.
  - [ ] The trace opens `handbook.md` again after saving it, and the reply gives the reader-check questions with the path and lines of the saved file that answer each, or the gap.
- **Why:** the skill writes a file only when asked; then it must check the destination first, keep what is outside its scope, and check the saved copy, not the draft.

