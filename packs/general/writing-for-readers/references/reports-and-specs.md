# Report and Spec Mode

Rules for reports, specs, proposals, design docs and analyses whose reader must understand a problem and then decide, approve or act. The aim is to lower the effort of understanding without lowering the information: shorten the path to the point, never the content.

## 1. Reading layers

| Layer | Target reading time | Holds |
| --- | --- | --- |
| Top | About 30 seconds | A title that states the proposal or conclusion, the problem in one sentence, the answer, and the decision needed (with the decider and deadline when the material gives them). |
| Body | About 2 minutes | Cause, solution, options, trade-offs and risks. |
| Details | When the reader needs them | Implementation steps, data, schemas, edge cases, sources and everything else from the source. |

The times are targets to test the draft against, not limits. A short note may only need a top layer. Put the details layer last, under a `## Details` heading, with one labelled block per topic so the reader can jump to it from the body.

## 2. Choose a form for each kind of information

| Information | Preferred form |
| --- | --- |
| Conclusion, recommendation | Answer first: state it in the first lines, reasons after. The figures it rests on and what they mean go in their own blocks (section 4, Numbers). |
| Comparison of options | Comparison table: one row per criterion, one column per option. |
| Process, workflow | Flowchart when there are branches; numbered steps when there are none. |
| System structure | Architecture diagram: boxes for components, arrows for calls or data. |
| Interaction between components over time | Sequence diagram. |
| Change in behavior | Before / after. |
| Numbers, trends | Table, with unit, period and source next to the figures (section 4, Numbers); a chart only when the reader's viewer can render it. |
| Risks and trade-offs | Decision matrix: options against criteria, showing the cost each option accepts. |
| Implementation detail | The details layer. |

- Use a form only where it is clearer than a sentence. A single fact stays a sentence.
- Do not repeat in prose what a table or diagram already shows. A one-line label saying what to look at is enough.
- Put labels on the diagram itself (on boxes and arrows) and any explanation right next to it, so the reader does not look back and forth between two places.
- Draw diagrams as Mermaid when the reader's viewer renders it. Otherwise, or when you do not know, draw a plain-text diagram inside a code block, which displays everywhere.
- Keep diagrams at the overview level. Component internals go to the details layer.
- Draw only what the material states. A box or arrow the source does not support is an invented fact.

## 3. Blocks and terms

- Give each block one job and a heading that names it, such as "Problem", "Proposal", "Options", "Risks" or "Decision needed". A reader should find any block from the headings alone.
- Use one name for each thing. If the source uses two names for the same thing, use one everywhere and list the change in the notes outside the document. If you are not sure the two names mean the same thing, keep both and mark the question.
- Group long lists. When a list grows past what a reader can hold at once (roughly four or five items), group the items under labels, and keep each group to one kind of item: do not mix causes with actions.
- Order each group by one rule (time, parts of a whole, or importance) and keep that rule throughout the group.
- Cut what does not help the reader decide: generic introductions, restatements of the obvious, filler transitions. Cutting words is fine. Cutting facts is not (section 4).

## 4. Keep every piece of information

- Every fact, number, option, risk, caveat, owner and date in the source appears in the output, in the top layer, the body or the details. Moving a point to the details is allowed. Dropping it is not. Only exact duplicates may be merged.
- Keep certainty as the source states it. "May", "about" and "in load tests" stay. Turning "up to 40% faster in load tests" into "40% faster" changes the fact.
- Bring risks and trade-offs that the source mentions in passing up into the body: the decision often turns on them.
- When the reader needs something to decide that the material lacks (the decider, a deadline, the cost of an option, the alternatives considered), write `[NEEDED: <what>]` instead of inventing it.
- Before delivering, compare the draft with the source point by point. In the notes outside the document, list what moved to the details and which duplicates were merged.
- In the same pass, check each table and diagram: delete any list or paragraph that retells its rows or steps.

### Numbers

A figure without its denominator, unit, period or source can lead the reader to a wrong decision even when the document reads quickly.

- Keep each count with its denominator ("12 of 40 tickets"). Two rates with different denominators stay two figures, each saying what it counts; one does not stand for the other.
- A percentage says what it is a share of ("30% of tickets"), next to the count it comes from.
- Put the source (the run, document or survey, and its date) next to the main figures where they first appear, not only in the details.
- In a table of figures, give the unit or currency, the period and the source next to the figures. When the material does not give them, keep the number exactly and write `[NEEDED: unit]` or `[NEEDED: period]` next to it.
- A comparison of figures whose unit or period is missing holds only if both use the same one. Say so wherever the comparison appears, the title included ("plan B costs 40 less, if both prices cover the same period").
- Keep the observed figures, what they mean, and the recommendation in separate blocks. The recommendation names the figures it rests on.
- A table of qualities (effort, lock-in, risk) needs none of these fields.

## 5. Existing formats

If the user or the project already uses a template (an ADR, an RFC, a design doc or a spec format), keep its sections and their order and apply these rules inside them. Do not impose a framework or a fixed number of points that the user did not ask for.

## 6. Reader check

- **30-second test:** from the title and the top layer alone, can the reader say what the problem is, what is proposed and what they must decide?
- **2-minute test:** from the body, can they say why, what it costs and what could go wrong?
- **Lookup test:** does every point that moved to the details sit under a heading the reader can find it by?

Fix the draft, or mark the gap, for each test that fails.

## Template

```markdown
# <The proposal or conclusion, stated as a sentence>

**Problem:** <one sentence>
**Proposal:** <one or two sentences>
**Decision needed:** <the question the reader must answer>. Decider: <name or [NEEDED: decider]>. By: <date or [NEEDED: deadline]>.

## <Before / after | Options | How it works>
<the form chosen in section 2>

## Trade-offs and risks
<table or decision matrix>

## Details
### <label>
<material moved from the body>
```

## Example

A long note argues for moving image resizing out of the upload request. The output begins:

````markdown
# Proposal: resize uploaded images in a background queue

**Problem:** large uploads time out, because images are resized inside the upload request.
**Proposal:** store the original, answer the upload at once, and resize in a background worker.
**Decision needed:** do we accept thumbnails that appear a few seconds after the upload? Decider: [NEEDED: decider].

## Before / after

```text
Before:  Client ──► Upload API ──► Resize ──► Storage   (the upload waits for the resize)
After:   Client ──► Upload API ──► Storage ──► Queue ──► Resize worker
```

## Trade-offs

| Criterion | Inline (now) | Queue (proposed) |
| --- | --- | --- |
| Upload waits for the resize | Yes | No |
| Thumbnail ready when the upload returns | Yes | No, a few seconds later |
| New parts to run | None | A queue and a worker |
````
