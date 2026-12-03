---
name: skill-evaluator
description: Evaluate whether an agent skill actually works. Runs the skill's test cases in clean, isolated copies of the workspace, with and without the skill, grades every criterion pass or fail with evidence from the output and the execution trace, and reports a PASS or FAIL verdict with the confidence of the comparison. Use when the user wants to test, evaluate, verify or benchmark a skill or SKILL.md, asks whether a skill helps or still works, or wants evidence before sharing or releasing a skill.
metadata:
  version: "0.1.1"
  origin: "Ideas from https://github.com/anthropics/skills/tree/e4bb5d960d87126ff3b3a8af1a104b7db67560ba/skills/skill-creator (grading) and https://github.com/sunshine12396/prompt_base/tree/6e2c070ffc40f862dc8ecfa3e55bf930bc929f9e (golden evals); rewritten, no code copied"
---

# Skill Evaluator

Find out whether a skill makes the agent do the job right. The task output decides the verdict. Whether the skill was loaded, how many tokens it used, and how often the user had to step in only explain the result; they never change it.

## When not to use

- Writing a new skill or its first test cases: use a skill-creation skill (for example `skill-creator`).
- Fixing a skill after it fails, or tuning its description: use an improvement skill (for example `skill-improvement`). It calls back here to re-run the cases.
- Checking many skills for overlap or staleness: use an audit skill (for example `skill-audit`).
- Checking only the frontmatter: run `skills-ref validate` directly.

## Step 1: Read the test cases

Open `evals/cases.md` in the skill folder. The format is in [references/case-format.md](references/case-format.md).

If the file is missing, has fewer than three cases, has no should-trigger case or no should-not-trigger case, or a case lacks `Initial state`, `Prompt` or `Criteria`: **do not write cases and grade them in the same go.** Propose the missing cases in the format, show them to the user, and wait for approval. Cases the evaluator invents and then grades itself prove nothing.

## Step 2: Read the skill before running it

A run executes the skill's instructions and scripts with the user's permissions. Read `SKILL.md` and everything in `scripts/` first. If the skill sends data anywhere, asks for secrets, downloads and runs code, or writes outside the working directory, stop and show the user the file and the lines before running anything.

## Step 3: Plan the runs

| Case type | Runs |
| --- | --- |
| Should trigger | Two: one **with** the skill, one **without** it |
| Should not trigger | One, **with** the skill |

Every run starts from the same initial state: a fresh, clean copy of the workspace plus the case's fixture files, set up as in [references/isolation.md](references/isolation.md). A run never sees files made by an earlier run.

Run one at a time unless the project's own rules allow agents to run in parallel.

Choose how each run gets its own context:

- **Full confidence:** each run is a fresh subagent (or a fresh agent session) that has never seen the other runs.
- **Limited confidence:** the agent cannot start fresh contexts, so runs happen one after another in this context. Still use a fresh workspace copy for each run. Record the reason: later runs may be shaped by what earlier runs showed.

## Step 4: Run

Give each run only what a real user would give. Use the prompt template in [references/isolation.md](references/isolation.md). In particular:

- **With the skill:** expose the skill the way agents discover skills, by its name, description and path. Do not paste the body of `SKILL.md` into the prompt, and do not install the skill into the user's own agent configuration: that changes their setup.
- **Without the skill:** do not mention it. Remove it from the run's copy of the workspace.
- Do not tell the run that it is being evaluated, and do not show it the criteria.
- **Questions from the run:** act as the user and reply with the case's fixed answer. A question the case does not cover gets "Your choice."; record it in the report. If the agent cannot reply to a run mid-way, add the case's answers to the end of the prompt under "If you need to ask me something:" and record confidence as limited.

After each run, check that the user's own working tree is unchanged (see the isolation reference). If a run changed anything outside its copy, stop and report it.

## Step 5: Grade

Grade each run before its workspace copy is removed. For every criterion, record **pass** or **fail** and the evidence: a quote from the output, a file path with the relevant content, or a command from the trace with its real output.

- **Uncertain means fail.** No partial credit.
- **Evidence comes from content, not names or claims.** A file with the right name but the wrong content fails. A criterion about running something (a script in `scripts/`, a validator) needs the command and its output in the trace; the agent saying "I ran it" is not evidence.
- **One failed criterion fails the case.**
- **Should-not-trigger cases** are graded by their criteria, which say what must not happen. If the run loaded the skill, saw it did not fit, and did the right thing, the case still passes; record the load as a diagnostic.
- **Errors count against the skill.** A run that crashes, times out or cannot be graded is a fail, never a pass.

## Step 6: Conclude

- **Verdict: PASS** only if every should-trigger case passes in its with-skill run and every should-not-trigger case passes. Runs without the skill do not change the verdict; they show whether the skill makes a difference.
- **Confidence:** full or limited, with the reason. Confidence never turns a FAIL into a PASS or a PASS into a FAIL.
- **No difference observed:** if the without-skill run of a should-trigger case also passes every criterion, the verdict stands, but say so. Suggest tightening the criteria or asking whether the skill is needed. One run each is not enough to call the skill useless.
- **Review the criteria themselves:** list criteria that passed both with and without the skill (they may be too weak), and important outcomes no criterion checks.

## Output

Write the report from [the template](assets/report.template.md). Save it at `evals/<skill-name>/<YYYY-MM-DD>.md` from the root of the repository that holds the skill, unless the user names another place. Show the user the verdict, the confidence, every failed criterion with its evidence, and the path to the report.

Remove every workspace copy you created, then confirm that only the user's own working tree is left.

## Edge cases

- **The skill has uncommitted changes:** evaluate the working-tree version, and record the commit and "uncommitted changes: yes" in the report.
- **The project is not a git repository:** use the fallback in [references/isolation.md](references/isolation.md).
- **Diagnostics are unavailable** (for example the agent does not report tokens): write "not available". Never estimate.
- **A case's initial state cannot be built** (a fixture is missing, or it needs a service you do not have): that case fails as "could not run". Tell the user what is missing.
