---
name: research-source-note
description: Write a note on one source (a paper, article, talk or report) as a list of its claims, each with where it was made and a confidence label. Use when the user gives a source and asks for notes, key claims or a reading note, even if they never say "source note". Not for a full literature review, a translation or a critique of the source.
metadata:
  version: "0.1.2"
---

# Research Source Note

Turn one source into a note of its claims. This is a sample skill for the research profile: it shows the **Create** method, a skill nothing in the Foundation covers.

## When not to use

- A review across many sources, a translation, or a critique of the source's quality.
- The user wants an answer to a question, not a note on a source.

## Steps

1. **Read only the source the user gave.** If you cannot read it (no access, only a title), say so and write nothing. Never write claims from memory of what such a source "usually" says.
2. **Read the preferences.** Use `research-preferences.md` from the path the user gives, or from the project if it has a copy. Without it, cite as author, year and section in brackets, and use the labels `high`, `medium`, `low`.
3. **Extract claims.** A claim is something the source states as true. Keep the source's wording close; do not add your own conclusions. Give each claim the place it was made (page or section) and a confidence label: how well the source itself supports it (for example, it reports data, or only asserts it).
4. **Apply the rule `cite-every-claim` if the project has it.** Every claim carries its citation. A claim you cannot place in the source is written with `unsourced` and no citation; do not invent a location.
5. **Check before answering.** Find each claim again at its citation in the source. A claim you cannot find there becomes `unsourced` or is removed; a part you did not read goes under **Not covered**.
6. **Write the note** in the form below.

## Output

```markdown
## Source note: <title>

**Source:** <author, year, title, where it was read>
**Read:** <whole | part: which part>

| # | Claim | Citation | Confidence |
| --- | --- | --- | --- |
| 1 | <claim, close to the source's words> | <citation, or unsourced> | <label> |

**Not covered:** <parts of the source not read, or "none">
```

## Examples

**Input:** "Make a source note of this article" with an article by Lopez (2021) that says in section 3 that its survey of 400 users found 62% prefer short notes, and in section 5 that this "suggests" a design change.
**Output:**
```markdown
## Source note: Short notes in task tools

**Source:** Lopez, 2021, "Short notes in task tools", the article text provided
**Read:** whole

| # | Claim | Citation | Confidence |
| --- | --- | --- | --- |
| 1 | 62% of 400 surveyed users prefer short notes | [Lopez 2021, s. 3] | high |
| 2 | The result suggests a design change | [Lopez 2021, s. 5] | low |

**Not covered:** none
```

## Edge cases

- **Only the abstract is available:** use only its claims, cite the abstract and set `Read: part: abstract`. A title without source text is the no-note case in Step 1.
- **The source contradicts itself:** write both claims with their places, and mention the contradiction.
- **The source quotes another source:** attribute the claim to the quoted source inside the claim, and cite the place where it appears in this source.
