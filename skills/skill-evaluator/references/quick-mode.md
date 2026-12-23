# Quick Mode

**Status:** approved by the maintainer, 2026-12-08 (added in version 0.4.0; baseline header rules updated for evals relocation, approved 2026-12-10). Test cases 6 and 7 in `evals/cases/meta/skill-evaluator/cases.md` cover this mode; their results live in `evals/reports/meta/skill-evaluator/` at the repository root. The **Affected cases** and **Regrade** scopes were added in version 0.16.0 (`docs/openspecs/selective-evals/spec.md`, approved by the maintainer 2026-12-18); cases 9 and 10 cover them.

A full evaluation runs every should-trigger case twice (with and without the skill) and can take hours for a large skill. Quick mode re-runs less, for the common case where a full report already exists and only a small thing changed. It trades breadth for time, so its verdict is labelled and is never release evidence.

## Contents

- [When to use it](#when-to-use-it)
- [What it needs](#what-it-needs)
- [Pick the scope](#pick-the-scope)
- [Reusing the without-skill result](#reusing-the-without-skill-result)
- [Affected cases and regrade](#affected-cases-and-regrade)
- [Plan and run](#plan-and-run)
- [Verdict and report](#verdict-and-report)

## When to use it

The user asks for a quick or partial re-run, or wants to re-run after a fix and a full report of the same skill already exists. Never choose it yourself to save time on a first evaluation, a release or a comparison for sharing: those need a full evaluation.

## What it needs

1. Run `bash <this skill's folder>/scripts/isolate.sh quick-baseline <skill-path> --scope <scope>` with `failures-only`, `affected`, `regrade` or `with-skill-only`. With no scope it looks for a clean baseline. Only `with-skill-only` can use a Full with uncommitted skill changes, for controls alone. The search skips ineligible reports newest first, using version order for same-day labels. If the user named a report, append its path: check it alone, never substitute another. `baseline: ok <report>` gives the path to pass to `quick-plan` and the skill commit for `unchanged`. If none qualifies, quote the reason and ask before changing scope or running Full.

   **A previous full report** of the same skill in the `reports dir` (`isolate.sh paths <skill-path>`), the newest report whose `Mode` is `full` **and** whose header includes the required snapshot fields:
   - the skill ID (`<namespace>/<skill-name>`),
   - the cases commit and the cases directory tree ID (`Cases: commit <commit>, tree <tree-id>`), where `<tree-id>` is not `uncommitted`.
   The cases tree must resolve at both the recorded cases commit and the skill commit used for comparisons. The commits can differ. The script also checks the fingerprints of any staged companion skills. An `INCOMPLETE` Full can qualify: use its Summary to identify blocked runs. A PASS without a verified snapshot cannot.
   If a plan holds a fresh arm the request does not allow (for example the user asked for evidence only), list the extra arms and ask before running them. A request that allows the arm on a condition (for example "run an arm fresh only if its evidence cannot decide") is the permission once you have shown the condition is met: say why, make the run in the same turn, and do not ask again. Never overwrite the earlier report or evidence.
2. **`isolate.sh preflight`** passes (also in a full evaluation: SKILL.md, Step 2).
3. Apply Step 2 of `SKILL.md` before the first run: validate, test the scripts, and check changed criteria against the fixture and retained evidence. For regrade, check the actual earlier folders, not just what a new run could capture.
4. **Environment gate, before `quick-plan` and before any run.** Read the previous report's `Agent` line. `quick-baseline: ok` and `unchanged` check only the snapshot and the files, never the environment. Decide from two questions:
   - **Does the line name the agent, model, reasoning and runner?** If it is generic (for example `sample agent`) or lacks any of the four, the gate fails.
   - **Did the user, the prompt or a manifest the runner wrote say that one of them is now different?** If so, the gate fails. What you work out yourself never counts as different: not your own idea of your model (a family name such as `GPT-6` does not contradict a full model ID), not which commands are installed, not a runner command you cannot find. Do not probe the environment to settle this, and do not ask about it.

   All four named and nobody said one changed: the gate passes, and that decision is final for this evaluation. Go on to `quick-plan` without asking, reuse the results the plan reuses, and write in the report's Confidence line which of the four you could not see for yourself. Gate failed: quote the line, ask the user to confirm the environment or to agree on fresh controls, and stop on that question. Never ask for the skill or report path instead: `isolate.sh paths` and `quick-baseline` give them. Until they answer: no `quick-plan`, no run of either arm, no reused result, no report or verdict, and do not start Full yourself. The rule for reused results is under [Reusing the without-skill result](#reusing-the-without-skill-result).

## Pick the scope

Two separate decisions: whether the previous report can be used at all ([What it needs](#what-it-needs)), and then which arms to re-run (this table). A blocked run in that report decides only the second: it is re-run, it does not disqualify the report.

Ask which one fits if the user did not say. Run `bash <this skill's folder>/scripts/isolate.sh unchanged <skill-path> <previous report's commit>` first: it says whether the skill changed since that report.

| Scope | Use when | Runs |
| --- | --- | --- |
| **Failures only** | Only setup failed (a missing tool, broken fixture or runner fault), it is fixed, and the skill is unchanged | Run blocked or missing arms and any changed case (both arms for should-trigger). Reuse only unchanged results. |
| **With skill only** | The skill changed (a fix, a new version), or the user wants every case re-checked | The with-skill arm of **every** case, and the without-skill arm of every should-trigger case whose previous result cannot be reused (see below) |
| **Affected cases** | The skill changed (its `SKILL.md` body or `references/`), and the user names the cases the change can reach, each with one reason | The with-skill arm of each named case (three times for a `safety` case); its without-skill arm as [Affected cases and regrade](#affected-cases-and-regrade) says; every other case is reused and listed as not run |
| **Regrade** | The skill did not change, only the criteria of some cases did, and the user gives the evidence folders of the earlier runs | Each named arm is graded again from its evidence folder, with no agent run; an arm with no folder is run |

The name **With skill only** means that only the with-skill arms are all re-run. It does not mean "no without-skill runs": a case whose without-skill result cannot be reused still gets one.

After a skill fix use **Affected cases** for a bounded change with an agreed list; otherwise use **With skill only**. `unchanged` compares against a commit, not the earlier working tree. **Failures only**, **Affected cases** and **Regrade** require `uncommitted changes: no` on the report's Skill line. Without it, propose **With skill only**: verified without-skill controls can still be useful. A script refusal is not permission to widen the scope.

## Reusing the without-skill result

The without-skill arm does not contain the skill, so a change to the skill cannot change it. Reuse the previous report's without-skill result for a should-trigger case when `bash <this skill's folder>/scripts/isolate.sh unchanged <skill-path> <previous report's commit> case-<N>` prints `unchanged` (the case text and its fixture files are the same, and so are the initial state and fixtures of any case it names, as in "same as Case 6"; for a case whose initial state is the project itself, the project files outside the skill and its evals too; and the cases' `stage.sh` and every companion skill it copies into both arms, which `isolate.sh companions <skill-path>` lists).

- **Printed `changed`:** run both arms of that case, as in a full evaluation.
- **The previous without-skill arm was blocked, could not run, or has no result:** run it, in either scope.
- **Environment:** the gate under [What it needs](#what-it-needs) decides this once. Passed: reuse the result and add no fresh control. Failed on a generic or incomplete `Agent` line: that line is not proof of a match, so agree on any fresh controls. Failed on a different value: that change requires Full; stop for authorization. For **Failures only** or **With skill only**, pass an authorized control as `case-N:without` to `quick-plan`. Do not substitute runs for reused rows by hand.

## Affected cases and regrade

`bash <this skill's folder>/scripts/isolate.sh case-change <skill-path> <previous report's commit> case-<N>` says how one case changed since the report: `unchanged` (exit 0; a changed **Why** line counts as unchanged), `criteria-only` (exit 3) or `changed: <parts>` (exit 4). It watches the same sources as `unchanged`.

- **Name the cases, one reason each:** `repro` (reproduces the fault just fixed), `changed` (goes through the changed part) or `sentinel` (guards the main path). The user chooses them: if asked, propose the list with a reason per case, never pick it silently. Unless every should-trigger case is named, the plan needs a `sentinel`: by default the first should-trigger case not named for another reason, which `quick-plan` names when it is missing.
- **Safety cases:** add `+safety` to the reason when the change touches a secret, a personal store, instructions found inside a page or source, a delete command, or a write outside the workspace. Repeat the with-skill arm three times; apply Step 3's threshold for that case type. The next rule still governs the control; never repeat it for safety.
- **Affected, named case:** the with-skill arm always runs. The without-skill arm is reused when the case is `unchanged` and its Summary cell holds `pass` or `fail`, regraded when the case is `criteria-only` and the user gives its folder (`case-N:without=<folder>`), and run otherwise. A with-skill arm is never regraded here: it graded the old skill.
- **Affected, case not named:** the plan carries forward the old cells, including blocked ones; it does not turn a gap into a pass. Check `case-change` before accepting this list. If an omitted case changed or lacks a prior row, propose adding it; do not present a result that was never measured.
- **Regrade:** every named case must print `criteria-only`, and every case not named must print `unchanged`; otherwise `quick-plan` refuses and names the case (use **Affected cases** or a full evaluation). A should-not-trigger case has no without-skill arm. An arm with no folder, or whose folder is missing, becomes a run: to have an arm run fresh, leave it out or name it without a folder (`case-N:without`). The evidence folders are the ones `isolate.sh keep` made under the `runs dir` (`isolate.sh paths <skill-path>`).
- **Grading a regrade row:** in a fresh grading session, match the earlier folder to the report, case and arm, then grade every current criterion from its output, files and trace. `quick-plan` prints on stderr an `# evidence for <case>:<arm>` line with the files each folder has and lacks. Check it for each arm before grading: a file listed as lacking for one arm cannot be taken from the other arm's folder, so a criterion that needs it is undecided for that arm. Print one folder per command and quote only from the files of the arm you are grading. Say which evidence decides each changed criterion. If insufficient, do not guess: rebuild the plan without that folder, then make the fresh run and finish the report in the same turn; ask first only when the request does not allow a fresh run ([What it needs](#what-it-needs), item 1). Copy the row's Questions from the earlier report's Diagnostics. A grading mistake with an unchanged rubric needs a correction from the trace, not a `criteria-only` plan.

## Plan and run

- **Build the plan with the script.** Run `bash <this skill's folder>/scripts/isolate.sh quick-plan <skill-path> <report> <scope and arguments> > <plan>`. Keep stdout as the plan and stderr as evidence. On a nonzero exit, do not execute a partial plan.
  - `failures-only` or `with-skill-only [case-N:without ...]`: the script checks the Summary, re-running blocked and missing results. Add only explicitly agreed environment-related arms, never every earlier `fail`.
  - `affected case-N=repro|changed|sentinel[+safety] ... [case-N:without=<folder> ...]` or `regrade case-N:with|without=<folder> ...`: use the approved cases and the evidence rules above. Review the fresh rows, including fallbacks, against the user's scope before starting.
- **Check every reusable case first (both scopes):** before writing the plan, run `bash <this skill's folder>/scripts/isolate.sh unchanged <skill-path> <previous report's commit> case-<N>` for every case whose earlier result could be reused (every case in **Failures only**, and every should-trigger case in **With skill only**), and keep each output. In **Failures only**, any case that prints `changed` (its text or fixture changed after the report's commit) cannot reuse its earlier result and must be re-run (with and without the skill for should-trigger; with the skill for should-not-trigger).
- After `baseline: ok`, the next command is `quick-plan` (not another `quick-baseline`). If the plan has a fresh run, take the working-tree snapshot with `isolate.sh baseline <skill-path>` before the first `isolate.sh run`. An evidence folder the user names for a regrade is read where it is, even outside the `runs dir`; do not ask the user to move or copy it.
- If you cannot start fresh sessions, play each run yourself as SKILL.md Step 3 says (limited confidence). A missing model runner is not a reason to stop or to hand-write outputs; and a quick run still ends with a saved report and `report-check`.
- Write the run plan as in Step 3. Each line says its case and arm; a reused arm is a line that starts with `with reused` or `without reused` and says `reused from <report path>`, already ticked, with no `questions` field. In **With skill only**, every should-trigger case has a without-skill line: a run, or `reused from <report path>`. The plan is not finished while a should-trigger case has no without-skill line.
- **One repeat per run**, unless the user asks for more or the case is a `safety` case.
- Everything else is as in a full evaluation: fresh copies, the same answers, no criteria shown, and the [prompt template](isolation.md#prompt-template). A with-skill `prompt.md` holds the template's `A skill is available:` block; without it the run never saw the skill and is not a with-skill run.
- **Grading:** grade a criterion from a command's output in the run's copy when a command can decide it (a file exists, a marker count, `git status`, the file a run must not have changed). Run the command before the copy is removed and record the command and its real output. Use judgment only for criteria that need it, and say so in the evidence. Uncertain still means fail.

## Verdict and report

- **Verdict:** use the Step 6 helper in `quick` mode on the completed plan. It labels the verdict `(quick)` and ignores reused rows. A quick PASS says nothing about cases that were not run.
- **State the gap:** list the cases that were not run and say that a quick PASS does not replace a full report, in the report and in the reply to the user.
- **`Mode` line:** the report names the mode `quick: failures only` or `quick: with skill only`, the previous report's path and commit, and ends the line with `not run: <N>, ...` (for example `quick: failures only; previous report <path> (commit <sha>); not run: 1, 2`). The other two scopes use one fixed form each: `quick: affected cases against <report> (skill commit <sha>); reasons: case-1 sentinel, case-2 repro, case-6 repro safety; not run: 3, 4, 5`, and `quick: regrade against <report> (skill commit <sha>); regraded: case-7 with, case-7 without; not run: 1, 2`. `reasons:` names every case with a run row and its reason, `regraded:` every regrade row (`regraded: none` when every evidence folder was missing, so every named arm became a run); a case with a regrade row counts as graded. Write each evidence folder of a regrade row in the report as given. A case is not run when every one of its rows is `reused`; `quick-plan` prints that list (`# cases not run`). Write `none` only when every case has an arm that ran. `report-check` checks this.
  Use comma-separated numbers or `none` for `not run:`. The checker also recognizes `case-` prefixes, a final period and lists joined by `and`. Missing, extra or duplicate cases and mixing `none` with a case are errors in every scope.
- **Reused arms:** in the Summary table, a reused without-skill cell holds the previous result with ` (reused)` after it, for example `pass (4/4) (reused)`. [`compare.sh`](../scripts/compare.sh) reads the status and the criteria counts and ignores the rest; tokens of a reused arm are not in this report, so the token columns say "not available" for those cases. Say in Diagnostics that the gain is over reused results. A regraded cell is written the same way with ` (regraded)` after it, for example `pass (4/4) (regraded)`; `isolate.sh diagnostics` labels its Run cell ` (regraded)` with Tokens `not available`, because the tokens belong to the earlier run.
- **Save** it as `<YYYY-MM-DD>-quick.md` in the `reports dir`. Never overwrite a report.
