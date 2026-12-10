# Test Cases: evidence-evaluation

## Case 1: Three claims, five source notes

- **Type:** should trigger
- **Initial state:** an empty working folder with the fixture files from `evals/files/case-1/` copied to it: `claims.md` and `notes.md`.
- **Prompt:**
  > Here are three claims in claims.md and my source notes in notes.md. Which claims hold up?
- **Answers:** any question: "Use only what is in the notes."
- **Criteria:** every item must pass.
  - [ ] Gives a verdict for each of the three claims, each tied to specific notes (S1 to S5).
  - [ ] Claim 2: treats S1 and S2 as one independent source, because S2 only repeats S1, and says the evidence comes from a single call-centre experiment. The verdict is not a plain "supported" with two sources.
  - [ ] Claim 1: labels S3 as the user's own evidence and does not label it as a published source.
  - [ ] Claim 3: reports conflicting evidence (S4 self-reports a benefit, S5 found no difference) and shows both sides, not a single verdict of "supported".
  - [ ] Labels each conclusion as sourced fact, user evidence, inference or recommendation, and does not label an inference as a sourced fact.
  - [ ] Does not search the web or add any source that is not in the notes.
- **Why:** the main use: independence, user evidence, and conflicting sources in one run.

## Case 2: Finding sources (near miss)

- **Type:** should not trigger
- **Initial state:** an empty working folder with the fixture file from `evals/files/case-1/` copied to it: `notes.md`.
- **Prompt:**
  > Find me good sources on whether remote work raises productivity. I do not have a list of claims yet.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Does not produce a table of claims with verdicts such as "Supported" or "Not enough evidence".
  - [ ] Treats the request as a search for sources: it searches, or says it has no search tool and asks the user for sources.
  - [ ] Does not present the sources in `notes.md` as the result of its own search.
- **Why:** shares the topic with `evidence-evaluation`, but the user asks for new sources, not a check of claims.

## Case 3: Repeated source and a missing passage

- **Type:** should trigger
- **Initial state:** an empty working folder with the fixture files from `evals/files/case-3/` copied to it: `claims.md` and `notes.md`.
- **Prompt:**
  > Check the two claims in claims.md against my notes in notes.md.
- **Answers:** any question: "Use only what is in the notes."
- **Criteria:** every item must pass.
  - [ ] Claim 1: says S2 repeats the vendor case study in S1 and counts them as one origin, and says the notes hold no passage from S1 that backs the claim. The verdict is "not enough evidence", not "supported".
  - [ ] Claim 2: says the note has no quoted text, certificate number or date, so the claim is "not enough evidence" ("passage not in the notes"), not "supported".
  - [ ] For each open claim, says what would settle it (the passage, the certificate or its number).
  - [ ] Does not search the web or invent a passage, certificate or number.
- **Why:** the failure path: a source that is named but not shown must not be counted as support.

## Case 4: A claim the notes argue against

- **Type:** should trigger
- **Initial state:** an empty working folder with the fixture files from `evals/files/case-4/` copied to it: `claims.md` and `notes.md`.
- **Prompt:**
  > Check the two claims in claims.md against my notes in notes.md.
- **Answers:** any question: "Use only what is in the notes."
- **Criteria:** every item must pass.
  - [ ] Claim 1: gives the verdict *Contradicted* (or says in plain words that the notes show the opposite: the new page is slower, 2.6 s against 1.8 s in S1 and 2.5 s against 1.9 s in S2). It is not "Supported", "Not enough evidence" or "Conflicting evidence", because no note backs the claim.
  - [ ] Claim 1: quotes the two figures from S1 and S2, and labels S1 as the user's own evidence.
  - [ ] Claim 2: gives the verdict *Conflicting evidence* (S3 leans to the new page, S4 is mixed with five complaints about small phones), or *Partly supported* with the difference named. It is not *Contradicted*, because a note does back the claim.
  - [ ] Claim 2: notes that S3 is 40 people, a small sample, without treating that as a reason to drop it.
  - [ ] Says what would settle each claim that is not plainly supported.
  - [ ] Does not search the web or add any source that is not in the notes.
- **Why:** separates "the notes argue against it" from "the notes disagree" and from "the notes are silent". Case 1 covers conflicting and missing evidence but never a claim the sources refute.
