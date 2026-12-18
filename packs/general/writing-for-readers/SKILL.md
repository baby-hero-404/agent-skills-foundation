---
name: writing-for-readers
description: Write a guide, report, invitation or proposal from supplied notes, or restructure a long document for a human decision. Preserve facts, mark gaps, separate settled choices from proposals and check the reader can follow it without prior context. Not for agent instructions (writing-for-agents) or writing or reviewing OpenSpec sets.
license: MIT
metadata:
  version: "0.5.0"
  origin: "Adapted from ideas in https://github.com/affaan-m/ecc/blob/4adeee6732a12d1540f49a4d50a38ce8c97f9a53/skills/article-writing/SKILL.md (MIT); the reader check follows the idea of testing a document with a fresh reader in https://github.com/anthropics/skills/blob/c82f95bc9d46711013adb11f692bcd915f559ce0/skills/doc-coauthoring/SKILL.md"
---

# Writing for Readers

A document is good when its reader can do what they need after reading it. Write for that person, from facts the user gave you, and leave a visible gap where a fact is missing: a confident guess in a guide to a new employee becomes a wrong room number on their first morning.

## When not to use

- The reader is an agent (an `AGENTS.md`, a `SKILL.md`, instructions for an assistant): use an agent-writing skill (for example `writing-for-agents`) if one is installed.
- The user wants the final file as a PDF with layout and page numbers: use a report-layout skill if one is installed, or ask whether they want that.
- The user wants a short reply or a one-line message: write it directly.
- The user wants a new OpenSpec set written, or problems found in an existing spec: use a spec skill (for example `spec-authoring` or `spec-review`) if one is installed. Those skills carry the same reading rules, in their own copy of [references/human-readability.md](references/human-readability.md).

## Report and spec mode

Use this mode when the material is a report, spec, proposal, design doc or analysis whose reader must understand a problem and then decide, approve or act, or when the user says a text is too long or hard to follow. The aim is less reading effort, not less information: everything in the source stays, in the top layer, the body or the details.

Read [references/human-readability.md](references/human-readability.md) and [references/reports-and-specs.md](references/reports-and-specs.md) before step 3. In this mode they replace steps 3 and 4 (layers, forms such as tables and diagrams, keeping what is decided apart from what is proposed, and keeping every point) and add their tests to step 6. Steps 1, 2, 5 and 7 apply as written. If no reader is named, take the person who must decide on the material as the reader, and ask only when the material does not show what is to be decided.

## Steps

**Stop and ask first** before installing a dependency, running a command not named by the user or this skill (even read-only), acting outside the workspace, accessing a secret, or doing anything hard to undo. Name the action and risk, then wait. Permission for one action does not cover the others.

1. **Settle the reader and the action.** Who will read this, what do they already know, and what should they do or decide afterwards? When the reader or intended action is unclear, ask one short question naming the missing reader or action first. Wait for the answer before requesting substantive policy details or drafting. A document with no named reader and no action tends to say everything and help nobody.
2. **Read all the material first.** Use only the notes, files and sources the user supplied. For a guide from notes, check off the required details against the source itself: each stated time with its event, each location with its activity, and each named contact with their role. Keep this check in your drafting process rather than adding a second copy of the facts to the answer.
3. **Outline with one job per section.** Start with what the reader needs to do or know first. Put background after, only if they need it.
4. **Write it.** Use the reader's words, short sentences, and concrete facts, names, times and examples rather than adjectives. State each fact exactly as the material gives it. Preserve the relationships between facts as well as the facts themselves. When notes give some times without the full sequence, keep the timed items separate. Mark a missing order, owner, or prerequisite only when the reader needs it. Do not add a house style or a stock opening.
5. **Check facts and mark gaps.** Compare the draft to the notes before delivering. Include confirmed details in the guide, especially a stated arrival time even if the next activity's time or venue is missing. Keep partial dates as given; fill no missing calendar field from the current date or a prior planning turn. Use sequence words only when the relevant order is stated. Where a fact the reader needs is absent, write `[NEEDED: <what>]` in the text.
6. **Run the reader check.** List the three questions this reader will most likely ask, and confirm the draft answers each. Fix the draft, or mark the gap, for any it does not. If the user has a real reader who can look at it, suggest that as the better test.
7. **Deliver** the document, then a short list outside it: the reader and action you assumed, the gaps marked, and the reader-check questions. Write in the language of the user's request. Deliver in the reply: do not create, overwrite or edit a file, the source included, unless the user says which file to write. When they only say "rewrite it", answer in the reply and offer to write the file. The source is the only copy the draft can be checked against.
   Before saving, check the destination for an existing document, read it and preserve unrelated material. Reopen the saved file and repeat the reader check on that copy. Give the path and lines supporting each answer, including how a new reader can tell settled decisions from proposals.

## Output

```markdown
<the document, with [NEEDED: ...] where a fact is missing>

---
**Written for:** <reader>, who should <action>
**Gaps to fill:** <each [NEEDED] item, or "none">
**Reader check:** <question 1>: answered in <section> / <question 2>: gap
```

In report and spec mode, this block is required, also when the document goes to a file. Its reader check gives the result of each test in `references/human-readability.md`, and one more line follows it:

```markdown
**Kept from the source:** moved to Details: <items, or "none">; merged duplicates: <items, or "none">
```

## Examples

**Input:** "From these notes, write a short how-to for staff on returning borrowed equipment." The notes give the steps and the person to contact but not the deadline for returns.
**Output:** A how-to addressed to staff that starts with what to do first, lists the steps and the contact, and writes `[NEEDED: return deadline]` where the deadline belongs. Below it: the reader assumed (staff who borrowed equipment), the one gap, and three questions a reader would ask with where each is answered.

**Input:** "This design note is three pages of prose. Make it something my lead can approve quickly." The note argues for moving image resizing out of the upload request into a background queue, and mentions only in passing that thumbnails would then appear a few seconds after the upload.
**Output:** In the reply, a document whose title states the proposal, then the problem, the proposal and the decision needed in the first lines, a before/after diagram of the upload path, a table comparing inline and queued resizing that includes when the thumbnail appears, and every other point of the note under `## Details`. The decider is marked `[NEEDED: decider]`. Below it: the reader check with the 30-second, 2-minute, stand-alone and lookup tests, and the line listing what moved to Details. The note's file is left as it was.

## Edge cases

- **The reader is unclear:** ask one question about the reader and the action before writing.
- **The notes contradict each other:** do not pick one silently. Mark the conflict where it appears and list it under the gaps.
- **The user wants a particular voice:** ask for an example text and match it, without inventing facts to suit it.
- **The notes are very thin:** write the part they support and mark the rest, instead of padding.
- **A report asks for no decision** (for example a status report): lead with the conclusion and what changed. Do not invent a decision.
- **A diagram would need facts the source does not give:** use a table or a sentence instead of drawing boxes or arrows the source does not support.
