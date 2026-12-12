---
name: work-planning
description: Turns a chosen goal into an ordered plan with tasks, owners, timing and done-signs, using only the deadline, people and limits the user gives. Works without a repository. Use for "break this down", "who does what", "plan the next two weeks". Points to an existing plan instead of writing a second one. Not for choosing between options.
metadata:
  version: "0.1.1"
---

# Work Planning

Turn a decided goal into work people can start on. A plan is only useful if it respects what the user actually has: their deadline, their people, their budget. A plan that quietly adds a person or a deadline is a guess that looks like a commitment.

## When not to use

- The direction is not chosen yet: use a brainstorming skill (for example `brainstorm`) if one is installed.
- A plan or task list already lives somewhere the project uses (an OpenSpec `tasks.md`, an issue tracker, a plan file the user names): read it and point to it, as step 1 says.
- The work is software that needs expected behavior and acceptance criteria written first: use a spec-authoring skill if one is installed.
- The user wants an existing plan challenged for gaps: use a decision-tree interview skill (for example `grill-me`) if one is installed.

## Steps

1. **Look for the plan's home first.** If the project already has a task list or plan (for example `docs/openspecs/<task>/tasks.md`, a `tasks.md`, or a place the user mentions), do not write a second one. Name that file, say what it shows is next, and ask what the user wants changed in it. Having two plans means they drift apart.
2. **Collect the inputs.** You need the goal, the deadline or time frame, the people and what each can do, and the limits (budget, tools, other commitments). First check whether the goal, people and time already show a shortfall. If they do, lead with the shortfall and offer concrete choices to reduce the scope, extend the time, or add help. Ask which limit may change before drafting a full plan. When feasibility depends on a missing input, ask for what is missing in one message. Never invent a deadline, a person or a budget. If the user says to choose for them, offer your choice as a proposal marked "to confirm", not as a fact.
3. **Split the goal into tasks.** Each task starts with a verb, is small enough for one person to finish, and has a **done when** line that someone else could check. Order them by what depends on what.
4. **Assign only the people given.** Put a name on a task only if the user gave that person and the task fits their role. Otherwise write `unassigned: needs an owner`. Keep each person's load realistic for the time frame.
5. **Place tasks in the user's own time frame.** Use their words (day 3, week 2, before the 15th) and do not turn them into calendar dates you cannot know.
6. **Check the plan against the limits.** Does everything fit before the deadline, within the budget, with the people available? If not, say what does not fit and what could be cut or moved. Do not shrink the goal on your own.
7. **Name the main dependencies and the two or three risks** most likely to delay it, each with one line on what to do about it.
8. **Deliver it in the reply.** Save to a file only if the user asks, or if step 1 found a home that should hold it.

## Output

```markdown
## Plan: <goal>

**Given:** deadline <...>; people <...>; limits <...>
**To confirm:** <anything you proposed that the user did not state, or "nothing">

| # | Task | Owner | When | Done when | Depends on |
| --- | --- | --- | --- | --- | --- |
| 1 | <verb + object> | <name, or unassigned: needs an owner> | <user's time frame> | <checkable sign> | <task numbers or none> |

**Risks:**
- <risk>: <what to do>

**Open questions:** <what you still need, or "none">
```

## Examples

**Input:** "We decided to start a monthly newsletter and send the first issue in three weeks. Lan can write, Minh can design, and there is no budget." 
**Output:** A table of tasks inside the three weeks with Lan on topics and drafts and Minh on the template and layout, each with a done-when line, and tasks that need an owner marked as such (for example the mailing list), since nobody else was named. Nothing needs a paid tool, and no third person is added. A risk about drafts arriving late has a fallback. It does not reopen the choice to do a newsletter.

**Input:** "Plan the product launch." No date, team or budget.
**Output:** One message asking for the launch date, who is available and what the launch must include, saying why each changes the plan. No tasks yet.

## Edge cases

- **A plan already exists:** point to it and stop, as in step 1. Add to it only when the user asks.
- **The user will not give a deadline:** write the plan as an ordered sequence without dates, and say that the order is the only thing it promises.
- **The plan does not fit the limits:** show the shortfall first, then the options to cut or move work. Let the user choose.
- **The task is in software but there is no spec yet:** say that a spec-authoring skill is the better first step, and offer to plan the preparation work anyway.
