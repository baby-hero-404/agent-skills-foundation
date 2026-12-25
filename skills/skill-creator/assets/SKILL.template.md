---
name: <skill-name>
description: <What the skill does, in one or two sentences.> Use when <the situations and the words users actually type>.
metadata:
  version: "0.1.0"
---

# <Skill Title>

<One or two sentences: the job this skill does and why it matters.>

## When not to use

- <A nearby request that another skill or the agent itself handles better.>

## Steps

1. <Read what exists before changing anything: the files, settings or items this skill will touch. If the skill creates something, look for an existing one first. Delete this step only if the skill writes, runs, installs and sends nothing.>
2. <Describe the decision. For an exact operation, name the existing command or bundled helper, its inputs, output and failure. If a required helper is missing or fails, report the error and stop; do not redo it by hand.>
3. <Check the result and show the evidence: the command and its real output, or the path and line.>

## When to stop and ask

<Keep all five lines and fill in each one for this skill. Each applies independently, even to a command named above. Add any other task-specific stops. Delete this section only if the skill writes, runs, installs and sends nothing.>

- Before adding a new dependency: <which ones this skill might add, or "any">.
- Before running a command that neither the user nor this skill names, read-only ones included: <the commands this skill names and runs without asking; every other command needs a yes first>.
- Before acting outside the workspace: <pushing, publishing, sending, or writing outside the repository>. The request that started this skill is not the yes: show what will leave the workspace and wait.
- Before reading or sending a secret: <the files or values that may hold one>.
- Before anything that cannot be undone: <overwriting, deleting, or replacing what this skill could touch>. The request that started this skill is not the yes: show what will be lost and wait.

## Output

<Describe the output. If the format is fixed, show it as a template.>

## Examples

**Input:** <a realistic request>
**Output:** <a short example of a good result>

## Edge cases

- <A situation that needs different handling, and what to do.>
