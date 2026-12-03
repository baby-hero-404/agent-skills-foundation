---
name: skill-evaluator
description: Check whether an agent skill actually works. Runs the skill's test cases from evals/cases.md with and without the skill, each from a clean starting state, grades every criterion pass or fail with evidence, and reports a verdict together with how reliable the comparison was. Use when the user wants to test, evaluate, verify or prove a skill, asks whether a skill helps, still works after a change, or triggers on the right requests, even if they only say "does this skill work?".
metadata:
  version: "0.1.0"
  origin: "Rewritten from ideas in https://github.com/anthropics/skills/tree/e4bb5d960d87126ff3b3a8af1a104b7db67560ba/skills/skill-creator (agents/grader.md, agents/analyzer.md) and https://github.com/sunshine12396/prompt_base/tree/6e2c070ffc40f862dc8ecfa3e55bf930bc929f9e/scripts (golden_eval.py)"
---

# Skill Evaluator

Find out whether a skill makes the agent's work better, using the skill's own test cases. The task output decides the verdict. Whether the skill triggered, how many tokens it used and how reliable the comparison was only explain the verdict; they never change it.

## When not to use

- Checking only the frontmatter or folder layout: run `skills-ref validate` instead.
- Writing or fixing a skill or its test cases: use a skill-creation skill (for example `skill-creator`).
- Tuning a description against many prompts, or comparing two versions statistically: this skill runs each case once per configuration and does neither.

## Step 1: Read the test cases

Open `evals/cases.md` in the skill folder. The format is described in [case-format.md](references/case-format.md). Check that there are at least three cases, at least one should trigger and one should not, and every case has an initial state, a prompt and criteria.

If cases are missing or incomplete, stop. Do not write cases and grade them in the same pass: cases written after seeing the output prove nothing. Propose the missing cases in the format, ask the user to approve them, then continue.

## Step 2: Plan the runs

| Case type | Runs |
| --- | --- |
| Should trigger | One run without the skill, one run with the skill |
| Should not trigger | One run with the skill |

Choose how to keep runs apart:

- **Separate contexts.** If you can start each run in a fresh context (a subagent or a new session), do so. The without-skill run must not see the skill. Confidence: **full**.
- **Shared context.** Otherwise run the cases one after another, and do every without-skill run *before* reading the skill's body. If you have already read the skill (for example, you just wrote it), a clean without-skill run is impossible: skip it and say why. Confidence: **limited**.

Tell the user the plan and the expected confidence before running anything.

## Step 3: Run each case

For every run:

1. Create a new, empty folder outside the user's project. Never reuse a folder from an earlier run, because files left by one run change what the next run sees.
2. Build the initial state the case describes: copy fixture files from `evals/files/<case>/`, or create the files the case lists.
3. For a with-skill run, make the skill available the way this agent normally loads skills. Do not paste the skill into the prompt: that forces the skill and hides whether it would trigger. If you cannot install it normally, tell the agent to use it and record triggering as "not measured".
4. Send the prompt exactly as written.
5. When the skill asks a question, give the matching reply from the case's `Answers`. Reply "Your choice." to anything not covered, and note the question.
6. Keep the transcript and every file the run produced.

If the skill bundles scripts, tell the user before a run that would execute them.

## Step 4: Grade

Grade each criterion **pass** or **fail**, and quote the evidence from the output files or the transcript.

- Evidence must come from content, not from file names or from what the agent says it did. A file with the right name but wrong or empty content fails.
- If you cannot verify a criterion, it fails. There is no partial credit.
- A case passes only when every criterion passes. A run that errored or could not be graded fails; it never counts as a pass.

Also record these diagnostics. They explain the result and never change it:

- **Triggered:** yes, no or not measured, with the evidence (for example, the transcript shows the agent reading the skill's `SKILL.md`).
- **Tokens or time**, if the agent reports them.
- **Questions outside the script**, and the reply given.

## Step 5: Report

- **Verdict:** **pass** when the with-skill run of every case passes, otherwise **fail**.
- **Confidence:** **full** or **limited**, with the reason. Confidence never turns a fail into a pass or the reverse.
- **Comparison:** for each should-trigger case, how many criteria passed with and without the skill. If the without-skill run passed everything too, write "no difference observed" and suggest tighter criteria, or ask whether the skill is needed. The verdict stays as graded: one run per side is too little to call a skill useless.
- **Criteria review:** flag criteria that passed in both runs (they do not tell the runs apart), important outcomes that no criterion checks, and criteria that cannot be checked from the output.

Write the report with [the report template](assets/report.template.md) and show it to the user. Offer to save it where the project keeps evaluation results, for example `evals/<skill-name>/<YYYY-MM-DD>-v<version>.md`.

## Safety

Run every case in its own temporary folder so a test can never change the user's project. The with-skill run follows the skill by design, so if the skill comes from an unknown source, ask the user to review it before running it.
