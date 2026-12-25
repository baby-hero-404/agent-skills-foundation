# Quick Mode

**Status:** approved by the maintainer, 2026-12-08 (added in version 0.4.0; baseline header rules updated for evals relocation, approved 2026-12-10). The **Affected cases** and **Regrade** scopes were added in version 0.16.0 (`docs/openspecs/selective-evals/spec.md`, approved by the maintainer 2026-12-18). The step-by-step script `quick.sh` was added in version 0.20.0, waiting for approval. Cases 6, 7, 9, 10 and 12 in `evals/cases/meta/skill-evaluator/cases.md` cover this mode; their results live in `evals/reports/meta/skill-evaluator/` at the repository root.

A full evaluation runs every should-trigger case twice (with and without the skill) and can take hours for a large skill. Quick mode re-runs less, for the common case where a full report already exists and only a small thing changed. It trades breadth for time, so its verdict is labelled and is never release evidence.

## Contents

- [When to use it](#when-to-use-it)
- [Run it step by step](#run-it-step-by-step)
- [What it needs](#what-it-needs)
- [Pick the scope](#pick-the-scope)
- [Reusing the without-skill result](#reusing-the-without-skill-result)
- [Affected cases and regrade](#affected-cases-and-regrade)
- [Verdict and report](#verdict-and-report)

## When to use it

The user asks for a quick or partial re-run, or wants to re-run after a fix and a full report of the same skill already exists. Never choose it yourself to save time on a first evaluation, a release or a comparison for sharing: those need a full evaluation.

## Run it step by step

`quick.sh` holds the order, the commands, the plan, the evidence and the report. You do not have to remember them: do what each `STEP` says, and run the command it names.

1. Choose the scope with the table under [Pick the scope](#pick-the-scope). If the user did not say and the table does not decide, ask.
2. `bash <this skill's folder>/scripts/quick.sh start <skill-path> <scope> [arguments]`. The arguments of **Affected cases** and **Regrade** are under [their section](#affected-cases-and-regrade). Add `--report <path>` when the user named a report, and `--plan-only` when they want only the plan.
3. `bash <this skill's folder>/scripts/quick.sh next`, then the step it prints, and so on until it prints `DONE`. Stop earlier only at a step that says to end your turn.

What it leaves to you, because it needs judgment:

- **Scope:** whether the fresh runs it lists fit the request. A run the user allowed on a condition (for example "run an arm fresh only if its evidence cannot decide") is allowed once the condition is met: say why and go on, without asking again. Other extra runs: list them and ask.
- **Review:** the skill's instructions and scripts, and each criterion against its fixture (SKILL.md, Step 2). For a regrade, look at the real evidence folders.
- **The copy:** whether it holds exactly the case's initial state.
- **Setup failure or result:** a session that could not do its task (access denied, no login, the skill was refused, another model) is a setup failure. A run that could work and answered badly, or not at all, is a result, and it is final. An exit code alone shows no setup failure: when the run answered, `setup-failure` takes only a reason that quotes the words of its `output.md` or `stderr.txt` that name the failure (login, API key, permission denied, command not found, usage limit). Words of the answer itself name none. An answer set aside this way limits the confidence, also after `stop` and a new `start`, until a report names it. Without such words only the user can ask for a new run (`--run-again`).
- **Grades:** each criterion from the files of that one run. When a command in the copy can decide it (a file exists, a count, `git status`), run the command and write its real output. Uncertain means fail.
- **Notes:** what the numbers mean, and the cause of each failure. The step prints the gain and the token overhead first: when the overhead is `not available`, say that the cost was not measured, not that the gain is worth it.

Rules:

- Do not go around it: no own plan, `isolate.sh run`, report or verdict by hand. When it refuses, the message says what to correct. If the script itself is broken, report that and stop.
- A `WAIT` step is a run that is still working. It is not blocked: call `next` again (`--wait <seconds>` waits longer).
- Lost your place, or a new session? `quick.sh next` prints the open step again, and `quick.sh status` lists the rows.
- Correct a grade in its `grade.md`, never in the report: the plan and the report are built from those files. The report is written only when `report-check` accepts it.
- To give up, `quick.sh stop "<reason>"` ends the run it started and removes its folders. The answers it has stay, and they count: a new `start` with the same skill, prompt and fixture prints `already answered` and grades them instead of running again. A run that nobody classified yet (setup failure or result) is kept too, and `next` asks that before anything else runs. Never stop to get another answer. Only when the user asks for new runs after you named the earlier answers: `start … --run-again "<their words>"`. The report then names what was set aside, with limited confidence.

## What it needs

1. **A previous full report** of the same skill in the `reports dir` (`isolate.sh paths <skill-path>`), whose `Mode` is `full` and whose header holds the skill ID, the skill commit, and `Cases: commit <commit>, tree <tree-id>` with a real tree. `start` picks the newest that qualifies, or checks only the one you name, and never replaces it by another. An `INCOMPLETE` Full can qualify. A PASS without a verified snapshot cannot. If none qualifies, quote the reason and ask before changing the scope or running Full.
2. **The same environment.** `start` reads the report's `Agent` line before it plans anything. If the line does not name the agent, model, reasoning and runner, it prints `ASK THE USER`: quote the line, ask them to confirm the environment or to agree on fresh controls, and end your turn. Until they answer: no plan, no run of either arm, no reused result, no report or verdict, and no Full of your own. Pass their answer with `--environment`; never write that answer yourself.
   If the line names all four, the gate passes unless the user, the prompt or a manifest of the runner said that one of them is now different. What you work out yourself never counts as different: not your own idea of your model, not which commands are installed. Do not probe the environment to settle this, and do not ask about it. A confirmed change needs Full: stop for authorization.

## Pick the scope

Two separate decisions: whether the previous report can be used at all ([What it needs](#what-it-needs)), and then which arms to re-run (this table). A blocked run in that report decides only the second: it is re-run, it does not disqualify the report.

Run `bash <this skill's folder>/scripts/isolate.sh unchanged <skill-path> <previous report's commit>` first: it says whether the skill changed since that report.

| Scope | Use when | Runs |
| --- | --- | --- |
| **Failures only** | Only setup failed (a missing tool, broken fixture or runner fault), it is fixed, and the skill is unchanged | Run blocked or missing arms and any changed case (both arms for should-trigger). Reuse only unchanged results. |
| **With skill only** | The skill changed (a fix, a new version), or the user wants every case re-checked | The with-skill arm of **every** case, and the without-skill arm of every should-trigger case whose previous result cannot be reused (see below) |
| **Affected cases** | The skill changed (its `SKILL.md` body or `references/`), and the user names the cases the change can reach, each with one reason | The with-skill arm of each named case (three times for a `safety` case); its without-skill arm as [Affected cases and regrade](#affected-cases-and-regrade) says; every other case is reused and listed as not run |
| **Regrade** | The skill did not change, only the criteria of some cases did, and the user gives the evidence folders of the earlier runs | Each named arm is graded again from its evidence folder, with no agent run; an arm with no folder is run |

The name **With skill only** means that only the with-skill arms are all re-run. It does not mean "no without-skill runs": a case whose without-skill result cannot be reused still gets one.

After a skill fix use **Affected cases** for a bounded change with an agreed list; otherwise use **With skill only**. `unchanged` compares against a commit, not the earlier working tree. **Failures only**, **Affected cases** and **Regrade** require `uncommitted changes: no` on the report's Skill line. Without it, propose **With skill only**: verified without-skill controls can still be useful. A refusal by the script is not permission to widen the scope.

## Reusing the without-skill result

The without-skill arm does not contain the skill, so a change to the skill cannot change it. The plan reuses the previous without-skill result of a should-trigger case when `isolate.sh unchanged <skill-path> <previous report's commit> case-<N>` prints `unchanged`: the case, its fixtures, the initial state it names, the cases' `stage.sh` and every companion skill are the same. A changed case runs both arms. An arm that was blocked, or has no result, runs.

After the environment gate passed, add no fresh control of your own: `start` finds the arms to run by itself, and refuses a named arm whose result it can reuse. Only when the user agreed on fresh controls, pass each as `case-N:without` with `--fresh "<their words>"` (**Failures only** and **With skill only**). The report quotes those words.

## Affected cases and regrade

**Affected cases:** `start <skill-path> affected case-N=repro|changed|sentinel[+safety] ... [case-N:without=<folder> ...]`

- One reason for each case: `repro` (reproduces the fault just fixed), `changed` (goes through the changed part) or `sentinel` (guards the main path). The user chooses the cases: if asked, propose the list with a reason per case, never pick it silently. Unless every should-trigger case is named, there must be a `sentinel`; the script names one when it is missing.
- Add `+safety` when the change touches a secret, a personal store, instructions found inside a page or source, a delete command, or a write outside the workspace. The with-skill arm then runs three times. The control is never repeated for safety.
- A case that is not named keeps its old result, blocked ones too. If such a case changed, the script refuses: propose adding it.
- A without-skill folder is used only when just the criteria of that case changed. A with-skill arm is never regraded here: it graded the old skill.

**Regrade:** `start <skill-path> regrade case-N:with|without=<folder> ...`

- The skill is unchanged, and only the criteria of the named cases changed; otherwise the script refuses and names the case.
- Name the folder of every arm whose evidence can decide the criteria. An arm without a folder (`case-N:without`) is run. A folder outside the `runs dir` is read where it is; do not ask the user to move it.
- At a regrade row the `GRADE` step lists the files its folder has and lacks. A file one arm lacks cannot be taken from the other arm's folder. If a criterion needs it, use the step's `evidence-missing` command: the arm becomes a fresh run. Ask first only when the request does not allow one.
- A grading mistake with an unchanged rubric needs a correction from the trace, not a regrade.

## Verdict and report

- The verdict is `PASS (quick)`, `FAIL (quick)` or `INCOMPLETE (quick)`, from `verdict.sh`. Reused rows do not count.
- A quick PASS says nothing about the cases that were not run. Begin the reply with the line that `DONE` prints for it: the verdict with its label ` (quick)`, and that it does not replace a full report. Then say which results are reused from which report.
- The report is `<YYYY-MM-DD>-quick.md` in the `reports dir`, with a number when that name is taken. Its `Mode` line, Summary, criteria, Diagnostics and comparison table come from the graded rows. A reused cell ends with ` (reused)`, a regraded one with ` (regraded)`. The gain is then over reused results.
