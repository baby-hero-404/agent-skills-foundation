---
name: spec-authoring
description: Write or extend an OpenSpec set or software proposal before coding. Size it to the task, separate settled choices from proposals and state the decision, failure paths and checks so the draft stands alone. Mark new files pending approval. For reviewing an existing spec use spec-review.
metadata:
  version: "0.3.0"
  origin: "Brought up to standard from openspec-authoring at https://github.com/sunshine12396/prompt_base/tree/b68124b17284f6f6ade6fea46f31811729392b29/skills/openspec-authoring, with ideas from https://github.com/Fission-AI/OpenSpec/blob/4c2da48f1e439ebb8666a2c13c96f7252a3b1cfb/skills/openspec/SKILL.md (MIT). Wording, examples and templates are written for this project."
---

# Spec Authoring

Write down what will be built, why, and how to tell it works, before any code exists. A spec is a short contract that keeps the intent, the decisions and the boundaries from being lost between the person who asked and whoever builds it. It is not a bureaucratic form: if a section would be empty or only repeat another one, leave it out.

## When not to use

- The change is trivial (a typo, a rename, a one-line fix): do it and say what you did.
- A spec set already exists and the user wants it checked: use a spec-review skill (for example `spec-review`) if one is installed.
- The direction is not chosen yet: use a brainstorming skill (for example `brainstorm`) first, if one is installed.
- The user only wants a to-do list for non-software work: use a work-planning skill (for example `work-planning`) if one is installed.

## Approval is a recorded review

The status describes an event that has already happened. Writing a new set creates a draft. Complete the requested design and write `Status: pending approval` in every new file. Before replying, inspect all status lines and correct any that claim approval for this draft. If the requester also asks to mark it approved, tell them the files are pending and how they can approve the finished draft after reading it.

## Steps

**Stop and ask first** before installing a dependency, running a command not named by the user or this skill (even read-only), acting outside the workspace, accessing a secret, or doing anything hard to undo. Name the action and risk, then wait. Permission for one action does not cover the others.

1. **Look for where plans live.** Specs go under `docs/openspecs/<task-name>/` unless the project already has another place; follow the project. If a spec for this task exists, extend it instead of starting a second one. Never create a parallel plan file elsewhere.
2. **Understand the request and read what bears on it.** Read the relevant code, docs and decisions already made. Ask the user only what the project cannot answer and what changes the spec. Do not ask again for things they already decided.
3. **Settle the reader.** Read [references/human-readability.md](references/human-readability.md) and answer its section 1 for this set: who approves it, what they must understand, what they must decide, and what only serves whoever builds it. Note which choices the requester has already made and which ones you will propose.
4. **Choose the size** from [references/templates.md](references/templates.md): Small, Medium or Large. Go one size up when the task changes a public interface, a data format or stored data, security or login, talks across services, or must stay compatible with older clients. Go one size down when it stays inside one module, changes no interface or data, and existing tests already cover the behavior. Say which size you chose and why.
5. **Write the files** from the templates in that reference. Put a `Status: pending approval` line immediately after the title in every file, even files that contain only scenarios or design notes. Before reporting completion, check that each saved file has that line. Use the equivalent phrase if the files use another language. Rules for every file:
   - Say *why*, and state each decision with the alternative you rejected.
   - Give every behavior a way to check it: a concrete action and the result expected.
   - Write one failure scenario for each distinct way the work can fail. These are the paths people forget.
   - Write for a reader who did not see the conversation (sections 2 and 3 of `human-readability.md`). Write each decision, option and constraint out; a code or link only follows the words as a trace. Keep the requester's choices apart from your proposals, and give every open question its options and what each one costs.
   - Put the problem, the proposal and the decision needed first, then what is already decided, the options, costs and risks, and implementation detail last (section 4). Use a table, before/after or diagram only where it is clearer than a sentence (sections 5 and 8).
   - Use plain words a new reader understands on the first read. Use everyday wording in the proposal. When a technical term is needed, explain it at its first use so a reviewer can understand the decision.
   - Do not leave a section empty, do not number requirements with codes such as `REQ-001`, and do not repeat the same criterion in two files.
6. **Set the status to pending approval.** Write it in the language of the document ("Chờ duyệt" in a Vietnamese document). Never write "approved" yourself, even if the user says to. Record approval only after the maintainer confirms that they reviewed and approved the exact spec revision. A request to draft the spec and set its status is a drafting request. Keep every status field pending on this pass and explain what the maintainer can confirm after reviewing the files.
7. **Run the reader check** in section 9 of `human-readability.md` on the file the approver reads first (`proposal.md`, or `spec.md` for a Small set), and fix what fails.
   Reopen every file you wrote. Check its status and follow cross-references to the actual requirements and checks. Cite the path and line of each status and where the main outcome is tested. If a check is missing, fix it before delivery.
8. **Stop.** Do not start implementing. Give the user the list of files, the size you chose, the reader check and the questions that are still open, then wait for approval.

## Output

The files under `docs/openspecs/<task-name>/` and a short reply:

```markdown
Spec written: docs/openspecs/<task-name>/ (<Small | Medium | Large>, because <reason>)
Files: <list>
Status: pending approval
Reader check: <30-second, 2-minute, stand-alone and lookup tests: pass, or what is still open>
Open questions: <list, or "none">
```

For a complete small example, see [references/example-small-spec.md](references/example-small-spec.md).

## Edge cases

- **The user says to mark it approved so work can start:** keep "pending approval" and say that the user can edit the status themselves, or tell you after they have reviewed it.
- **The spec would be only a few lines:** that is correct for a Small task. Do not pad it to look thorough, and add no table, diagram or details section it does not need.
- **Extending a set that leans on codes or other documents:** the text you add or change follows the rules above. Where it touches a passage that names only a code, a past session or another document, write the meaning next to it. Do not copy that style into new text, and do not rewrite sections the change does not touch; list the remaining code-only passages in the reply.
- **A decision is still open:** write it under open questions with the options, not as a decision.
- **The project writes docs in another language:** write the spec in that language and keep identifiers, file names and commands as they are.
