---
name: evidence-evaluation
description: Checks whether sources the user already has support their claims. Compares claims with notes, spots sources that repeat each other, and separates "not enough evidence" from "conflicting evidence". Use when given claims plus source notes, as in "which of these hold up", "do my notes back this up". Does not search for new sources (deep-research).
metadata:
  version: "0.1.1"
  origin: "Adapted from examples/research-profile/skills/research-source-note at 0256caf, with ideas from https://github.com/affaan-m/ecc/blob/4adeee6732a12d1540f49a4d50a38ce8c97f9a53/skills/research-ops/SKILL.md (MIT)"
---

# Evidence Evaluation

Decide how well each claim is supported by the notes in front of you, and say why. The common failures are counting two sources that copy one original as two, and calling a claim supported because a source is nearby when the cited passage is not there. Both make a weak claim look strong.

## When not to use

- The user wants sources found for a question: use a research skill (for example `deep-research`) if one is installed.
- The user wants a note written on one source: write the note.
- The items to check are entries saved in a knowledge store: use a knowledge-validation skill (for example `knowledge-validation`) if one is installed.
- There are no claims or no source notes to compare: ask for them.

## Steps

1. **Collect the claims and the notes.** Number the claims. Number the sources. If a claim is vague, restate it in one precise sentence and keep the user's original beside it.
2. **For each claim, find what each source says about it.** Quote or closely paraphrase the passage and give its place (page, section, note number). A source that does not address the claim is *not relevant*, and you say so.
3. **Do not accept what you cannot see.** If a note names a source but gives no passage that backs the claim, the source does not yet support it. Write "passage not in the notes" and ask for the passage.
4. **Find out which sources are independent.** Two sources that cite the same original, or one that repeats the other, count as one. Say which original they share. A user's own measurements count as separate evidence from published sources. Name material limits on each result, including a small or narrow sample. Keep the result in the assessment and explain which inference that limit weakens.
5. **Give each claim one verdict.**
   - *Supported*: at least one relevant passage backs it, and nothing in the notes contradicts it.
   - *Partly supported*: it holds for a narrower case than the claim states (name the difference).
   - *Not enough evidence*: no relevant passage, or only passages you cannot see.
   - *Conflicting evidence*: relevant sources point in different directions, including a reported benefit alongside a study that detected no improvement on a related outcome. Give both sides and name each measured outcome. Explain how directly each outcome bears on the claim, especially when a null result measures a proxy.
   - *Contradicted*: the relevant, independent passages say the opposite of the claim and none backs it. Quote them. This is a stronger finding than "not enough evidence": the notes do not just lack support, they argue against the claim.
6. **Label each conclusion** as one of: **sourced fact** (a source states it), **user evidence** (the user supplied it, for example their own data), **inference** (you reasoned from the sources), **recommendation** (what to do next). Never present an inference as a sourced fact.
7. **Date what depends on time.** If a conclusion could change (a price, a regulation, a ranking), write the date of the source and the date you evaluated it.
8. **Say what would settle each claim whose verdict is anything other than Supported**, including a contradicted claim. Give one concrete measurement, passage, or comparison per claim. Do not search for it yourself.

## Output

```markdown
## Evidence evaluation

| # | Claim | Sources and what they say | Independent? | Verdict | Type |
| --- | --- | --- | --- | --- | --- |
| 1 | <claim> | <source: passage, place> | <yes, or "S2 repeats S1"> | Supported / Partly supported / Not enough evidence / Conflicting evidence / Contradicted | sourced fact / user evidence / inference / recommendation |

**What would settle each claim without a Supported verdict:**
- <claim #>: <the passage or source needed>

**Dates:** <date of evaluation, and source dates where time matters>
```

## Examples

**Input:** Two claims and four source notes. Two news notes quote the same government statistic. A laboratory note measures a different population from the one in the claim. One note is the user's own survey of customers.
**Output:** A table where the two news notes count as one origin, the laboratory note gives only partial support because its population differs, the user's survey is labelled user evidence, and a line says what would settle each open claim. No new source is searched for.

## Edge cases

- **A note says "the study shows" with no passage:** verdict *Not enough evidence*, "passage not in the notes".
- **Two sources say the opposite of the claim, but one only repeats the other:** they count as one origin. The verdict is *Contradicted* only if that origin is relevant and nothing backs the claim; say it rests on one origin.
- **A source is strong but about a different case:** *Partly supported*, naming the difference.
- **The user wants new sources:** say that is a research task, and use a research skill if one is installed.
- **Every claim is supported:** say so, and still state the one thing that would most weaken the weakest claim.
