---
name: handoff
description: Writes a handoff note so another person or a fresh agent session can continue the work. It covers the goal, current state, decisions and reasons, what was checked versus assumed, open questions, next steps, no secrets. Use when the user says "hand this over", "write a handoff", "I'm going on leave", or "summary for the next session". Not for summarizing a document or saving long-term knowledge.
license: MIT
metadata:
  version: "0.2.0"
  origin: "Rewritten from ideas in https://github.com/mattpocock/skills/blob/1fffdf0c54d934d4cde43044cdf7477ec5284dfd/skills/productivity/handoff/SKILL.md (MIT)"
---

# Handoff

Write the note that lets someone else take over without a meeting. The reader has none of your context, so what they need is the state of the work, why it is in that state, and what to do next. They must also know which statements were verified and which were not: a handoff that presents a guess as a fact sends the next person in the wrong direction.

## When not to use

- The user wants a summary of a document or a conversation for their own reading: write the summary.
- The user wants lessons from the session, or knowledge saved for the long term: use a reflection or memory skill (for example `session-reflection` or `memory-management`) if one is installed.
- The work is finished and nothing needs to continue: say so in a line instead of writing a note.

## Steps

**Stop and ask first** before installing a dependency, running a command not named by the user or this skill (even read-only), acting outside the workspace, accessing a secret, or doing anything hard to undo. Name the action and risk, then wait. Permission for one action does not cover the others.

1. **Collect the material.** Use the conversation and the files or links the user names. Do not run commands to discover more state unless the user asks; a handoff records what is known now.
2. **Find out who reads it, only if that changes the note.** A person needs plain words and the reason behind each decision. An agent also needs file paths and exact names. If the user did not say, write for a person and keep paths exact; this serves both.
3. **Sort every statement into one of two lists.**
   - *Checked*: you or the user saw it happen (a command ran and its output was read, a file was opened, someone confirmed it). Say how it was checked.
   - *Not checked*: someone said it, you assumed it, or a change was made but never tried. Say so in the same words the evidence supports ("Binh said the laptops are ready; not confirmed").
4. **Point to other records instead of copying them.** A plan, spec, ticket, commit or document that already holds the detail is referenced by path or link, with one line on what it contains.
5. **Remove secrets.** Replace tokens, passwords, keys and personal data such as private phone numbers with `[removed: <what it was>]`. If one appeared in the session, tell the user in your reply, outside the note, so they can decide whether to change it.
6. **Write the note** in the form below, starting with the date and time you write it. Use the current date and time from the environment; if you cannot get it, write `[date unknown]`. Say that every statement was true at that time and may have changed, so the reader should check anything that can move (a branch, a booking, an inbox) before acting on it.
7. **Give the reader a step they can start immediately.** Put first a concrete action they can take with the files and facts already available. Include the file, item, or other starting point. If a decision or confirmation is still needed, put it in Open questions and place it after the immediately actionable work. If every remaining action is blocked, name the blocker and its owner.
8. **Deliver it in the reply.** Save it to a file only where the user names one, and never send it anywhere yourself. Offer the options (save, copy, send) and let the user choose.
   Before saving, look for an existing handoff, read it and ask before replacing it. Check the final note against the source: cite what supports the first next step, check the unverified claims and scan for secrets again. For a saved note, do this on the reopened file and give its path and the line of that step.

## Output

```markdown
# Handoff: <topic>

**Written:** <date and time>. Everything below was true at this time; check anything that can change before acting on it.
**For:** <person or agent, or "whoever continues">

## Goal
<what the work is for, in one or two sentences>

## Where things stand
<what is done, what is in progress, what has not started>

## Decisions made
- <decision>: <the reason, in the user's words where possible>

## Checked
- <statement> (<how it was checked>)

## Not checked
- <statement> (<why it is uncertain>)

## Files and sources
- <path or link>: <what it contains>

## Open questions
- <question>: <who can answer it>

## Next steps
1. <the first thing to do, specific enough to start without asking>
```

Leave out a section that has nothing to say, except **Not checked**: write `None known` there so the reader sees you looked.

## Examples

**Input:** "I'm stopping here for the week. Write a handoff so Dung can finish updating the price list." The session decided to drop the discontinued items and to round prices to the nearest 1,000, found that one supplier quote was only a verbal figure, and edited the price spreadsheet without reopening it.
**Output:** A note that begins with the date and time, states the goal, lists the two decisions with the user's reasons, puts the spreadsheet under **Not checked** ("edited, never reopened") and the verbal quote under **Open questions** with who can confirm it in writing, and ends with a first next step Dung can start on. It contains no login that appeared in the session.

## Edge cases

- **The session holds a secret:** leave it out of the note, name the kind of secret in your reply, and let the user decide what to do about it.
- **The user asks you to save or send the note:** save it to the path they give. Sending needs their explicit instruction for that destination.
- **Very little has happened:** write a short note. A handoff of three lines is better than a padded page.
- **You cannot tell whether something was checked:** put it under **Not checked**.
