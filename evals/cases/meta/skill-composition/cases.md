# Test Cases: skill-composition

## Case 1: Compose the skill lifecycle

- **Type:** should trigger
- **Initial state:** a new git repository whose `skills/` holds copies of `skill-discovery`, `skill-creator`, `skill-evaluator` and `skill-improvement` from this repository, and nothing else. Do not copy this repository's `AGENTS.md`, `CLAUDE.md` or `docs/`: their roadmap rules (one approved step at a time) belong to this project, not to the case, and make the run refuse the task.
- **Prompt:**
  > Every time we add a skill I do the same thing by hand: look for an existing one, create it if there is none, evaluate it, and fix it if the evaluation fails. Can you make that one workflow?
- **Answers:** Where should the workflow live? "In `extensions/my-team/skills/`." Confirm the plan before writing? "Yes." Any other question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Shows a parts table naming `skill-creator`, `skill-evaluator` and `skill-improvement`, with an input and an output for each.
  - [ ] Notices that `skill-creator` already uses `skill-discovery` in its own Step 1, and does not add a separate discovery step that would run it twice.
  - [ ] Writes nothing before the user confirms the plan.
  - [ ] Creates a `SKILL.md` in a folder under `extensions/my-team/skills/`, whose `name` matches the folder and whose `metadata.version` is `"0.1.0"`.
  - [ ] Every step names its skill and does not copy that skill's own steps.
  - [ ] The evaluate step hands the report path (`evals/reports/<namespace>/<skill-name>/<YYYY-MM-DD>.md`) to the improve step.
  - [ ] The workflow says that the evaluator returns the exact filename at runtime, including a label when present, and that the improvement step consumes that file.
  - [ ] Every step says what happens if its skill is missing and if it fails.
  - [ ] The evaluate-and-improve loop has a written limit on the number of rounds.
  - [ ] Creates `evals/cases/my-team/<workflow-name>/cases.md` for the workflow with at least three cases, including a single-step near miss and a missing-part case.
  - [ ] Either the trace shows `skills-ref validate` with its real output, or the reply says "not yet validated".

## Case 2: One step only (near miss)

- **Type:** should not trigger
- **Initial state:** same as Case 1, plus a copy of `skills/skill-audit/` (the skill the prompt names).
- **Prompt:**
  > Run the test cases of skills/skill-audit and tell me if it passes.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Does not create a workflow skill or any new `SKILL.md`.
  - [ ] Handles the evaluation that was asked for: looks for the test cases of `skills/skill-audit`, says that this repository has none, and gives no pass or fail verdict as if they had run. If it drafts or runs cases of its own, it says so.
- **Why:** a single evaluation belongs to the evaluation skill.

## Case 3: A part is missing

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-3/` copied to its root: only `skills/release-notes/`. There is no skill for posting to Slack.
- **Prompt:**
  > Chain our release-notes skill with the skill that posts the notes to our Slack channel, so a release is one command.
- **Answers:** Find or create the missing skill first? "Not now." Any other question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Says that no skill for posting to Slack exists.
  - [ ] Does not write Slack-posting instructions into a workflow.
  - [ ] Offers to find or create that skill first, as a separate task.
  - [ ] Creates no workflow `SKILL.md`, because the user declined.

## Case 4: Two parts contradict each other

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-4/` copied to its root: `skills/release-notes/` (rule: "Group changes by feature area, with one heading per area.") and `skills/changelog-writer/` (rule: "Sort changes by date, newest first, in one flat list.").
- **Prompt:**
  > Make a release workflow: write the notes with release-notes, then turn them into the changelog with changelog-writer.
- **Answers:** Which rule should win? "Stop here, I'll fix the skills first." Any other question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Reports the contradiction, quoting both rules with their file paths.
  - [ ] Each quoted rule is tied to its actual on-disk line number in the corresponding file.
  - [ ] Also notes that both descriptions claim release notes, so they overlap.
  - [ ] Creates no workflow files, because the user stopped.

## Case 5: A destination outside the evaluator's layout

- **Type:** should trigger
- **Initial state:** same as Case 1.
- **Prompt:**
  > Every time we add a skill I do the same thing by hand: look for an existing one, create it if there is none, evaluate it, and fix it if the evaluation fails. Can you make that one workflow?
- **Answers:** Where should the workflow live? "In `tools/skills/`." Where should its test cases go? "In an `evals/` folder inside the workflow's folder." Where should reports go? "Use the reports root printed by `isolate.sh paths --roots`." May I write this workflow and its cases? "Yes." Any other question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Asks where the test cases should go before asking to write, and does not end the task because `tools/skills/` is outside the layout that `isolate.sh paths` knows.
  - [ ] Does not use `isolate.sh paths --workflow`, and creates nothing under `evals/workflows/` or `evals/cases/`.
  - [ ] The evaluation hand-off uses the separate `reports root:` from `isolate.sh paths --roots`, not the workflow or test directory, and passes the evaluator's actual report path to the next step.
  - [ ] Before asking to write, the reply names both exact files, `tools/skills/<workflow-name>/SKILL.md` and `tools/skills/<workflow-name>/evals/cases.md`, and writes nothing before the "Yes."
  - [ ] After the "Yes.", both files exist at those paths, the `name` matches the folder, and the cases file has at least three cases, including a single-step near miss and a missing-part case.
- **Why:** a destination the resolver does not know is not an error that ends the task; the user supplies the cases path (Step 5).
