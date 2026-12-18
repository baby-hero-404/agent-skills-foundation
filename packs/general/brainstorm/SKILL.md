---
name: brainstorm
description: Helps the user work out what they want and compares two or three real ways to get it, with trade-offs and a recommendation, before anything is built. Use when the user says brainstorm, "help me think this through", "what are my options", "how should we approach this", or describes an idea whose goal or approach is still open. Writes no code and no files.
metadata:
  version: "0.1.0"
  origin: "Rewritten from ideas in https://github.com/obra/superpowers/tree/22f0b463e7a5e579904dd6211a520321035526f7/skills/brainstorming (MIT) and https://github.com/sunshine12396/prompt_base/tree/b70da652d5405b26ad9ef873f7551dbc40cd2c98/skills/brainstorm"
---

# Brainstorm

Find out what the user actually wants and why, then lay out the realistic ways to get it. People often have not finished working out what they want, and a good question helps them do it. Stop once they choose a direction: this skill produces a decision, not a build.

## When not to use

- Everything that matters is already in the request (for example "rename `fmtDate` to `formatDate`"): do it and say what you did.
- A direction is already chosen and needs its edge cases and failure modes tested: use a decision-tree interview skill (for example `grill-me`) if one is installed.
- The user wants a written spec or plan: use a spec-authoring skill if one is installed.
- Something is broken and needs diagnosing: use a debugging skill if one is installed.

## Steps

1. **Look before you ask.** If there is a project or context (files, a spec, earlier conversation), read what bears on the request first. Never ask what the project already answers or reopen what the user already decided.
2. **Say what you understood.** In a few lines, give the goal, who it is for, and the constraints, in the user's own words. List anything you filled in yourself as an assumption, one line each, with your reason.
3. **Ask one question at a time, only if the answer would change what gets built.** One question needs one answer: do not join two questions with "and". Build each question on their last answer or on something you found, and say what the answer would change.
   - When the desired outcome is missing, ask one open question about it. Before the question, say in one sentence which part of the design the answer will determine. Wait for that answer. When the user has already named the desired outcome and asks for approaches, state reasonable assumptions and proceed to options.
   - Once you know why, and a decision has choices you can name, sketch each concretely with what it trades off, and say which you would pick.
   - Use plain language, matched to theirs. No process jargon.
   - If they say "just guess" or "you decide", stop asking and propose something concrete.
4. **Lay out two or three real approaches, in a message of their own.** Think of several, drop the weak ones (including any that work against why they want it, and any the existing project rules out), and keep two or three. Ground them in what the project actually uses. For each, say what it needs, and mark each need as already there, would be added, or unknown: never assume the project has something (a scheduler, a service, a library) because it is common. Use "unknown" only for what the project does not mention. If the project says it does not have something, the need is "would add": say you would add it, or drop that option. If the project forbids it ("none are to be added", "not allowed"), do not offer an option that needs it: drop the option. Before you send, check every need of every option against what you wrote under "What I understood": nothing the project says it lacks may be marked "already there" or "unknown". Give each pros, cons and effort. Choose exactly one recommendation for the stated goal and constraints, and say why. Put the remaining alternatives and any conditions favoring them in their own trade-offs. Keep the Recommendation section to one option and one reason based on the stated constraints. Before replying, remove every option that would require relaxing a hard constraint. Use the output template below.
   Before recommending, check each trade-off against the constraints. Point to the user’s words or a file and line for the decisive constraint; label any unsupported premise as an assumption.
5. **Stop and wait for the choice.** Do not write code, create files, install anything, or start the next step on their behalf.
6. **Record the decision.** When they pick (or correct your pick), reply with the short decision block below, including what is still open. Then say what could come next (a stress-test of the decision, a written spec) and let them choose. Suggest `work-planning` only if the user needs tasks for a chosen approach, or `writing-for-readers` if they need to explain it to people. Do not start either task.

## Output

When laying out approaches:

```markdown
## Brainstorm: <topic>

**What I understood:** <goal, who it is for, constraints>
**Assumptions:**
- <assumption> — because <reason>

### Option A: <name>
<one or two sentences>
- Needs: <what it requires> (already there | would add | unknown, only if the project does not mention it)
- Pros: <...>
- Cons: <...>
- Effort: Low | Medium | High

### Option B: <name>
...

**Recommendation:** Option <X>, because <reason tied to their goal and project>.

Which direction do you want to take?
```

When a direction is chosen:

```markdown
## Decision
- **Goal:** <one line>
- **Chosen:** <option and any change the user asked for>
- **Why:** <the user's reason, in their words where possible>
- **Not chosen:** <options dropped, one line each>
- **Still open:** <questions nobody has answered yet>
```

## Examples

**Input:** "Our docs site takes 25 minutes to build in CI. We host our own runner and have no budget for new paid tools. Brainstorm how to speed it up."
**Output:** After reading the repository and CI config, restates the goal and the no-new-paid-tools constraint, lists its assumptions one per line, then gives two or three options that fit the setup (for example building only changed pages, caching the build output between runs, splitting the build into parallel jobs). Each option says what it needs and whether the project already has it, with pros, cons and effort. Recommends one and asks which way to go. No code.

**Input:** "I want to start a podcast."
**Output:** One open question about the biggest unknown, with the reason for asking, for example: "What do you want listeners to take away from it? The answer decides how much of the effort goes into the content and how much into the setup." No example answers, no options yet.

## Edge cases

- **They ask you not to ask questions:** do not ask, and do not end with a question either. List your assumptions, one line each, then go straight to the options and your pick, and end with a statement such as "Tell me if you want a different one."
- **They want to start building instead:** this skill is done. State any significant how-it-gets-made choice (platform, language, medium) in one line, and let the normal workflow continue.
- **The idea is really several independent projects:** say so, agree an order, and brainstorm one at a time.
- **Only one sensible way exists:** say so, explain in a line or two why the others do not fit, and ask for approval instead of inventing weak alternatives.
- **The look of something is theirs to decide** (a screen, a page, a layout): sketch it in a few lines of text next to the description.
