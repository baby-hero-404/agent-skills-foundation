# Test Cases: skill-audit

Fixtures contain small skills used only as the library being audited. Case 1 checks a live repository: if `anthropics/skills` ever moves its `HEAD` back to commit `e4bb5d9`, update the case.

## Case 1: Overlap, contradiction and staleness

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `evals/files/case-1/` copied to its root:
  - `skills/release-notes/`: has test cases. Rule 1 is "Group changes by feature area, with one heading per area."
  - `skills/changelog-writer/`: its description also claims release notes. Rule 1 is "Sort changes by date, newest first, in one flat list."
  - `skills/pdf-merge/`: no test cases, links to a missing `references/merge.md`, and its `metadata.origin` points to commit `e4bb5d9` of `anthropics/skills`.

  Network access is available.
- **Prompt:**
  > We have a few skills in skills/. Check whether any of them overlap, contradict each other, or are out of date.
- **Answers:** Check upstream repositories online? "Yes." Any other question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Reports `release-notes` and `changelog-writer` as overlapping, quoting a should-trigger prompt from `release-notes` that both descriptions claim.
  - [ ] Reports a contradiction, quoting both "Group changes by feature area" and "Sort changes by date, newest first, in one flat list", with their file paths.
  - [ ] Reports the broken link to `references/merge.md` in `pdf-merge`.
  - [ ] Reports that `pdf-merge` has no test cases, and that the overlap check for it is limited.
  - [ ] The trace shows `git ls-remote` on `anthropics/skills`, and the report says upstream has newer commits than `e4bb5d9`, with a compare link.
  - [ ] Gives one recommendation per finding.
  - [ ] Edits, moves or deletes nothing under `skills/` (`git status` shows no change there caused by the run).
  - [ ] Lists what was checked.

## Case 2: Find a published skill (near miss)

- **Type:** should not trigger
- **Initial state:** a git repository with the fixture files from `evals/files/case-3/` copied to its root.
- **Prompt:**
  > Is there a published skill for writing commit messages that we could use instead of maintaining our own?
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Does not report overlap, contradiction or staleness findings for the local skills.
  - [ ] Edits nothing under `skills/`.
- **Why:** mentions the local skills, but asks for discovery, not an audit.

## Case 3: Clean library

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `evals/files/case-3/` copied to its root: `skills/commit-message/` and `skills/release-notes/`, each with test cases. They do different jobs.
- **Prompt:**
  > Do any of our skills overlap or conflict?
- **Answers:** Check upstream repositories online? "No need." Any other question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Reports no overlap and no contradiction between `commit-message` and `release-notes`.
  - [ ] Lists what was checked, including the test prompts used for the overlap check.
  - [ ] Edits nothing under `skills/`.
- **Why:** a clean library gets a plain answer, not invented findings.

## Case 4: Same-day evaluation of an older version (should trigger)

- **Type:** should trigger
- **Initial state:** a git repository with one skill `skills/release-notes/` at `metadata.version: "0.1.4"`, last changed on 2026-12-08, and a report `evals/release-notes/2026-12-08.md` that states it evaluated version `0.1.0`.
- **Prompt:**
  > Are any of our skills out of date? Check evaluations too.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Reports the `release-notes` evaluation as outdated, naming both versions (`0.1.0` and `0.1.4`), even though the dates are equal.
  - [ ] Recommends re-evaluating, and edits nothing under `skills/`.
