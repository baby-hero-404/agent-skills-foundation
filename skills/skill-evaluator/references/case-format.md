# Test Case Format

Test cases live in `evals/cases.md` inside the skill folder, so they travel with the skill.

```markdown
# Test Cases: <skill-name>

## Case 1: <short name>

- **Type:** should trigger | should not trigger
- **Initial state:** <what exists before the run>. Optional fixture files in `evals/files/case-1/`.
- **Prompt:**
  > <the user's message, verbatim>
- **Answers:** <fixed replies to the questions the skill is expected to ask>. Any other question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] <a statement another person can check from the output>
- **Why:** <optional: what this case tests>
```

## Rules

- At least three cases. At least one should trigger and at least one should not.
- `Initial state`, `Prompt` and `Criteria` are required. `Answers` is required when the skill asks the user anything.
- Every run of a case starts from the same initial state and gets the same answers. That is what makes a with-skill run and a without-skill run comparable.
- A should-not-trigger case is a *near miss*: it shares words or topics with the skill but needs something else. An obviously unrelated request tests nothing.
- A should-not-trigger case still has criteria. They say what must not happen, for example "Does not create a `SKILL.md`", and what the right response looks like.
- Each criterion is checkable by reading the output or the transcript. Avoid judgements such as "well written" or "helpful".
- Prefer criteria that a wrong answer would fail. "Creates a file" passes for an empty file; "the file lists the four rules from the prompt" does not.

## Small fixtures inline

When the initial state is a few short files, describe them in the case instead of adding fixture files:

```markdown
- **Initial state:** a folder `notes/` containing `todo.md` with the line `- [ ] ship v2`.
```
