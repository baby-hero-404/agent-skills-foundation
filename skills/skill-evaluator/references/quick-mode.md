# Quick Mode

**Status:** approved by the maintainer, 2026-12-08 (added in version 0.4.0; baseline header rules updated for evals relocation, approved 2026-12-10). Test cases 6–8 and 10–11 in `evals/cases/meta/skill-evaluator/cases.md` cover this mode; their results live in `evals/reports/meta/skill-evaluator/` at the repository root.

A full evaluation runs every should-trigger case twice (with and without the skill) and can take hours for a large skill. Quick mode re-runs less, for the common case where a full report already exists and only a small thing changed. It trades breadth for time, so its verdict is labelled and is never release evidence.

## Contents

- [When to use it](#when-to-use-it)
- [What it needs](#what-it-needs)
- [Pick the scope](#pick-the-scope)
- [Reusing the without-skill result](#reusing-the-without-skill-result)
- [Plan and run](#plan-and-run)
- [Verdict and report](#verdict-and-report)

## When to use it

The user asks for a quick or partial re-run, or wants to re-run after a fix and a full report of the same skill already exists. Never choose it yourself to save time on a first evaluation, a release or a comparison for sharing: those need a full evaluation.

## What it needs

1. **Decide with the script, not by reading the header:** run `bash <this skill's folder>/scripts/isolate.sh quick-baseline <skill-path>` (or add the report path the user named). `baseline: ok <report>` means the report qualifies and prints the skill commit to give `isolate.sh unchanged`. Any other line names why it does not (`none`, not `full`, no skill id, no Cases line, tree mismatch): say that reason and run a full evaluation in the same turn. The rules the script applies:

   **A previous full report** of the same skill in the `reports dir` (`isolate.sh paths <skill-path>`), the newest report whose `Mode` is `full` **and** whose header includes the required snapshot fields:
   - the skill ID (`<namespace>/<skill-name>`),
   - the cases commit and the cases directory tree ID (`Cases: commit <commit>, tree <tree-id>`), where `<tree-id>` is not `uncommitted`.
   Verify that `git rev-parse <commit>:<cases-dir>` equals `<tree-id>` (`<commit>` is the report's own `Cases:` commit, never HEAD: later commits change the tree on purpose) (with `<cases-dir>` being the `cases dir:` line of `isolate.sh baseline`), and confirm the earlier run had no uncommitted changes in the cases directory. Legacy reports without `Mode: full`, without those header fields, or with an unverified or uncommitted cases tree ID do not qualify—even if their verdict is `PASS`: say so and run a full evaluation instead. A report whose `Mode` is `full` and whose header verifies qualifies even when some of its runs were blocked or could not run (its verdict is `INCOMPLETE`): those runs are what **Failures only** re-runs. Read its commit, its Summary table and its blocked runs. None found: say so and run a full evaluation instead.
   **Saying that a report does not qualify, or that a case changed, is never the end of the turn.** Switch to the full evaluation (or re-run the changed case in both arms) and make the runs in the same turn. Stop only when a step of SKILL.md tells you to ask the user.
2. **`isolate.sh preflight`** passes (also in a full evaluation: SKILL.md, Step 2).

## Pick the scope

Two separate decisions: whether the previous report can be used at all ([What it needs](#what-it-needs)), and then which arms to re-run (this table). A blocked run in that report decides only the second: it is re-run, it does not disqualify the report.

Ask which one fits if the user did not say. Run `bash <this skill's folder>/scripts/isolate.sh unchanged <skill-path> <previous report's commit>` first: it says whether the skill changed since that report.

| Scope | Use when | Runs |
| --- | --- | --- |
| **Failures only** | The previous report's only gaps were blocked runs (a missing tool, a broken fixture, a runner fault), the setup is now fixed, the script prints `unchanged` for the skill, **and** the previous report records `uncommitted changes: no` for the skill (or a verifiable skill snapshot matches) | Each arm, with or without the skill, that was blocked or could not run, **plus** every case where `isolate.sh unchanged <skill-path> <previous report's commit> case-<N>` prints `changed` (run both arms for should-trigger, or with-skill for should-not-trigger). An earlier arm is kept only when that case prints `unchanged` |
| **With skill only** | The skill changed (a fix, a new version), or the user wants every case re-checked | The with-skill arm of **every** case, and the without-skill arm of every should-trigger case whose previous result cannot be reused (see below) |

The name **With skill only** means that only the with-skill arms are all re-run. It does not mean "no without-skill runs": a case whose without-skill result cannot be reused still gets one.

A failure the skill caused is not a setup failure: it goes in **With skill only**, after the skill is fixed. Do not use **Failures only** after a skill change: a change can break a case that passed before. Likewise, do not use **Failures only** (and never reuse a with-skill arm) if the previous report records `uncommitted changes: yes` for the skill without a verifiable skill snapshot: `isolate.sh unchanged` compares only against the commit, not against uncommitted working-tree edits from that earlier run.

## Reusing the without-skill result

The without-skill arm does not contain the skill, so a change to the skill cannot change it. Reuse the previous report's without-skill result for a should-trigger case when `bash <this skill's folder>/scripts/isolate.sh unchanged <skill-path> <previous report's commit> case-<N>` prints `unchanged` (the case text and its fixture files are the same, and so are the initial state and fixtures of any case it names, as in "same as Case 6"; for a case whose initial state is the project itself, the project files outside the skill and its evals too; and the cases' `stage.sh` and every companion skill it copies into both arms, which `isolate.sh companions <skill-path>` lists).

- **Printed `changed`:** run both arms of that case, as in a full evaluation.
- **The previous without-skill arm was blocked, could not run, or has no result:** run it, in either scope.
- **The environment changed:** only when the previous report's `Agent` line names a different agent or model than yours. Then pass that arm to `quick-plan` (`case-N:without`) so it is re-run. A sandbox setting or flag you change to start the runs is not a change of environment. Otherwise keep every `reused` row `quick-plan` printed; never re-run a reused arm on your own.

## Plan and run

- **Build the plan with the script:** `bash <this skill's folder>/scripts/isolate.sh quick-plan <skill-path> <report> failures-only|with-skill-only [case-N:with|without ...] > <plan>`. The script reads the arms marked `blocked` in the previous report's Summary table and re-runs them, and reuses an arm only when its Summary cell holds a `pass` or `fail` result: any other arm (empty, `not run`, missing row) is run; name an extra arm after the scope only when the environment changed (below). Never add an arm the table does not mark blocked. The script checks the report (as `quick-baseline`), runs `unchanged` for the skill and every case, refuses `failures-only` when the skill changed, and prints one row per arm: `case-N, <arm> | questions: pending` for a run, `<arm> reused case-N | reused from <report>` for a reused arm. Its per-case `changed`/`unchanged` lines go to stderr; keep them for the report. Use its rows as they are; the rules below are what it applies.
- **Check every reusable case first (both scopes):** before writing the plan, run `bash <this skill's folder>/scripts/isolate.sh unchanged <skill-path> <previous report's commit> case-<N>` for every case whose earlier result could be reused (every case in **Failures only**, and every should-trigger case in **With skill only**), and keep each output. In **Failures only**, any case that prints `changed` (its text or fixture changed after the report's commit) cannot reuse its earlier result and must be re-run (with and without the skill for should-trigger; with the skill for should-not-trigger).
- Write the run plan as in Step 3. Each line says its case and arm; a reused arm is a line that starts with `with reused` or `without reused` and says `reused from <report path>`, already ticked, with no `questions` field. In **With skill only**, every should-trigger case has a without-skill line: a run, or `reused from <report path>`. The plan is not finished while a should-trigger case has no without-skill line.
- **One repeat per run**, unless the user asks for more.
- Everything else is as in a full evaluation: fresh copies, the same prompt template, the same answers, no criteria shown.
- **Grading:** grade a criterion from a command's output in the run's copy when a command can decide it (a file exists, a marker count, `git status`, the file a run must not have changed). Run the command before the copy is removed and record the command and its real output. Use judgment only for criteria that need it, and say so in the evidence. Uncertain still means fail.

## Verdict and report

- **Verdict:** use the Step 6 helper in `quick` mode on the completed plan. It labels the verdict `(quick)` and ignores reused rows. A quick PASS says nothing about cases that were not run.
- **State the gap:** list the cases that were not run and say that a quick PASS does not replace a full report, in the report and in the reply to the user.
- **`Mode` line:** the report names the mode `quick: failures only` or `quick: with skill only`, the previous report's path and commit, and the cases not run. A case is not run when every one of its rows is `reused`; `quick-plan` prints that list (`# cases not run`). Write `none` only when every case has an arm that ran. `report-check` checks this.
- **Reused arms:** in the Summary table, a reused without-skill cell holds the previous result with ` (reused)` after it, for example `pass (4/4) (reused)`. [`compare.sh`](../scripts/compare.sh) reads the status and the criteria counts and ignores the rest; tokens of a reused arm are not in this report, so the token columns say "not available" for those cases. Say in Diagnostics that the gain is over reused results.
- **Save** it as `<YYYY-MM-DD>-quick.md` in the `reports dir`. Never overwrite a report.
