# Report and Spec Mode

Rules for restructuring a report, spec, proposal, design doc or analysis whose reader must understand a problem and then decide, approve or act. The aim is to lower the effort of understanding without lowering the information: shorten the path to the point, never the content.

The reading layers, forms, blocks and terms, numbers and the reader check are in [human-readability.md](human-readability.md), shared with the spec skills. This file adds what restructuring an existing text needs.

## 1. Keep every piece of information

- Every fact, number, option, risk, caveat, owner and date in the source appears in the output, in the top layer, the body or the details. Moving a point to the details is allowed. Dropping it is not. Only exact duplicates may be merged.
- Keep certainty as the source states it. "May", "about" and "in load tests" stay. Turning "up to 40% faster in load tests" into "40% faster" changes the fact.
- Bring risks and trade-offs that the source mentions in passing up into the body: the decision often turns on them.
- When the reader needs something to decide that the material lacks (the decider, a deadline, the cost of an option, the alternatives considered), write `[NEEDED: <what>]` instead of inventing it.
- Before delivering, compare the draft with the source point by point. In the notes outside the document, list what moved to the details and which duplicates were merged.
- In the same pass, check each table and diagram: delete any list or paragraph that retells its rows or steps.

## 2. Existing formats

If the user or the project already uses a template (an ADR, an RFC, a design doc or a spec format), keep its sections and their order and apply these rules inside them. Do not impose a framework or a fixed number of points that the user did not ask for.

## Template

```markdown
# <The proposal or conclusion, stated as a sentence>

**Problem:** <one sentence>
**Proposal:** <one or two sentences>
**Decision needed:** <the question the reader must answer>. Decider: <name or [NEEDED: decider]>. By: <date or [NEEDED: deadline]>.

## Already decided
<choices the source records as made, written out; leave out when there are none>

## <Before / after | Options | How it works>
<the form chosen by section 5 of human-readability.md>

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
