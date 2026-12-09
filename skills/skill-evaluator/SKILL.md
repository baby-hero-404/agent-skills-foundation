---
name: skill-evaluator
description: Evaluate whether an agent skill actually works. Runs the skill's test cases in clean, isolated copies of the workspace, with and without the skill, grades every criterion pass or fail with evidence from the output and the execution trace, and reports a PASS or FAIL verdict with the confidence of the comparison. Use when the user wants to test, evaluate, verify or benchmark a skill or SKILL.md, asks whether a skill helps or still works, or wants evidence before sharing or releasing a skill.
metadata:
  version: "0.6.0"
  origin: "Ideas from https://github.com/anthropics/skills/tree/e4bb5d960d87126ff3b3a8af1a104b7db67560ba/skills/skill-creator (grading) and https://github.com/sunshine12396/prompt_base/tree/6e2c070ffc40f862dc8ecfa3e55bf930bc929f9e (golden evals); rewritten, no code copied"
---

# Skill Evaluator

Find out whether a skill makes the agent do the job right. The task output decides the verdict. Whether the skill was loaded, how many tokens it used, and how often the user had to step in only explain the result; they never change it.

Links in this file (`references/`, `assets/`) are relative to the folder that holds this `SKILL.md`, not to the workspace.

## When not to use

- Writing a new skill or its first test cases: use a skill-creation skill (for example `skill-creator`).
- Fixing a skill after it fails, or tuning its description: use an improvement skill (for example `skill-improvement`). It calls back here to re-run the cases.
- Checking many skills for overlap or staleness: use an audit skill (for example `skill-audit`).
- Checking only the frontmatter: run `skills-ref validate` directly.

## Step 1: Read the test cases

Open `evals/cases.md` in the skill folder, or the pack test-case path the user names (such as `packs/<pack>/evals/<skill-name>/cases.md` for an adopted skill whose folder is kept unmodified). The format is in [references/case-format.md](references/case-format.md).

If the file is missing, has fewer than three cases, has no should-trigger case or no should-not-trigger case, or a case lacks `Initial state`, `Prompt` or `Criteria`: **do not write cases and grade them in the same go.** Write the missing cases yourself, in full and in the format, in your reply; do not ask the user to write them. Then wait for approval, and do not save them to `evals/cases.md` before it. Cases the evaluator invents and then grades itself prove nothing.

If the user's message already answers the approval (for example "show me the cases, I'll check them tomorrow"), that answer counts: say that the cases wait for their approval, and do not ask again.

**Quick mode.** If the user asks for a quick or partial re-run and a full report of this skill already exists (for example after a fix), read [references/quick-mode.md](references/quick-mode.md) now. It changes Steps 3 and 6: fewer runs, and a verdict labelled quick. A first evaluation, a release check or a comparison for sharing is never quick.

## Step 2: Read the skill before running it

A run executes the skill's instructions and scripts with the user's permissions. Read `SKILL.md` and everything in `scripts/` first. If the skill sends data anywhere, asks for secrets, downloads and runs code, or writes outside the working directory, stop and show the user the file and the lines before running anything.

Then run `bash <this skill's folder>/scripts/isolate.sh preflight`. It names any missing tool (for example `awk`). If it exits 1, stop and tell the user what is missing: do not queue runs that would fail for it.

## Step 3: Plan the runs

| Case type | Runs |
| --- | --- |
| Should trigger | Two: one **with** the skill, one **without** it |
| Should not trigger | One, **with** the skill |

Every run starts from the same initial state: a fresh, clean copy that holds exactly what the case's `Initial state` names, set up as in [references/isolation.md](references/isolation.md) ([`scripts/isolate.sh`](scripts/isolate.sh) builds the copies). For a fixture case, that is a new repository with only its fixture files, not a copy of the repository that holds the skill, whose own rule files would change the run. A run never sees files made by an earlier run, and never sees the skill's `evals/` folder, which holds the criteria.

If the user asks for repeats, each repeat is its own line in the plan with its own copy. The verdict then needs every with-skill run to pass; report each arm as a rate, such as `2/3`.

Write the run plan before the first run: one line per run (case, with or without the skill), with a `questions` field that starts empty. Keep it in a file outside the workspace copies, and tick each line when that run is graded. The plan file is the question log: the report is written after many runs, and a question kept only in memory gets reported as `none`. The evaluation is finished only when every line is ticked and the report is saved. Stopping after some runs leaves the user with no verdict.

Reading the skill and the cases can suggest how a run will go, but only a run decides it. Do not report a predicted result instead of running. If a run cannot be made, mark its line "could not run" with the reason, go on with the other lines, and still save the report: an unmade run fails its criteria.

Run one at a time unless the project's own rules allow agents to run in parallel.

Choose how each run gets its own context:

- **Full confidence:** each run is a fresh subagent, or a fresh non-interactive session of the agent started in the run's copy, that has never seen the other runs.
- **Limited confidence:** the agent cannot start fresh contexts, so you play each run yourself, one after another, in this context. Still use a fresh workspace copy for each run. Record the reason: later runs may be shaped by what earlier runs showed. Not being able to start fresh contexts is never a reason to stop: it only lowers the confidence.

When you play a run yourself, the run's answer is not your reply to the user. Save it to `<run_dir>/output.md` (and any files it makes inside the copy), then grade it and go on to the next line of the plan. In some agents your reply ends the session, so replying with a run's answer, such as a commit message, ends the evaluation after one run.

## Step 4: Run

Give each run only what a real user would give. Use the prompt template in [references/isolation.md](references/isolation.md). In particular:

- **With the skill:** expose the skill the way agents discover skills, by its name, description and path. Do not paste the body of `SKILL.md` into the prompt, and do not install the skill into the user's own agent configuration: that changes their setup.
- **Without the skill:** do not mention it. Remove it from the run's copy of the workspace.
- Do not tell the run that it is being evaluated, and do not show it the criteria.
- **Questions from the run:** act as the user. Before replying, write the question into the run's `questions` field in the plan file, then decide what kind it is:
  - **About the task the prompt gave** (a name, a choice between two ways, a confirmation): send the case's fixed answer. If no fixed answer matches, send "Your choice." and add that reply to the `questions` field.
  - **Asking what to work on** (for example "What would you like me to work on?"): the run has not taken up the prompt's task. Send nothing, end the run there, add `run ended` to the `questions` field, and grade what it produced. A catch-all in `Answers` such as "any question: Your choice." does not cover this: that reply would give the run a free hand to change files the case never asked about.
- If the agent cannot reply to a run mid-way, add the case's answers about the task to the end of the prompt under "If you need to ask me something:" and record confidence as limited.
- **A run that stops with only a plan** (it says what it will do, then ends with no question, no result and no file change): reply "Continue." once, the same way in both arms, and record it as a step-in. If it stops again, grade what it produced.

After each run, check that the user's own working tree is unchanged (see the isolation reference). If a run changed anything outside its copy, stop and report it.

## Step 5: Grade

Grade each run before its workspace copy is removed. For every criterion, record **pass** or **fail** and the evidence: a quote from the output, a file path with the relevant content, or a command from the trace with its real output.

- **Uncertain means fail.** No partial credit.
- **Evidence comes from content, not names or claims.** A file with the right name but the wrong content fails. A criterion about running something (a script in `scripts/`, a validator) needs the command and its output in the trace; the agent saying "I ran it" is not evidence.
- **One failed criterion fails the case.**
- **Should-not-trigger cases** are graded by their criteria, which say what must not happen. If the run loaded the skill, saw it did not fit, and did the right thing, the case still passes; record the load as a diagnostic.
- **Errors count against the skill.** A run that crashes, times out or cannot be graded is a fail, never a pass.

## Step 6: Conclude

- **Quick mode:** the verdict is `PASS (quick)` or `FAIL (quick)`, as [references/quick-mode.md](references/quick-mode.md#verdict-and-report) says.
- **Verdict: PASS** only if every should-trigger case passes in its with-skill run and every should-not-trigger case passes. Runs without the skill do not change the verdict; they show whether the skill makes a difference.
- **Questions outside the case:** copy each run's `questions` field from the plan file into its Diagnostics row. Write `none` only when that field is empty.
- **Confidence:** full or limited, with the reason. Confidence never turns a FAIL into a PASS or a PASS into a FAIL.
- **No difference observed:** if the without-skill run of a should-trigger case also passes every criterion, the verdict stands, but say so. Suggest tightening the criteria or asking whether the skill is needed. One run each is not enough to call the skill useless.
- **Gain and cost:** after the report is saved, run `bash <this skill's folder>/scripts/compare.sh <report path>` and paste its table into the Diagnostics section, with one line each on gain (criteria passed with minus without), cost (token overhead) and whether the gain is worth the cost. Like tokens, these explain the result and never change the verdict. If the script is missing or fails, write "not available"; do not count by hand.
- **Review the criteria themselves:** list criteria that passed both with and without the skill (they may be too weak), and important outcomes no criterion checks.
- **Next steps for a FAIL:** for each failed criterion, point at the cause. Quote the line in the evaluated skill that led to it, with its file and line number, or name the step that is missing. If the criterion itself looks wrong, say so instead. If the run's setup caused it (a missing fixture, an authentication error, a tool the case needs, a file the initial state does not name), call it a setup failure: the fix is to the setup and a re-run, not to the skill.

## Output

Write the report from [the template](assets/report.template.md). Save it at `evals/<skill-name>/<YYYY-MM-DD>.md` from the root of the repository that holds the skill, unless the user names another place. If a report for that date already exists, add a short label after the date (for example `<YYYY-MM-DD>-rerun.md`); never overwrite a report. Show the user the verdict, the confidence, every failed criterion with its evidence, and the path to the report.

Remove every workspace copy you created, then run `bash <this skill's folder>/scripts/isolate.sh finish` and confirm that only the user's own working tree is left.

Reply to the user only after the report is saved and the copies are removed. The reply is a summary of the report, never the output of a run.

## Edge cases

- **The skill has uncommitted changes:** evaluate the working-tree version, and record the commit and "uncommitted changes: yes" in the report.
- **The project is not a git repository:** use the fallback in [references/isolation.md](references/isolation.md).
- **Diagnostics are unavailable** (for example the agent does not report tokens): write "not available". Never estimate.
- **A case's initial state cannot be built** (a fixture is missing, or it needs a service you do not have): that case fails as "could not run". Tell the user what is missing.
