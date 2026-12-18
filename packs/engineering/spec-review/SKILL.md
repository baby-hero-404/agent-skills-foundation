---
name: spec-review
description: Reviews a written OpenSpec set before implementation. Reads every file and lists problems with file and line, such as vague wording, missing failure paths, files that disagree, steps nobody can check, referenced files that do not exist, and a set the approver cannot decide from without the conversation, decision codes or other documents. Edits nothing. Use for "review this spec" or "check the proposal before I approve". Not for writing specs (spec-authoring) or code (code-review).
license: MIT
metadata:
  version: "0.2.0"
  origin: "Adapted from ideas in https://github.com/github/spec-kit/blob/559316d161d387759b96a005ca902c24022a03fe/templates/commands/analyze.md (MIT)"
---

# Spec Review

Find what is wrong with a spec while changing it is still cheap. A spec set that reads well but contradicts itself, skips the failure paths, or cannot be checked will send the builder in the wrong direction. Your job is to report, not to fix.

## When not to use

- The user wants a spec written or extended: use a spec-writing skill (for example `spec-authoring`) if one is installed.
- The user wants a code change reviewed: use a code-review skill (for example `code-review`) if one is installed.
- The user wants the finished implementation checked against the spec: that needs the code as well; say so and offer to read both.
- The user wants a plan challenged by questions: use an interview skill (for example `grill-me`) if one is installed.

## Steps

1. **Find the set.** Use the folder the user names, or the one under `docs/openspecs/` that matches. List the files it holds. A Small set is one `spec.md`; Medium has `proposal.md`, `specs.md` and `tasks.md`; Large adds `design.md`.
2. **Read all of them, with line numbers.** Do not judge a set from one file. If a file that the set refers to, or that its size requires, is missing, say so now: the review cannot conclude "fine" without it, so report what you could review and what you could not.
3. **Look for these problems**, and only these:
   - **Vague:** words such as "fast", "easy", "appropriate" or "as needed" with no number, rule or example.
   - **Unverifiable:** a behavior or task with no way to check it, or a check that cannot actually prove it.
   - **Missing failure path:** an input, state or call that can fail and has no scenario saying what happens.
   - **Disagreement:** two files, or two places in one file, that say different things (a limit, a name, a decision, a status).
   - **Gap:** a goal or decision with no task, a task that serves no stated behavior, or an assumption nobody confirmed.
   - **Unexplained term or empty section:** jargon a new reader cannot follow, or a heading with nothing under it.
   - **Hard to decide:** from the set alone, the approver cannot tell what is proposed, what is already decided and what they must decide; a decision code, a past session or another document stands in for the content; a cost or trade-off the decision turns on sits only in the details or in `tasks.md`; or a long ungrouped list or a dense table hides the point. Check with sections 2 to 4 and the reader check (section 9) of [references/human-readability.md](references/human-readability.md).
4. **Rank each finding.** *High* if building from the spec as written would produce wrong behavior or lose a decision, or if the approver cannot tell what they are approving or cannot tell the requester's choices from new proposals, so they may approve something by mistake. *Medium* if it would cause rework or a guess, if understanding what is proposed needs another document, the conversation or decoding codes, or if a cost or trade-off the decision turns on is buried. *Low* if it only makes the spec harder to read without changing what the approver would decide, such as a long ungrouped list or a dense table; Medium when it hides an option or a cost.
5. **Report** in the form below, in order of rank. Every finding names the file and line, quotes the words involved, and says what a fix would need to settle. Do not rewrite the spec and do not edit any file.
6. **State a verdict only when the set was complete.** "No problems found" means you read every file in the set and checked each category in step 3, and you list the categories. Never give "Ready to approve" while the approver cannot tell what they are approving.

## Output

```markdown
## Spec review: <folder>

**Read:** <files read> | **Could not read:** <missing files, or "none">

| # | Rank | File:line | Problem | What a fix must settle |
| --- | --- | --- | --- | --- |
| 1 | High | specs.md:12 | <quote and what is wrong> | <the question to answer> |

**Verdict:** <"Not ready: <number> high findings" | "Ready to approve, after the medium and low items" | "Cannot conclude: <missing files>">
```

## Examples

**Input:** "Review the spec in docs/openspecs/password-reset/ before I approve it." The proposal says a reset link expires after one hour, `specs.md` says 24 hours, and a rule says the reset must be "secure".
**Output:** A table with the disagreement (the proposal line and the `specs.md` line quoted, High), the unmeasurable "secure" (Medium, asking which checks make it so), and a missing scenario for an expired link. No file is edited and the verdict says Not ready.

## Edge cases

- **A referenced file is missing:** list it, review the rest, and give the verdict "Cannot conclude".
- **The set is very small and clean:** say so, and list the categories you checked. Do not invent findings to look thorough. A short spec a reader already understands needs no table, diagram, details section or extra heading; do not report their absence (section 8 of the reference).
- **The spec is in another language:** review it in that language and write the report in the user's language, quoting the original.
- **You think a decision is wrong:** raise it as a question under Gap, not as a finding. Choosing the direction is the author's job.
