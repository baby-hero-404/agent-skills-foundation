# Human Readability for Decision Documents

Shared by `writing-for-readers`, `spec-authoring` and `spec-review`; every copy is identical. These rules are for documents a person reads to understand a problem and then decide, approve or act: proposals, designs, specs, reports and analyses. The aim is less effort to understand, not less information. Documents an agent reads (`AGENTS.md`, `SKILL.md`, instructions for an assistant) follow other rules.

## 1. Settle the reader first

Answer these from the request and the material; ask only what they do not show:

- Who reads this, and what do they already know?
- What must they understand?
- What must they decide or approve?
- Which content only serves whoever builds or checks the work?

The first three answers fill the top of the document. The last one goes to the details.

## 2. The document stands on its own

A reader who did not see the conversation, does not know the decision codes and has not opened the related documents can still tell what is proposed, what is already decided and what they must decide.

- Write each decision, option and constraint out where the reader needs it. A code (`D2`, `B9`) or a link may follow as a trace; it never replaces the words.

  | Fails | Passes |
  | --- | --- |
  | "The four choices are recorded in D1–D4." | "You chose to write the test cases and change the skill together, then evaluate once (D1)." |
  | "Follows D3 of the platform spec." | "Keeps one reference file per platform, as the platform spec decided." |

- A code is unique within one document. When you cite another document's decision, write what it says: two documents can use the same code for different things.
- Do not lean on "as discussed", "the feedback", "the session" or "the previous version" without saying what it said.

## 3. Keep what is decided apart from what is proposed

- Choices the decider has already made sit under their own heading, written out in full, apart from new proposals.
- Never present a proposal as decided, or a settled choice as still open.
- Each decision still needed is a question with its options and what each option costs.

## 4. Reading layers

| Layer | Target reading time | Holds |
| --- | --- | --- |
| Top | About 30 seconds | A title that states the proposal or conclusion, the problem in one sentence, the answer, and the decision needed (with the decider and deadline when the material gives them). |
| Body | About 2 minutes | What is already decided, then cause, solution, options, trade-offs and risks. |
| Details | When the reader needs them | Implementation steps, data, schemas, edge cases, decision codes, version history, sources and everything else. |

The times are targets to test the draft against, not limits, and no one has measured them with real readers. A short note may only need a top layer. Put the details last, under a `## Details` heading or the section the format already has for them, with one labelled block per topic so the reader can jump to it from the body.

## 5. Choose a form for each kind of information

| Information | Preferred form |
| --- | --- |
| Conclusion, recommendation | Answer first: state it in the first lines, reasons after. The figures it rests on and what they mean go in their own blocks (section 7). |
| Decision still needed | A question with its options and the cost each option accepts. |
| Comparison of options | Comparison table: one row per criterion, one column per option. |
| Process, workflow | Flowchart when there are branches; numbered steps when there are none. |
| System structure | Architecture diagram: boxes for components, arrows for calls or data. |
| Interaction between components over time | Sequence diagram. |
| Change in behavior | Before / after. |
| Numbers, trends | Table, with unit, period and source next to the figures (section 7); a chart only when the reader's viewer can render it. |
| Risks and trade-offs | Decision matrix: options against criteria, showing the cost each option accepts. |
| Implementation detail | The details layer. |

- Do not repeat in prose what a table or diagram already shows. A one-line label saying what to look at is enough.
- Put labels on the diagram itself (on boxes and arrows) and any explanation right next to it, so the reader does not look back and forth between two places.
- Draw diagrams as Mermaid when the reader's viewer renders it. Otherwise, or when you do not know, draw a plain-text diagram inside a code block, which displays everywhere.
- Keep diagrams at the overview level. Component internals go to the details layer.
- Draw only what the material states. A box or arrow the source does not support is an invented fact.

## 6. Blocks and terms

- Give each block one job and a heading that names it, such as "Problem", "Proposal", "Options", "Risks" or "Decision needed". A reader should find any block from the headings alone.
- Use one name for each thing. If the material uses two names for the same thing, use one everywhere. If you are not sure the two names mean the same thing, keep both and mark the question.
- Group long lists. When a list grows past what a reader can hold at once (roughly four or five items), group the items under labels, and keep each group to one kind of item: do not mix causes with actions.
- Order each group by one rule (time, parts of a whole, or importance) and keep that rule throughout the group.
- Cut what does not help the reader decide: generic introductions, restatements of the obvious, filler transitions. Cutting words is fine. Cutting facts is not.

## 7. Numbers

A figure without its denominator, unit, period or source can lead the reader to a wrong decision even when the document reads quickly.

- Keep each count with its denominator ("12 of 40 tickets"). Two rates with different denominators stay two figures, each saying what it counts; one does not stand for the other.
- A percentage says what it is a share of ("30% of tickets"), next to the count it comes from.
- Put the source (the run, document or survey, and its date) next to the main figures where they first appear, not only in the details.
- In a table of figures, give the unit or currency, the period and the source next to the figures. When the material does not give them, keep the number exactly and mark the gap, for example `[NEEDED: unit]`.
- A comparison of figures whose unit or period is missing holds only if both use the same one. Say so wherever the comparison appears, the title included ("plan B costs 40 less, if both prices cover the same period").
- Keep the observed figures, what they mean, and the recommendation in separate blocks. The recommendation names the figures it rests on.
- A table of qualities (effort, lock-in, risk) needs none of these fields.

## 8. Proportion

Use a table, diagram, before/after or extra layer only where it is clearer than a sentence. A single fact stays a sentence. A small, clear document stays small: do not add sections, diagrams or a details layer it does not need.

## 9. Reader check

- **30-second test:** from the title and the top layer alone, can the reader say what the problem is, what is proposed and what they must decide?
- **2-minute test:** from the body, can they say why, what it costs and what could go wrong?
- **Stand-alone test:** without the conversation, the codes or another document, can they tell what is already decided from what is proposed?
- **Lookup test:** does every detail sit under a heading the reader can find it by?

A writer fixes the draft, or marks the gap, for each test that fails. A reviewer reports each failure as a finding.
