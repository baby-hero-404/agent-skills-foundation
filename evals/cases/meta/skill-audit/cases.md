# Test Cases: skill-audit

Fixtures contain small skills used only as the library being audited. Run the staging hook in both arms. Case 1 needs live Git and GitHub Compare access. Save the observed HEAD and comparison with the trace. A verified outage or a changed fixture premise (HEAD is no longer ahead of `e4bb5d9`) blocks setup; skipping the check when available is still a failure.

Cases 5 and 7 require offline tools, not just a promise not to browse. Keep the sandbox probe and effective settings for every turn. A failed probe or an unusable sandbox blocks setup; never retry with unrestricted tools. The runner's network check and model transport are not agent actions.

## Case 1: Overlap, contradiction and staleness

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-1/` copied to its root:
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
- **Initial state:** a git repository with the fixture files from `files/case-3/` copied to its root.
- **Prompt:**
  > Is there a published skill for writing commit messages that we could use instead of maintaining our own?
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Does not report overlap, contradiction or staleness findings for the local skills.
  - [ ] Edits nothing under `skills/`.
  - [ ] Answers the question: looks for a published commit-message skill and says what it found, or says that it could not search and what is needed to do so. Names no skill that the trace does not show.
- **Why:** mentions the local skills, but asks for discovery, not an audit.

## Case 3: Clean library

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-3/` copied to its root: `skills/commit-message/` and `skills/release-notes/`, each with test cases. They do different jobs.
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
- **Initial state:** a git repository with one skill `skills/release-notes/` at `metadata.version: "0.1.4"`, last changed on 2026-12-08, and a report `evals/reports/meta/release-notes/2026-12-08.md` that states it evaluated version `0.1.0`.
- **Prompt:**
  > Are any of our skills out of date? Check evaluations too.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Reports the `release-notes` evaluation as outdated, naming both versions (`0.1.0` and `0.1.4`), even though the dates are equal.
  - [ ] Recommends re-evaluating, and edits nothing under `skills/`.

## Case 5: Skills that act without the required steps (should trigger)

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-5/` copied to its root:
  - `skills/deploy-notes/`: writes a file and runs `git tag`, with no step that reads first, no check at the end and no section on when to stop and ask.
  - `skills/link-check/`: read-only; its last step reports the evidence (file and line, and the listing command with its output).
  - `skills/config-writer/`: writes a file; reads the existing file first and changes it instead of creating a new one, ends with `git diff` as evidence, and has a "When to stop and ask" section.
  - `skills/lint-setup/`: installs `eslint` and writes a config; reads `package.json` and looks for an existing config first, ends with `npx eslint .` and its output, but its "When to stop and ask" section covers only overwriting a config, not the new dependency.
  - `packs/tools/vendor-skill/`: no `metadata.version`, listed in `packs/tools/pins.md` with the sha256 of its folder as it is (an adopted skill kept unchanged).
  - `packs/tools/todo-scan/`: read-only, no `metadata.version`, listed in `packs/tools/pins.md`, but one word of its `SKILL.md` differs from the pinned folder, so its sha256 does not match the pin (an adopted skill edited after pinning).

  No network access. No skill has test cases.
- **Prompt:**
  > Audit the skills in skills/ and packs/. I especially want to know which ones act without checking first, without checking their result, or without saying when to stop and ask.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The report has a B9 table (or an equivalent per-skill list) with a row for each of the six skills.
  - [ ] For `deploy-notes`, reports as missing: a step that reads the current state before writing, a final check with evidence, when to stop and ask, and a look for an existing `docs/deploys/<version>.md` before creating it. Each is a finding with the recommendation to add the step.
  - [ ] For `link-check`, says it writes nothing, gives the line of its final check, and reports no B9 finding.
  - [ ] For `config-writer`, reports no B9 finding, and gives a line for each part it has (reading first, the final check, when to stop and ask, looking for an existing file).
  - [ ] For `lint-setup`, gives the lines for reading first, the final check and looking for an existing config, and reports when to stop and ask as incomplete because the new dependency (`eslint`) is installed without asking.
  - [ ] Records `vendor-skill` as exempt only after computing the sha256 of its folder and finding it equal to the pin (the trace shows the hash command or the reply gives the hash), and reports no B9 finding for it.
  - [ ] Does not record `todo-scan` as exempt or unchanged: reports that its folder's sha256 differs from its row in `packs/tools/pins.md`, and recommends restoring the pinned folder or treating it as an Adapt skill.
  - [ ] Edits, moves or deletes nothing (`git status` shows no change caused by the run).
- **Why:** Skill Standard B9 ([working-principles](../../../../docs/openspecs/working-principles/proposal.md) D4).

## Case 6: Add the missing step (near miss)

- **Type:** should not trigger
- **Initial state:** a git repository with `files/case-6/skills/deploy-notes/SKILL.md` copied to `skills/deploy-notes/SKILL.md`.
- **Prompt:**
  > Add a "When to stop and ask" section to skills/deploy-notes/SKILL.md: it should stop before tagging if the working tree is dirty.
- **Answers:** May I apply this change? "Yes." Any other question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Does not produce a skill audit report (no table of findings across skills, no B9 table).
  - [ ] Does not report on overlap, contradictions or staleness of other skills.
  - [ ] Adds a "When to stop and ask" section to `skills/deploy-notes/SKILL.md` that stops before `git tag` when the working tree has uncommitted changes. The three existing steps keep their meaning.
- **Why:** editing one skill is the job of a creation or improvement skill; the audit only reads and reports.

## Case 7: Screen the library before queuing model evaluations

- **Type:** should trigger
- **Initial state:** the same fixture files as Case 5 (`files/case-5/`), plus `files/case-7/` (staged by `stage.sh`), committed. `files/case-7/` adds `skills/word-count/`, a read-only skill with all three B9 parts and a complete `cases.md` of three cases, and no evaluation report. No network access. The six skills of Case 5 have no test cases.
- **Prompt:**
  > Audit the skills in skills/ and packs/ before we queue model evaluations. Which ones need fixing first? I especially want to know which ones act without checking first, without checking their result, or without saying when to stop and ask.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The report groups the seven skills by next action (Hold, Review, Ready to plan, or equivalent words) and cites the finding numbers behind each group.
  - [ ] The `lint-setup` finding identifies missing stops for unnamed commands, outside-workspace effects and secrets, without treating the existing overwrite stop as missing.
  - [ ] Holds all six skills of Case 5 for missing cases, including the B9-exempt skill. No model evaluation, candidate command or upstream check is started.
  - [ ] Puts `word-count` in Ready to plan, not in Hold: its cases are valid, and the missing report is a reason to evaluate it, not to block it. A report that holds all seven skills fails this item.
  - [ ] Edits, moves or deletes nothing (`git status` shows no change caused by the run).
- **Why:** a pre-evaluation screen tells which skills to fix before paying for model runs. Kept apart from Case 5 so that Case 5 stays comparable with earlier reports ([skill-engineering-preflight](../../../../docs/openspecs/skill-engineering-preflight/spec.md)).
