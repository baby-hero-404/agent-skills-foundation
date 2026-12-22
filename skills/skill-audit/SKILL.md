---
name: skill-audit
description: Audit a skill library for overlap, contradictory instructions, stale evaluations or broken links. Screen cases, scripts and safety stops before queuing model runs. Use to review installed skills or decide which to keep. Read-only; never run or grade the candidates.
metadata:
  version: "0.6.1"
  origin: "Ideas from https://github.com/vercel-labs/skills/tree/48b26c69ffee94fe2208b77230204f5200d76a80 (skills check, --rename) and the trigger collision check in https://github.com/sunshine12396/prompt_base (scripts/trigger_test.py); rewritten, no text copied"
---

# Skill Audit

Keep a skill library small and trustworthy: every skill does one job, no two skills fight over the same request, and nothing is quietly out of date. This skill only reads and reports. Changing a skill is a separate step.

## When not to use

- Finding published skills to add: use a discovery skill (for example `skill-discovery`).
- Checking whether one skill works: use an evaluation skill (for example `skill-evaluator`).
- Fixing a skill that is known to be wrong: use an improvement skill (for example `skill-improvement`).
- Checking a project's own rules (agent rule files such as `AGENTS.md`, contributing guides, the project context) for conflicts or stale references: use a rule audit skill (for example `rule-audit`).
- Duplicate or stale lessons in a memory store: use a memory consolidation skill (for example `memory-consolidation`).

## Step 1: Take inventory

List the skills in scope: the folder the user names, or every skill folder in the repository. For each skill, record:

- `name`, `description`, `metadata.version`, `metadata.origin`, and its path (deriving `<namespace>` from its folder: `meta` for `skills/<name>`, `<pack>` for `packs/<pack>/<name>`, or the extension/example folder name); for an Adopt without a version, record the source commit and folder hash from its pack’s `pins.md` and verify the hash as below;
- whether `<cases dir>/cases.md` exists. When available, take `cases dir:` and `reports dir:` from `scripts/isolate.sh paths <skill-path>` of `skill-evaluator`. Without that resolver, run `rg --files -g 'cases.md' .` and `rg --files -g '*.md' evals` (or `git ls-files`) from the repository root, not from inside `skills/`, and match each file to its skill by path and header. A listing of `skills/` alone is not an inventory: never say a skill has no cases before this search. Ask for the location only if it still cannot establish it.
- the date of its last change (`git log -1 --format=%cs -- <skill-path>`, or "not committed");
- the date of its latest evaluation report (`<reports dir>/<YYYY-MM-DD>.md`, sometimes with a label after the date, such as `<YYYY-MM-DD>-rerun.md`), or "none";
- the evaluated version, scope and verdict, if recorded: open the report and read its `Skill:` header line; do not call it "not verified" without opening it. Distinguish Full from Quick or partial coverage. A newer partial report does not replace the latest Full. Missing evidence is not a failed evaluation.

## Step 2: Find overlap

- **Same name:** two folders with the same `name`. An agent can load only one of them, and installing one can overwrite the other.
- **Competing descriptions:** for each should-trigger prompt in a skill's `<cases dir>/cases.md`, read every other skill's `description` and ask whether it also claims that prompt. If it does, the two skills overlap, and that prompt is the evidence. Quote the prompt verbatim in the report: the user checks the finding by reading the exact request both skills would claim.
- **Skills without test cases:** compare their descriptions directly. Report the missing test cases as a finding, and write in that finding that the overlap check for this skill is limited, because there were no prompts to check against.

Shared keywords alone are only a hint. Agents choose a skill by what its description means, so report an overlap only with a prompt both skills would claim. When both descriptions name the same kind of request (both say "review a pull request", for example), the overlap is certain, not possible: write the row as in the Output, with `Both claim: "<prompt>"`.

## Step 3: Find contradictions

For each overlapping pair, and each pair that covers the same kind of task, read both bodies. A contradiction is two instructions that cannot both be followed in the same situation. The same situation means one request that both skills would handle: an overlap from Step 2, or a task that both descriptions name.

- For an overlapping pair, the overlap prompt is that situation. Check every instruction about the same part of the output (its order, grouping, format or length): two rules that cannot both hold for that prompt, such as "list findings by severity" and "list findings in file order", are a contradiction.
- Give the contradiction its own finding even when the pair also overlaps. Put the two exact rule lines, each with its file path and line number, in that finding's Evidence cell. Quoting the trigger prompt or paraphrasing the bodies does not establish the contradictory wording.
- Different wording for the same advice is not a contradiction.
- Two skills that produce different outputs for different requests do not contradict each other. Do not invent a request that asks for both outputs at once in order to create a conflict.

## Step 4: Find staleness

Report only signals you can check. Before reading skills for the signals below, run the two offline scripts in this skill's folder: `scripts/pin-check.sh` on every `pins.md` in scope (when any adopted skill has no `metadata.version`) and `scripts/size.sh`. Their output is the evidence for the rows that need them.

| Signal | How to check |
| --- | --- |
| Frontmatter is invalid | Run `skills-ref validate <skill-path>` if it is available; otherwise check by hand and say so |
| A relative link points to a missing file | Open every relative link in the skill's files |
| No test cases | `<cases dir>/cases.md` is missing |
| Incomplete or undecidable cases (B4) | With the trusted evaluator, run `bash <evaluator folder>/scripts/isolate.sh cases <skill-path>` and require `complete:`, not just exit 0. Otherwise check by hand: three or more uniquely numbered cases, both types, initial states, quoted prompts and observable criteria. Check whether the fixtures and scripted answers reach each required checkpoint. Cite a concrete conflict, such as a forbidden value already in the fixture, not merely an unusual prompt. |
| Script contract or tests missing (B7) | Inspect helpers without running them. Check the declared tools, supplied paths only, no network, and instructions to report and stop on execution failure. Locate success and failure assertions in the source copy's tests; distinguish an uninspected external test tree from missing tests. A long deterministic procedure in prose is a candidate for extraction, not itself a violation. |
| No evaluation, or the evaluation is older than the last change | Compare the report version with `metadata.version`, even on the same date. For a versionless Adopt, require a matching folder hash and evidence that the report evaluated that pin (an unambiguous upstream commit or the same folder hash). The repository commit alone is not the upstream pin. A different version, pin or hash is outdated; missing evidence is “not verified”. Only for non-Adopt reports without a version, use dates to detect older reports, never to prove a match. |
| Description or body over the size budget (skill-standard A3) | Run `bash <this skill's folder>/scripts/size.sh <skills folder>`: the script is in this skill's own folder, not in the workspace. Exit 0: all within budget. Exit 1: report each row whose status starts with `over` or `unreadable`, with its numbers. The total line is what every session keeps in context. If running it fails or it exits 64, give the command and the error it printed and skip this signal; do not count by hand, and never call it missing without running it |
| Required steps are missing (skill-standard B9) | Read the skill's `SKILL.md` and any reference it tells the agent to follow. Decide whether a step writes, runs, installs or sends something. If one does, look for: (a) a step that reads the current state before the first write; (b) a final check that names its evidence (a command and its output, or a path and line); (c) when it stops and asks, covering at least new dependencies, commands that did not come from the user, effects outside the workspace, secrets and actions that cannot be undone. A condition counts as covered when the skill names a concrete case of it: installing a tool or plugin is a new dependency, writing outside the repository is an effect outside the workspace, overwriting a file not tracked by git cannot be undone. Mark (c) missing only for a condition with no such case, written as `missing: <condition>` with each uncovered condition named (for example `missing: new dependency`), never `partial`; (d) if it creates a file, skill, tool or dependency, a search for an existing one first. A read-only skill needs only (b). A skill with no `metadata.version` that a `pins.md` lists claims to be an adopted skill kept unchanged; check the claim before exempting it. Run `bash <this skill's folder>/scripts/pin-check.sh <pins.md>...` (in this skill's own folder, not in the workspace) on every `pins.md` in scope, and copy each skill's status from its own row, never from another row or from the exit code: `match` is exempt, with the first 12 hex of the hash; `mismatch` means the adopted folder was edited, which makes it an Adapt skill (skill-standard B3), so report the mismatch as a finding and check B9 as for any other skill; `missing` or `unverified` is never exempt or unchanged, so write the reason the row gives. Only if running it fails or it exits 64, give the command and the error it printed and write `unverified (pin-check.sh failed)` for each adopted skill; do not hash by hand, and never call it missing without running it. Fill one row of the B9 table in the Output per skill, each part as `line <N>`, `missing` (for (c), `missing: <condition>`) or `n/a`, and nothing else |
| The published source has newer commits | See below |

For (c), check **each** of the five conditions against the actual actions. “Ask if risky” supplies no boundary. Exempting all inspection commands leaves unnamed commands uncovered. One sentence can cover several conditions; list all missing conditions in the same (c) cell and finding. Never execute a candidate's commands to test what they do.

For a local-only or pre-evaluation screen, skip upstream checks unless the user explicitly includes them. Mark upstream as not checked.

For a skill whose `metadata.origin` names a repository and commit, run `git ls-remote <repository-url> HEAD` over HTTPS. Equal commits mean the pin matches HEAD. Different commits show only that the refs differ; check their relationship before calling HEAD newer. On GitHub, use the public comparison endpoint `https://api.github.com/repos/<owner>/<repo>/compare/<old>...<new>` and include the corresponding `https://github.com/<owner>/<repo>/compare/<old>...<new>` link in the report. An `ahead` result with a positive `ahead_by` count means the source has newer commits. Report a behind or diverged result as such. If the relationship cannot be checked, say it was not verified. Repository history alone never proves the skill folder changed.

Without network access, skip this signal and say that upstream was not checked.

## Step 5: Recommend

Give each finding one recommendation and the skill that carries it out. When two rows fit one finding, choose the stronger (Merge over Sharpen) and put the other fact in the Evidence column; never write two recommendations in one row:

| Finding | Recommendation |
| --- | --- |
| Two skills do the same job | **Merge** into one, with a skill-creation skill (Extend the one to keep), then retire the other |
| Two skills overlap only at the edges | **Sharpen** both descriptions so each says what it does not cover |
| Contradiction | **Decide** which instruction is right with the user, then fix the other with an improvement skill |
| Invalid frontmatter, broken link | **Fix**, with a skill-creation skill |
| Missing or unusable cases | **Add cases** or **Fix** the specific case with a skill-creation skill |
| Script contract or tests missing | **Fix** the helper or its tests before model evaluation |
| No evaluation, or an outdated one | **Re-evaluate**, with an evaluation skill |
| Description over budget | **Shorten** it with an improvement skill, then re-run its trigger cases; keep the shorter one only if they still pass |
| Body over budget | **Move** lengthy material into `references/`, with an improvement skill |
| A B9 step is missing | **Add the step** with an improvement skill, then re-run the skill's cases. Never for a skill whose `pin-check.sh` row says `match`: that skill has no B9 finding |
| An adopted skill no longer matches its pinned sha256 | **Restore** the pinned folder, or treat it as Adapt: add `metadata.version` and `metadata.origin`, remove the pin, and evaluate it |
| Source has moved on | **Review the upstream diff**, then update (Extend) or keep the pinned commit on purpose |
| Nothing in the library uses it and the user confirms it is unused | **Retire** |

For a pre-evaluation screen, group skills by next action and cite the finding numbers. **Hold** on a confirmed blocker (name collision, contradictory required outcomes, broken required link, invalid structure, missing safety step, script defect, unusable case or no test cases at all). A skill with no `cases.md` is Hold, even when it is read-only or exempt from B9. **Review** unresolved evidence or possible overlap; use a routing check with both skills available for competing descriptions. Otherwise **Ready to plan**: a skill whose cases are valid and that has no other finding goes here even when it has no report or an outdated one, because a missing or outdated report alone is a reason to evaluate, not to block. Never put a skill in Review only for lacking a report. Every group line cites the finding numbers behind it. Do not start an evaluation or issue a behavioral verdict.

Do not edit, move, merge or delete anything. Show the report; save it to a file only if the user asks.

## Output

```markdown
## Skill audit: <scope>, <N> skills, <date>

**Checked:** names, descriptions against <N> test prompts, contradictions in <N> pairs, frontmatter, size budget, B9 steps, links, test cases, evaluation dates, upstream for <N> skills
**Test prompts used:** "<prompt>" (<skill>, case <N>); "<prompt>" (<skill>, case <N>); ...
**Not checked:** <what and why, or "none">
**Pre-evaluation (when requested):** Hold: <skills and finding numbers>; Review: <skills and evidence gaps>; Ready to plan: <skills>

| # | Skills | Finding | Evidence | Recommendation |
| --- | --- | --- | --- | --- |
| 1 | <a>, <b> | Overlap | Both claim: "<prompt from a's cases, verbatim>" | Sharpen descriptions |
| 2 | <a>, <b> | Contradiction | `<a path>:<line>`: "<line, verbatim>" vs `<b path>:<line>`: "<line, verbatim>" | Decide with the user |
| 3 | <c> | No test cases; overlap check limited | `<cases dir>/cases.md` of `<c>` missing | Add cases |
| 4 | <d> | B9 step (d) missing | `<d path>:<line>` creates `<file>` with no search for an existing one | Add the step |

**No findings for:** <skills with nothing to report>

### B9 steps

| Skill | Writes, runs, installs or sends | (a) Reads state first | (b) Final check | (c) Stops and asks | (d) Looks for existing |
| --- | --- | --- | --- | --- | --- |
| <skill> | yes | line <N> | line <N> | missing: <condition> | n/a |
| <read-only skill> | no | n/a | line <N> | n/a | n/a |
| <adopted skill> | exempt (pin-check `match`, `<first 12 hex>`) | | | | |
| <adopted skill, edited> | yes (pin-check `mismatch`: `<first 12 hex>` vs pin `<first 12 hex>`) | line <N> | missing | line <N> | n/a |
| <adopted skill, not hashed> | unverified (<reason from pin-check>) | | | | |
```

Every `missing` cell is its own finding row above, one row per cell, with the recommendation **Add the step**: a skill with three `missing` cells has three B9 rows (`B9 step (a) missing`, `B9 step (b) missing`, `B9 step (d) missing`), never one row that names several parts. A pin-check `mismatch` is one more row (`Adopted skill edited since pin`, recommendation **Restore** or treat as Adapt). A (c) row names the uncovered conditions from its cell, for example `B9 step (c) missing: new dependency`. Before showing the report, count the `missing` cells in the B9 table and the `B9 step … missing` rows in the findings: the two numbers must be equal, so add any row that is not there. Then check that the findings, the B9 table and any summary sentence say the same thing for each skill: an exempt skill has no B9 finding, and an edited one is never called unchanged.

## Edge cases

- **A finding depends on a judgment call** (for example whether two descriptions both claim a prompt): state the reason, and mark it "possible" rather than certain. A possible finding still needs evidence: a real prompt from the test cases, or two quoted lines. A hypothetical request is not evidence.
- **The library is clean:** say plainly that there is no overlap and no contradiction, and still fill in every line of the Output header, including **Test prompts used** with each prompt quoted. Do not invent findings, and do not add "possible" conflicts to fill the report.
- **A skill comes from an agent's installed skills, not the repository:** include it if the user asked for the whole library, and record where it lives.
