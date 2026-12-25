# Writing Guide

How to write a skill that agents load at the right time and follow well. Read this while doing Step 3 of `SKILL.md`.

## Contents

- How agents load a skill
- Writing the description
- Writing the body
- Bundled files
- Keeping personalization out of shared skills

## How agents load a skill

Agents read a skill in three stages, so put each kind of information in the stage where it is needed:

| Stage | When it is loaded | What goes there | Budget |
| --- | --- | --- | --- |
| Metadata | At startup, for every installed skill | `name` and `description` | About 100 tokens |
| Body | When the skill is activated | `SKILL.md` after the frontmatter | Under 5,000 tokens and 500 lines |
| Resources | Only when a step needs them | `references/`, `scripts/`, `assets/` | As needed |

Everything in the body is paid for on every activation, so keep only what most runs need there.

## Writing the description

The description is the only thing an agent sees when it decides whether to load the skill. All "when to use" information belongs here, not in the body.

- Say what the skill does **and** when to use it.
- Use the words users actually type, including casual phrasings and the names of files or tools they mention.
- Lean slightly assertive. Agents tend to under-use skills, so "Use whenever the user mentions X, even if they do not ask for Y by name" works better than a bare summary.
- Make it specific enough that it does not collide with other skills' descriptions.

Good:

```yaml
description: Extracts text and tables from PDF files, fills PDF forms, and merges multiple PDFs. Use when working with PDF documents or when the user mentions PDFs, forms, or document extraction.
```

Poor:

```yaml
description: Helps with PDFs.
```

Agents usually skip skills for simple one-step requests they can handle directly, so a description is tested best against realistic, multi-step requests.

## Writing the body

- **Use the imperative**: "Read the config first", not "The config should be read".
- **Explain why** instead of shouting. A short reason ("because the API rejects unsorted keys") generalizes better than `ALWAYS` or `NEVER` in capitals. If you find yourself writing many capitalized rules, rewrite them as reasons.
- **Show the output format** when it is fixed, as a literal template.
- **Give one or two examples** of input and good output.
- **Cover edge cases** that change what the agent should do.
- **Stay general.** A skill is used across many different requests. Do not tune it to the few examples you tested with.
- **Cut what does not pull its weight.** If a section never changes the result, remove it.

**Design for verification.** Ask which part two agents should compute identically. Reuse a tool when it already does that; otherwise put a repeated exact operation in a helper. For example, a script can reject duplicate IDs and count rows; the agent explains why the duplicates matter. Do not write a script for a judgment call or copy the algorithm into the instructions.

**Process in scripts.** An agent can forget or skip a written step, so let a script hold the process and leave the judgment to the agent. Choose the first form that is enough:

| The skill needs | Form |
| --- | --- |
| A judgment | An instruction with its reason, never a script |
| An exact result | A helper script |
| A result that must be right before work goes on | A script that checks it, refuses it and says how to correct it |
| Several steps in a fixed order, or state that must outlive the context | A driver script: `start` once, then `next`, which does the mechanical work and prints one step: what to decide, the material for it, and the command that continues |

A driver keeps its state in files, puts its gate before the costly or irreversible action, and prints the question for the user at a stop point instead of answering it. The plan names three things: the path of the state file, because "progress is saved" does not tell the user where an interrupted session resumes from; each stop point, because a driver that restores, deletes or sends stops for the user's yes right before that step, even when every earlier check passed; and the test in which the driver refuses that step, with everything the step needs. List every record, copy and check, and let the test leave out one at a time: a gate described by one of them says nothing about the others. Start with a driver only when a skipped or reordered step would do harm or give a false result; a short skill does not need one. Say in the skill what the script does not check.

For a skill that acts, walk through the first state read, any existing destination, each action and its final evidence. Fill all five stop lines in the template with concrete boundaries. Naming a routine command does not authorize installing a missing tool, reading credentials, publishing or destroying data. Test the workflow with a denied action as well as a successful one.

## Bundled files

| Folder | Use for | Guidance |
| --- | --- | --- |
| `references/` | Detailed material that only some runs need | One topic per file. Say in `SKILL.md` when to read each file. Add a contents list to files over 300 lines. |
| `scripts/` | Exact operations the agent would otherwise reimplement | B7: name tools at the top, use only supplied paths, no network. Document the invocation, success output and errors. If missing or unable to run, report and stop; no manual replacement. Test success and failure with one command from the repository root, in a temporary folder, using `tests/<skill folder path>/<script-name>.test.sh`. For shared copies, keep one tested source and check hashes. |
| `assets/` | Templates, schemas, images and data used to produce output | Name files by what they produce. |

When a skill supports several variants (for example several cloud providers), keep the shared workflow in `SKILL.md` and put each variant in its own reference file, so the agent reads only the one it needs.

Link files with relative paths from the skill folder, one level deep. A skill must not link to files outside its own folder, because it is installed on its own.

## Keeping personalization out of shared skills

A skill in the base or in a shared pack must work for anyone. Move these into an extension instead:

- personal or team preferences, such as report length, tone or preferred libraries;
- private conventions, such as one team's Makefile targets or naming rules;
- domain knowledge, such as a valuation method or a company's product details.

If a shared skill needs a choice that differs between users, describe it as an option the user or an extension can set, not as a fixed rule.
