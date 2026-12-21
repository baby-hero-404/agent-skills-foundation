---
name: example-status-note
description: Write a short status note covering what is done, next and blocked. Use for progress updates or a quick "where are we" summary. Follow the project’s status-note format when present; otherwise use three labelled lines. Not for release notes or changelogs.
metadata:
  version: "0.1.2"
---

# Example Status Note

Turn what is known about a piece of work into a short status note: the project's own format if it has one, otherwise three labelled lines. This is a sample skill for the example extension: it shows how an extension adds a skill that follows one of its own rules.

## When not to use

- Release notes, changelogs or a full report: use the skill or process that already handles those.
- The user wants an analysis of the work, not a summary of its state.

## Steps

1. **Collect only what is already stated.** Use the conversation and files the user pointed to. Do not invent progress.
2. **Check for a format rule.** If the project has a rule with the ID `status-note-format`, follow it. Otherwise use the output below.
3. **Fill the chosen format.** Include done, next and blocked; use `none` for an empty part. The three separate lines below are the default, not an addition to a project-specific format.
4. **Check before answering.** Compare each line with the words or file it came from. Remove anything you cannot point to; if nothing is stated about the work, ask instead of writing a note.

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
- **More than one piece of work:** write one note per piece in the chosen format.
