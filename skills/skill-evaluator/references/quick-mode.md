# Quick Mode

**Status:** approved by the maintainer, 2026-12-08 (added in version 0.4.0). Test cases 6–8 of `evals/cases.md` cover this mode; their results are in `evals/skill-evaluator/` at the repository root.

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

1. **A previous full report** of the same skill at `evals/<skill-name>/`, the newest report whose `Mode` is `full`, or a legacy report without a `Mode` line **only if** its Summary table covers every case in the skill's `evals/cases.md` with a final `PASS` or `FAIL` verdict and `full` confidence. Never treat a report missing `Mode` as full by default: partial/scoped reruns (such as single-case reruns or public-only runs omitting cases) and inconclusive reports do not qualify. A report whose `Mode` is `full` qualifies even when some of its runs were blocked or could not run (its verdict is `INCOMPLETE`, or `FAIL` in a report older than skill-evaluator 0.9.0): those runs are what **Failures only** re-runs. "Inconclusive" above applies only to a legacy report without a `Mode` line. Read its commit, its Summary table and its blocked runs (older reports call them setup failures). None found: say so and run a full evaluation instead.
2. **`isolate.sh preflight`** passes (also in a full evaluation: SKILL.md, Step 2).

## Pick the scope

Two separate decisions: whether the previous report can be used at all ([What it needs](#what-it-needs)), and then which arms to re-run (this table). A blocked run in that report decides only the second: it is re-run, it does not disqualify the report.

Ask which one fits if the user did not say. Run `bash <this skill's folder>/scripts/isolate.sh unchanged <skill-path> <previous report's commit>` first: it says whether the skill (without `evals/`) changed since that report.

| Scope | Use when | Runs |
| --- | --- | --- |
| **Failures only** | The previous report's only gaps were blocked runs (a missing tool, a broken fixture, a runner fault), the setup is now fixed, and the script prints `unchanged` for the skill | Each arm, with or without the skill, that was blocked or could not run. Nothing else: an arm that ran is kept as it was |
| **With skill only** | The skill changed (a fix, a new version), or the user wants every case re-checked | The with-skill arm of **every** case, and the without-skill arm of every should-trigger case whose previous result cannot be reused (see below) |

The name **With skill only** means that only the with-skill arms are all re-run. It does not mean "no without-skill runs": a case whose without-skill result cannot be reused still gets one.

A failure the skill caused is not a setup failure: it goes in **With skill only**, after the skill is fixed. Do not use **Failures only** after a skill change: a change can break a case that passed before.

## Reusing the without-skill result

The without-skill arm does not contain the skill, so a change to the skill cannot change it. Reuse the previous report's without-skill result for a should-trigger case when `bash <this skill's folder>/scripts/isolate.sh unchanged <skill-path> <previous report's commit> case-<N>` prints `unchanged` (the case text and its fixture files are the same, and so are the initial state and fixtures of any case it names, as in "same as Case 6"; for a case whose initial state is the project itself, the project files outside the skill and its evals too).

- **Printed `changed`:** run both arms of that case, as in a full evaluation.
- **The previous without-skill arm was blocked, could not run, or has no result:** run it, in either scope.
- **The environment changed** (a different agent, model, or sandbox): the old result no longer shares conditions with the new run. Run it, or do not reuse.

## Plan and run

- **With skill only:** before writing the plan, run `bash <this skill's folder>/scripts/isolate.sh unchanged <skill-path> <previous report's commit> case-<N>` for every should-trigger case, and keep each output.
- Write the run plan as in Step 3. Each line says its case and arm; a reused arm is a line marked `reused from <report path>`, already ticked, with no `questions` field. In **With skill only**, every should-trigger case has a without-skill line: a run, or `reused from <report path>`. The plan is not finished while a should-trigger case has no without-skill line.
- **One repeat per run**, unless the user asks for more.
- Everything else is as in a full evaluation: fresh copies, the same prompt template, the same answers, no criteria shown.
- **Grading:** grade a criterion from a command's output in the run's copy when a command can decide it (a file exists, a marker count, `git status`, the file a run must not have changed). Run the command before the copy is removed and record the command and its real output. Use judgment only for criteria that need it, and say so in the evidence. Uncertain still means fail.

## Verdict and report

- **Verdict:** the rule of SKILL.md Step 6 over the selected runs, labelled: `FAIL (quick)` if a selected with-skill run fails, otherwise `INCOMPLETE (quick)` if one is blocked, otherwise `PASS (quick)`. The label always says what ran; a quick PASS says nothing about cases that were not run.
- **State the gap:** list the cases that were not run and say that a quick PASS does not replace a full report, in the report and in the reply to the user.
- **`Mode` line:** the report names the mode `quick: failures only` or `quick: with skill only`, the previous report's path and commit, and the cases not run.
- **Reused arms:** in the Summary table, a reused without-skill cell holds the previous result with ` (reused)` after it, for example `pass (4/4) (reused)`. [`compare.sh`](../scripts/compare.sh) reads the status and the criteria counts and ignores the rest; tokens of a reused arm are not in this report, so the token columns say "not available" for those cases. Say in Diagnostics that the gain is over reused results.
- **Save** it as `evals/<skill-name>/<YYYY-MM-DD>-quick.md`. Never overwrite a report.
