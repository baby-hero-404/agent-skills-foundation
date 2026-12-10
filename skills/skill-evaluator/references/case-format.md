# Test Case Format

This mirrors rule B4 of the Foundation Skill Standard. If the two ever differ, the standard wins; update this file.

Test cases live outside the skill folder, in `cases.md` in the `cases dir` that `isolate.sh paths <skill-path>` prints (that script is the only place that defines it). Fixture files for a case, if any, live in `files/case-<N>/` next to `cases.md`.

```markdown
# Test Cases: <skill-name>

## Case 1: <short name>

- **Type:** should trigger | should not trigger
- **Initial state:** <what exists before the run>. Optional fixture files in `files/case-1/`.
- **Prompt:**
  > <the user's message, verbatim>
- **Answers:** <fixed replies to the questions the skill is expected to ask>. Any other question about the task: "Your choice."
- **Criteria:** every item must pass.
  - [ ] <a statement another person can check from the output>
- **Why:** <optional: what this case tests>
```

## Rules

- At least three cases, with at least one **should trigger** and at least one **should not trigger** case.
- A should-not-trigger case is a **near miss**: a request that shares words or topics with the skill but needs something else. An unrelated request tests nothing.
- Every case has `Initial state`, `Prompt` and `Criteria`. Add `Answers` when the skill asks the user something.
- A question asking for a new task is outside the case: end the run without replying. A catch-all in `Answers` only covers questions about the task.
- The `Initial state` lists everything the run starts with. A run starts from those files only, so a case that needs a project file, such as its `AGENTS.md`, names it.
- Should-not-trigger cases have criteria too, stating what must not happen. Example: "Does not create a `SKILL.md`."
- Every criterion can be checked by reading the output, the files, or the execution trace. "Well written" cannot be checked; "Lists the four rules from the prompt" can.
- A criterion about running something (a script, a validator) is checked against the trace: the command and its real output.
