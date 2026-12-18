---
name: <workflow-name>
description: <What the whole workflow achieves, in one sentence.> Runs <skill A>, then <skill B>, then <skill C>. Use when <the situations and words users actually type>. For <a single step>, use <that skill> directly.
metadata:
  version: "0.1.0"
---

# <Workflow Title>

<One or two sentences: the outcome, and why these steps belong together.>

## When not to use

- Only <one step>: use a <role> skill (for example `<skill-a>`) directly.

## Before you start

<Only if a part is required:> Check that a <role> skill (for example `<skill-a>`) is available. If it is not, stop and tell the user which skill is missing.

Shared location: `<path>`. Every step below reads and writes there.

<For each loop: repeat steps <A>–<B> until <success condition>, for at most <N> rounds. At the limit, stop and report <remaining failures>. Omit for a single pass.>

## Step 1: <Action>

- **Use:** a <role> skill (for example `<skill-a>`), if one is available.
- **Input:** <what this step needs>.
- **Hands over:** <path or section and format; for evaluation, the dated report pattern and the exact path returned at runtime, including any label>.
- **If the skill is missing:** <fallback, or stop and name the skill>.
- **If the step fails:** <stop and report what was done so far | repeat once>.

## Step 2: <Action>

- **Use:** a <role> skill (for example `<skill-b>`), if one is available.
- **Input:** `<the file or section Step 1 hands over>`.
- **Hands over:** `<...>`.
- **If the skill is missing:** <...>.
- **If the step fails:** <stop and report, or follow the bounded loop above>.

## Output

<What the user gets at the end, and where.>
