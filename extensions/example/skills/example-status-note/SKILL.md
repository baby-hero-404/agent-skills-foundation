---
name: example-status-note
description: Write a short status note for a piece of work in three labelled lines (Done, Next, Blocked). Use when the user asks for a status note, a progress update, or a quick "where are we" summary of a task, even if they never say "status note". Not for release notes or changelogs.
metadata:
  version: "0.1.0"
---

# Example Status Note

Turn what is known about a piece of work into a three-line status note. This is a sample skill for the example extension: it shows how an extension adds a skill that follows one of its own rules.

## When not to use

- Release notes, changelogs or a full report: use the skill or process that already handles those.
- The user wants an analysis of the work, not a summary of its state.

## Steps

1. **Collect only what is already stated.** Use the conversation and files the user pointed to. Do not invent progress.
2. **Check for a format rule.** If the project has a rule with the ID `status-note-format`, follow it. Otherwise use the output below.
3. **Write the three lines.** If a line has nothing to say, write `none`; do not leave it out.

## Output

```markdown
Done: <what is finished, one line>
Next: <the next step, one line>
Blocked: <what is blocking, or "none">
```

## Examples

**Input:** "Quick status on the login form work. The form renders and validates; I still need to hook it to the API. Nothing is blocking."
**Output:**
```markdown
Done: login form renders and validates input
Next: connect the form to the API
Blocked: none
```

## Edge cases

- **Nothing is known about the work:** ask what it is. Do not write a note from nothing.
- **More than one piece of work:** write one note per piece, each with its own three lines.
