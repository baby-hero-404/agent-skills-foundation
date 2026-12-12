---
name: writing-for-readers
description: Writes documents people read (guides, proposals, reports, invitations) from notes the user supplies. Settles the reader and what they should do, keeps facts exact, marks missing facts, and runs a reader check. Use for "turn these notes into a guide", "write this up for". Not for AGENTS.md or SKILL.md text (writing-for-agents).
license: MIT
metadata:
  version: "0.1.4"
  origin: "Adapted from ideas in https://github.com/affaan-m/ecc/blob/4adeee6732a12d1540f49a4d50a38ce8c97f9a53/skills/article-writing/SKILL.md (MIT); the reader check follows the idea of testing a document with a fresh reader in https://github.com/anthropics/skills/blob/c82f95bc9d46711013adb11f692bcd915f559ce0/skills/doc-coauthoring/SKILL.md"
---

# Writing for Readers

A document is good when its reader can do what they need after reading it. Write for that person, from facts the user gave you, and leave a visible gap where a fact is missing: a confident guess in a guide to a new employee becomes a wrong room number on their first morning.

## When not to use

- The reader is an agent (an `AGENTS.md`, a `SKILL.md`, instructions for an assistant): use an agent-writing skill (for example `writing-for-agents`) if one is installed.
- The user wants the final file as a PDF with layout and page numbers: use a report-layout skill if one is installed, or ask whether they want that.
- The user wants a short reply or a one-line message: write it directly.

## Steps

1. **Settle the reader and the action.** Who will read this, what do they already know, and what should they do or decide afterwards? When the reader or intended action is unclear, ask one short question naming the missing reader or action first. Wait for the answer before requesting substantive policy details or drafting. A document with no named reader and no action tends to say everything and help nobody.
2. **Read all the material first.** Use only the notes, files and sources the user supplied. For a guide from notes, check off the required details against the source itself: each stated time with its event, each location with its activity, and each named contact with their role. Keep this check in your drafting process rather than adding a second copy of the facts to the answer.
3. **Outline with one job per section.** Start with what the reader needs to do or know first. Put background after, only if they need it.
4. **Write it.** Use the reader's words, short sentences, and concrete facts, names, times and examples rather than adjectives. State each fact exactly as the material gives it. Preserve the relationships between facts as well as the facts themselves. When notes give some times without the full sequence, keep the timed items separate. Mark a missing order, owner, or prerequisite only when the reader needs it. Do not add a house style or a stock opening.
5. **Check facts and mark gaps.** Compare the draft to the notes before delivering. Include confirmed details in the guide, especially a stated arrival time even if the next activity's time or venue is missing. Keep partial dates as given; fill no missing calendar field from the current date or a prior planning turn. Use sequence words only when the relevant order is stated. Where a fact the reader needs is absent, write `[NEEDED: <what>]` in the text.
6. **Run the reader check.** List the three questions this reader will most likely ask, and confirm the draft answers each. Fix the draft, or mark the gap, for any it does not. If the user has a real reader who can look at it, suggest that as the better test.
7. **Deliver** the document, then a short list outside it: the reader and action you assumed, the gaps marked, and the reader-check questions. Write in the language of the user's request. Do not create a file or a PDF unless asked.

## Output

```markdown
<the document, with [NEEDED: ...] where a fact is missing>

---
**Written for:** <reader>, who should <action>
**Gaps to fill:** <each [NEEDED] item, or "none">
**Reader check:** <question 1>: answered in <section> / <question 2>: gap
```

## Examples

**Input:** "From these notes, write a short how-to for staff on returning borrowed equipment." The notes give the steps and the person to contact but not the deadline for returns.
**Output:** A how-to addressed to staff that starts with what to do first, lists the steps and the contact, and writes `[NEEDED: return deadline]` where the deadline belongs. Below it: the reader assumed (staff who borrowed equipment), the one gap, and three questions a reader would ask with where each is answered.

## Edge cases

- **The reader is unclear:** ask one question about the reader and the action before writing.
- **The notes contradict each other:** do not pick one silently. Mark the conflict where it appears and list it under the gaps.
- **The user wants a particular voice:** ask for an example text and match it, without inventing facts to suit it.
- **The notes are very thin:** write the part they support and mark the rest, instead of padding.
