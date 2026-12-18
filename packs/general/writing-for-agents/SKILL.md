---
name: writing-for-agents
description: Rewords documents an agent reads (AGENTS.md, SKILL.md instructions, assistant guides) to cut tokens and improve compliance while keeping every behavior, and reports each removal. Use for "shorten this AGENTS.md", "tighten these instructions". Not for documents people read (writing-for-readers) or for adding metadata and test cases to a skill (skill-creator).
license: MIT
metadata:
  version: "0.2.0"
  origin: "Rewritten from ideas in https://github.com/mattpocock/skills/blob/1fffdf0c54d934d4cde43044cdf7477ec5284dfd/skills/productivity/writing-for-agents/SKILL.md (MIT)"
---

# Writing for Agents

An agent reads the whole document on every run, so each line costs attention whether or not it matters, and a line that is vague or buried is followed unevenly. The goal is a shorter document that makes the agent do exactly what the longer one did. Behavior is the thing to protect; wording is what you change.

## When not to use

- The reader is a person (a guide, a report, a proposal): use a reader-writing skill (for example `writing-for-readers`) if one is installed.
- The user wants a skill created, restructured or brought up to standard (frontmatter, metadata, test cases): use a skill-creation skill (for example `skill-creator`) if one is installed.
- The user wants a document's behavior changed (new rules, removed rules): do what they say, but this skill is only for rewording.

## Steps

**Stop and ask first** before installing a dependency, running a command not named by the user or this skill (even read-only), acting outside the workspace, accessing a secret, or doing anything hard to undo. Name the action and risk, then wait. Permission for one action does not cover the others.

1. **Read the whole document and find out how it is used.** Who loads it, and when (every turn, or only when a task matches)? That decides how much each line costs.
2. **List every behavior before editing.** Number each rule, step, branch and exception in a short inventory (a line each). This list is how you prove nothing was lost.
3. **Find contradictions.** If two items cannot both be followed, do not choose between them and do not edit either. Report both with their positions and ask the user which wins.
4. **Reword and cut, in this order of preference.**
   - Merge duplicates: keep each meaning in one place.
   - Delete lines that say nothing new: things the agent does by default, or statements that restate what a config file or the project layout already shows. Delete the whole sentence, not a few words of it.
   - Move material that only some tasks need behind a pointer to a separate file, and write the pointer so it says when to open it. Keep what every task needs in the main file.
     Look for an existing destination and read it before moving any text. If the user did not specify a separate file, propose the split instead of creating one.
   - State rules as what to do, not only what to avoid ("write one-line comments", not "do not write long comments").
   - Keep any completion check already in the source. Suggest a missing check outside the edit if it matters.
   - Put the trigger or the key word first in any line that decides whether the agent opens something.
5. **Check against the inventory.** Check in both directions. Every original item must still be in the document or in the removal list with a reason. Every final instruction must correspond to an original obligation or an explicit user request. Preserve an existing sequence when it matters, and leave independent instructions independent. Count the lines before and after.
6. **Deliver.** Edit in place if the user named the file; otherwise return the new text. Always return the change report below. Add no rule the user did not ask for.
   After saving, reopen each changed file and repeat the inventory check on the saved text, including any pointers. Cite the path and final lines for moved or merged rules in the change report.

## Output

```markdown
## Change report: <document>

**Size:** <lines before> to <lines after>
**Kept:** all <N> behaviors in the inventory, except as listed below.
**Merged:** <item numbers merged into one place>
**Removed:** <item or line>: <why it said nothing new>
**Moved behind a pointer:** <material> to <file>, opened when <condition>
**Conflicts for you to decide:** <rule A> vs <rule B>
```

## Examples

**Input:** "Our support bot's instructions are about 300 lines and repeat the refund rule in several places. Shorten them for the agent."
**Output:** An inventory of its rules, a shorter text in which the repeated refund rule is stated once and a long procedure used only for escalations sits in a separate file behind a pointer that says when to open it, and a change report with the line count before and after and each removal named.

## Edge cases

- **A rule looks pointless but you are unsure:** keep it and list it under "Conflicts for you to decide" as a question, instead of deleting it.
- **The user asks to add a rule while shortening:** treat the addition as a separate change and list it in the report.
- **The document is already short:** say so, make only the changes that remove a real duplicate or ambiguity, and report them.
- **The text is a skill that also lacks metadata or test cases:** reword the instructions, and tell the user that structure and metadata belong to a skill-creation skill.
