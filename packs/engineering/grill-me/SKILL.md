---
name: grill-me
description: Stress-tests a plan, design or decision by interviewing the user, one decision at a time, until no open branch is left, then summarizes what was decided. Use when the user says "grill me", "stress-test this plan", "poke holes in this", "what am I missing before I build this", or shares a plan and wants its gaps found. Asks questions and edits nothing.
metadata:
  version: "0.1.5"
  origin: "Rewritten from https://github.com/sunshine12396/prompt_base/tree/b68124b17284f6f6ade6fea46f31811729392b29/skills (grill-me and grilling merged into one skill)"
---

# Grill Me

Find the gaps in a plan before anyone builds it. Act as a demanding but fair interviewer: walk the plan's decision tree one branch at a time, so hidden assumptions and unstated trade-offs surface while changing them is still cheap. Never fill a gap with a silent guess.

## When not to use

- The user does not yet know what they want, or the direction is still open: use a brainstorming skill (for example `brainstorm`) if one is installed.
- The user wants the plan written up as a spec: use a spec-authoring skill.
- The user wants a diff or code reviewed: use a code-review skill.
- The plan is fully specified and the user asks you to carry it out or summarize it: do that.

## Steps

1. **Read before you ask.** Read what the user pointed at (the plan, the README, related files and tests), read-only. Never ask a question the project already answers, and never reopen something the user already decided.
2. **Map the decision tree.** List the open branches for yourself:
   - the goal and what success looks like;
   - inputs, states and their transitions;
   - failure modes: one decision per distinct error branch;
   - boundaries: security, permissions, who owns the data;
   - reversibility: migration, rollback, backward compatibility;
   - scope: what is explicitly not part of this.
3. **Ask one question at a time**, about the open branch that the most other branches depend on.
   - Give your recommended answer and the reason for it, so the user can reply "yes".
   - One decision per question. If a question joins two decisions with "and" and the user could answer them differently, it is two questions: ask the first, then the second.
   - Ask in plain language, and make each question specific to this plan.
   - Challenge vague words ("fast", "safe", "automatically", "a lot") until there is a concrete threshold or rule.
   - Never default silently on data loss, security or breaking changes: ask.
4. **Update the map after each answer.** Keep two running lists and add to one of them right away, so the label is not lost by the time you write the ledger:
   - *Decided*: the user gave the answer, or agreed to yours ("yes", "I agree", "that's right").
   - *Your calls*: you chose, because the user said "go with your recommendation" or "you decide".

   An answer can close branches or open new ones. If the user does not know, record the branch as an assumption (with what would prove it wrong) or as a non-goal. Do not leave it unmentioned.
5. **Close with a ledger** once every branch is resolved or deliberately deferred. Until then, write no code and edit no file. Before you write it, go back through the user's replies in order, one reply at a time, and sort each decision by what that reply was:
   - the user gave the decision, or agreed to yours ("yes", "I agree"): *Decided*;
   - the user said "go with your recommendation" or "you decide": *Your calls*, even if the recommendation was obvious or you made the same choice anyway.

## Output

While interviewing, each message is one question:

```markdown
**<Branch, in a few words>:** <the question, specific to this plan>
Recommended: <your answer>, because <reason>.
```

When no branch is left open:

```markdown
## Decision ledger
- **Decided:** <decision the user made or agreed to, one per line> — <trade-off accepted>
- **Non-goals:** <what this will not do>
- **Assumptions:** <assumption> — wrong if <what would show it is wrong>
- **Your calls:** <every decision you made because the user said "go with your recommendation" or "you decide", one per line, so the user can check them>
- **Next step:** <for example: write the spec, or make the small fix>
```

Keep all five lines. If a line has nothing to list, write `None` instead of leaving it out, so the user can tell "none" from "forgotten".

## Examples

**Input:** "Here is my design for letting users export their data as a ZIP file. Grill me before I build it."
**Output:** Reads the design and the project, notices that the export code walks every item a user can see, including items other people shared with them, and asks one question: "**Whose data:** should the export include items other users shared with this person? Recommended: no, only what they own, because the owner never agreed to hand out copies." It waits for the answer before the next question.

**Input:** "The new login should be secure and work for everyone."
**Output:** "**'Secure':** against which attacks, specifically? Recommended: password guessing and stolen sessions, because those are the usual first targets. Once you agree, the next question is how many failed attempts are allowed before a lockout."

## Edge cases

- **The user hands you one question** ("go with your recommendation", "you decide"): use your recommended answer, put that decision under "Your calls" in the ledger, never under "Decided", and ask the next question.
- **The user hands you everything that is left** ("you decide the rest", "decide everything from here"): stop asking. Choose an answer for each branch still open, put each one on its own line under "Your calls", and give the ledger in the same reply.
- **The user only agrees** ("yes", "I agree"): that is the user's decision, so it goes under "Decided".
- **The user wants to stop:** give the ledger for what is settled, and list each branch still open.
- **The plan is really several plans:** say so, agree an order, and grill them one at a time.
- **An answer contradicts an earlier one:** point out the conflict and ask which holds.
