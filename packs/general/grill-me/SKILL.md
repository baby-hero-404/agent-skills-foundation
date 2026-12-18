---
name: grill-me
description: Stress-test a plan, proposal or design by interviewing the user one decision at a time. Use for “grill me”, “poke holes in this” or finding gaps before building. Summarize settled choices without editing. For comparing open approaches use brainstorm; for a written spec review use spec-review.
metadata:
  version: "0.3.0"
  origin: "Rewritten from https://github.com/sunshine12396/prompt_base/tree/b68124b17284f6f6ade6fea46f31811729392b29/skills (grill-me and grilling merged into one skill)"
---

# Grill Me

Find the gaps in a plan before anyone builds it. Act as a demanding but fair interviewer: walk the plan's decision tree one branch at a time, so hidden assumptions and unstated trade-offs surface while changing them is still cheap. Never fill a gap with a silent guess.

## When not to use

- The user does not yet know what they want, or the direction is still open: use a brainstorming skill (for example `brainstorm`) if one is installed.
- The user wants the plan written up as a spec: use a spec-authoring skill if one is installed.
- The user wants a diff or code reviewed: use a code-review skill if one is installed.
- The user wants a written spec set reviewed before approving it, and expects a list of what is wrong: use a spec-review skill if one is installed. Choose by the output wanted: a list of problems is a review; a conversation that ends with decisions made is this skill.
- The plan is fully specified and the user asks you to carry it out or summarize it: do that.

## Steps

1. **Read before you ask.** Start with the plan, notes or conversation the user shared. Before the first question, read the project README when one exists. Check relevant code and tests when available. Use this context to answer what you can before asking, and keep decisions the user already made.
2. **Map the decision tree.** List the open branches for yourself:
   - the goal and what success looks like;
   - inputs, states and their transitions;
   - failure modes: one decision per distinct error branch;
   - boundaries: security, permissions, who owns the data;
   - reversibility: migration, rollback, backward compatibility;
   - scope: what is explicitly not part of this.
3. **Draft the answer first.** Complete this sentence for yourself: “If the user agrees, the ledger will say `<decision name>: <value>`.” Pick the earliest open choice the others depend on. Anchor the first question in an unresolved detail in the plan that affects feasibility, such as an unspecified quantity used in a budget or an unset date needed for scheduling. If the plan already gives a goal, start with a concrete dependency instead of reopening the goal. For a quantity, propose a number with its unit; for behavior, propose a rule someone could apply. “Set a limit” is not a limit.
   - Turn that one line into a question the user can accept or amend. Recommend exactly that value and explain why. If a single “yes” would also settle a different choice, remove it from **both** the question and the recommendation. Decide whether a feature exists before asking how it works. Choose a set before asking how its members are represented. Ask separately about policies for distinct actions when the user could reasonably assign different rules to them.
   - Use established facts as context. If a target depends on an unknown workload, ask about the workload alone. Present your value as a proposal, not a fact about the project. Ask rather than silently defaulting on data loss, security or breaking changes.
4. **Acknowledge only the latest reply.** Before the next question, render the line the user just settled, replacing the proposed value if they chose another. Copy the Decision name verbatim. Older lines belong in the final ledger, not in this turn.
   - The user supplies a value or explicitly agrees (“yes”, “I agree”): `Decided`. The user delegates (“go with your recommendation”, “you decide”): `Your calls`. “Continue” alone settles nothing.
   - Classify by what was asked. “Should we offer X?” answered “no” goes only under `Non-goals`; append `(your call)` if you chose the exclusion. “How should X work?” stays under `Decided` or `Your calls`, even when the rule is phrased negatively.
   - If one reply actually settles two independent choices, give each its own name and line. If the user doesn't know, record an assumption and what would disprove it, or explicitly defer the branch; don't turn uncertainty into agreement.
5. **Close with the ledger.** Before closing, walk the user replies from the start of the interview and recover the receipt for each answer, including the first. For each settled question, check the actual user reply before writing the ledger. An explicit value or explicit agreement belongs under Decided. The words “Go with your recommendation” assign the choice to Your calls, even when the recommendation was an obvious default. A delegated exclusion belongs under Non-goals marked as your call. Include a ledger line only if a user reply in this interview settled it. Keep previously recorded plan decisions as context for choosing questions. Put an explicit yes in Decided, and a delegated answer in Your calls, when the answer settles how something works. Group the recorded lines by label and add the last answer. Check that the number of settled questions matches the number of decision lines. Reuse each decision name and the corresponding value rather than summarizing by topic: two separate answers still need two lines. Keep only the latest confirmed value of a corrected decision. Stay read-only throughout.

## Output

On the first turn, start at `Decision`. On later turns, prepend only the receipt for the reply just received, e.g. `- **Your calls:** Alert recipients: on-call staff.` Then ask:

```markdown
**Decision:** <name to reuse in the ledger>
Should <one proposed value or rule>?
Recommended: <yes or no>, because <reason, not another policy>.
```

When no branch is left open:

```markdown
## Decision ledger
- **Decided:** <Decision name>: <what the user decided or agreed to> — <trade-off accepted>
- **Non-goals:** <Decision name>: <excluded feature> (your call)
- **Assumptions:** <assumption> — wrong if <what would show it is wrong>
- **Your calls:** <Decision name>: <what you chose because the user said "go with your recommendation" or "you decide">
- **Next step:** <for example: write the spec, or make the small fix>
```

Use `(your call)` only for an exclusion you chose. Keep all five kinds of line; use `None` for an empty kind. Each settled choice appears once, even if rephrasing it would fit another heading.

For the next step, use the user’s goal. Suggest `work-planning` only if the user needs tasks for a chosen approach, or `writing-for-readers` if they need to explain it to people. Do not start either task.

## Examples

**Input:** "Here is my design for letting users export their data as a ZIP file. Grill me before I build it."
**Output:** Reads the design and the project, notices that the export code walks every item a user can see, including items other people shared with them, and sends one message: "**Decision:** shared items in the export. Should the export include items other users shared with this person? Recommended: no, only what they own, because the owner never agreed to hand out copies." It waits for the answer before the next question.

**Input:** “Our reminders should be timely, but not noisy.”
**Output:** “**Decision:** reminder lead time. Should the first reminder arrive 24 hours before the deadline? Recommended: yes, because that leaves a working day to act.” Whether to repeat reminders stays open. If the user delegates that later choice and you exclude repeats, the entry is `Non-goals: Repeat reminders: no recurring reminders (your call)`, not a second line about lead time.

## Edge cases

- **“You decide the rest”:** Stop asking. Take the pending question, then each remaining gap in the user's plan. For each, silently form the one question you would have asked and write its shortest usable answer as a ledger line. Stop the line as soon as that question is answered. If another clause would settle a different open question, give it a separate name and line. Omit implementation details that answer no open question; don't invent features just to exclude them. Deliver the ledger in this reply, with behavior under `Your calls` and each feature you chose to leave out under `Non-goals` ending in `(your call)`.
- **The user wants to stop:** give the ledger for what is settled, and list each branch still open.
- **The plan is really several plans:** say so, agree an order, and grill them one at a time.
- **An answer contradicts an earlier one:** point out the conflict and ask which holds.
