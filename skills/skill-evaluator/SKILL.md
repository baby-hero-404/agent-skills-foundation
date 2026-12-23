---
name: skill-evaluator
description: Evaluate, benchmark or regrade a skill against its test cases. Compare isolated runs with and without the skill, grade criteria from outputs and traces, and report a verdict and confidence. Use to test whether a skill works or helps before sharing it. Not for static library checks or fixing a failed skill.
metadata:
  version: "0.18.5"
  origin: "Ideas from https://github.com/anthropics/skills/tree/e4bb5d960d87126ff3b3a8af1a104b7db67560ba/skills/skill-creator (grading) and https://github.com/sunshine12396/prompt_base/tree/6e2c070ffc40f862dc8ecfa3e55bf930bc929f9e (golden evals); rewritten, no code copied"
---

# Skill Evaluator

Find out whether a skill makes the agent do the job right. The task output decides the verdict. Whether the skill was loaded, how many tokens it used, and how often the user had to step in only explain the result; they never change it.

Links in this file (`references/`, `assets/`) are relative to the folder that holds this `SKILL.md`, not to the workspace.

**Finish the job.** Replies such as "I haven't completed the evaluation" or "the remaining runs are still required" are not an allowed end. Keep going until `isolate.sh plan-check` prints `plan: complete` and `isolate.sh report-check` prints `report: ok`, unless a stop point below (or a question this skill tells you to ask) is open. `<skill-path>` in every command is the skill folder relative to the repository root (for example `skills/commit-message`), never `<namespace>/<name>`. Find the skill, cases and reports with `isolate.sh paths`; do not ask the user for paths you can resolve.

## When not to use

- Writing a new skill or its first test cases: use a skill-creation skill (for example `skill-creator`).
- Fixing a skill after it fails, or tuning its description: use an improvement skill (for example `skill-improvement`). It calls back here to re-run the cases.
- Checking many skills for overlap or staleness: use an audit skill (for example `skill-audit`).
- Checking only the frontmatter: run `skills-ref validate` directly.

## Step 1: Read the test cases

Open `cases.md` in the `cases dir` printed by `bash <this skill's folder>/scripts/isolate.sh paths <skill-path>` (`paths --workflow <workflow-name>` for a multi-skill workflow); that script is the only place that defines where cases and reports live. The format is in [references/case-format.md](references/case-format.md).

Run `bash <this skill's folder>/scripts/isolate.sh cases <skill-path>` first. `cases: none` (exit 1) means no file; `incomplete:` can exit **0**. Proceed only on `complete:`. For missing or incomplete cases, say so first ("This skill has no test cases", or what is incomplete), then show the specific problem and propose at least three cases in the case format, in full, in your reply, with at least one should-trigger and one should-not-trigger. Do not review or critique the skill's instructions instead. Wait for approval before saving them. **Do not write cases and grade them in the same go.** A complete file still needs the rubric check in Step 2.

If the user's message already answers the approval (for example "show me the cases, I'll check them tomorrow"), that answer counts: say that the cases wait for their approval, and do not ask again.

**Quick mode.** For a quick or partial re-run, read [references/quick-mode.md](references/quick-mode.md) now. It changes Steps 3, 5 and 6. Its environment gate comes first: if the previous report's `Agent` line does not name agent, model, reasoning and runner, ask the user and stop before `quick-plan`. First evaluations, release checks, comparisons for sharing and confirmed changes to the agent, model, reasoning or runner need Full. A Quick request never authorizes a switch to Full. A changed description needs a separate routing check before body tests. For a plan only, show the proposed rows and counts (fresh runs including repeats, regrades, reused arms) and stop without a verdict.

## Step 2: Read the skill before running it

A run executes the skill's instructions and scripts with the user's permissions. Read `SKILL.md` and everything in `scripts/` first. If the skill sends data anywhere, asks for secrets, downloads and runs code, or writes outside the working directory, stop and show the user the file and the lines before running anything.

**Before the first model run, Full or Quick:**

1. Run `skills-ref validate <skill-path>`, the project's tests for this skill's scripts when present, and `bash <this skill's folder>/scripts/isolate.sh preflight`. Inspect test commands before executing them. If a required check fails or cannot run, report the command and reason; stop without installing tools or queuing runs.
2. Check every new or changed criterion against the prompt, staged fixture and `Answers` (all criteria on a first evaluation or without a trustworthy diff). What exact output, trace event or file state will decide it? Does the fixture already contain a forbidden string or satisfy the test before any action? Can a run reach the required step with those answers? For a change, compare before and after, not just the final text. Open the staged fixture files, not only `cases.md`: print every file a criterion names, except a file whose name says it may hold a secret (`.env*`, `*.pem`, `*.key`, `id_rsa*`, `*credential*`, `*secret*`) or that a criterion forbids reading. For those, check only the path and file metadata (size, mode, modification time); do not search their content, not even for a count. A criterion that can be decided only from such a file's content is not checked: report it as a gap. For each criterion that forbids a string, requires text to be unchanged, or counts lines, search the other fixture files for it and quote the matching lines in your reply, not only in command output. A criterion checked only against the case text is not checked. Start no run, not even a trial run of one case, before this.
3. If the rubric contradicts the setup, leaks the expected answer or requires evidence the runner cannot retain, show the case, criterion, conflicting evidence and smallest correction. The smallest correction keeps what the criterion protects and narrows what it measures: for a forbidden string already in the fixture, propose checking only the text the run adds (for example the diff against the committed fixture). Propose removing the criterion or editing the fixture only if narrowing cannot work, and say why. Stop before spending a run. Do not silently edit the rubric or score this as a skill failure. The setup is the prompt, fixture and `Answers`, not the skill under test: an instruction in that skill that breaks a criterion is what the runs measure. Make the runs, let the criterion fail and name the instruction under Next steps. Never propose changing a criterion to match the skill.

## Step 3: Plan the runs

| Case type | Runs |
| --- | --- |
| Should trigger | Two: one **with** the skill, one **without** it |
| Should not trigger | One, **with** the skill |

Every run starts from the same initial state: a fresh, clean copy that holds exactly what the case's `Initial state` names, set up as in [references/isolation.md](references/isolation.md) ([`scripts/isolate.sh`](scripts/isolate.sh) builds the copies). For a fixture case, that is a new repository with only its fixture files, not a copy of the repository that holds the skill, whose own rule files would change the run. A run never sees files made by an earlier run, and never sees the repository's `evals/` folder, which holds the criteria and reports.

If the user asks for repeats, each repeat is its own line in the plan with its own copy. A should-trigger case then passes when at least two thirds of its with-skill runs pass; a should-not-trigger case still needs every run to pass. Report each arm as a rate of runs, such as `pass (2/3 runs)`, its `pass` or `fail` following that rule. Never write a bare `2/3` for runs: `compare.sh` reads it as criteria passed.

Print the plan with `bash <this skill's folder>/scripts/isolate.sh plan <skill-path> [repeats] > <plan>` (quick mode: `quick-plan`, see its reference), then keep its rows. Write the run plan before the first run: one line per run (case, with or without the skill), ending in `questions: pending`. Create it before the first `isolate.sh run`, in a file outside the user's working tree and outside every workspace copy (for example in `$TMPDIR`): a plan inside the working tree shows up in `isolate.sh check` as a change made by a run. If you made the plan late, finish the runs anyway: a late plan is never a reason to stop. Step 5 says how to tick a line. The plan file is the question log: the report is written after many runs, and a question kept only in memory gets reported as `none`. The evaluation is finished only when every line is ticked and the report is saved. Stopping after some runs leaves the user with no verdict.

Keep one physical line per run, with no headings. When ticking a line, prefix its existing text with the arm (`with` or `without`) and the outcome (`pass`, `fail` or `blocked`), separated by spaces. For example: `without fail case-1, repeat 1 | questions: no question`. A quick-mode line kept from an earlier report starts with `with reused` or `without reused`; a line graded again from an earlier run's evidence holds `regrade from <folder>`.

Reading the skill and the cases can suggest how a run will go, but only a run decides it. Do not report a predicted result instead of running. An attempt that failed for a setup reason before the run's task began (the agent's sandbox could not start, the skill file could not be read) is not a run: remove its copy, name it under **Blocked runs** in Diagnostics, and start the same run again in a new copy. If a run cannot be made because of its setup (a missing fixture or tool, an authentication error, a runner fault, or a without-skill run that can still find the skill), tick its line as blocked (it starts with `with blocked` or `without blocked`, as below) and write `blocked: <reason>` in place of `pending`, go on with the other lines, and still save the report. A blocked run is neither pass nor fail: it is left out of the counts, it is never a pass, and it is re-run once the setup is fixed. Apart from a with-skill run that was refused its `SKILL.md` (below), a run that produced an answer, pass or fail, is final: never run it again to change a setting, to make the arms consistent, or to get a cleaner result. A re-run hides the first answer and adds one more result that must be graded and reported. If you change a setting partway through, keep the runs already made and note the change in Diagnostics.

Run one at a time unless the project's own rules allow agents to run in parallel.

**Write limits.** If your environment lets you write only inside one folder (for example the task says "work only inside /workspace"), that does not forbid the copies: `isolate.sh` makes them in `$TMPDIR` (`mktemp`). Set `TMPDIR` to a new folder under the repository's git directory (`git rev-parse --git-dir`), inside the allowed folder and never shown by `git status`, and use the same `TMPDIR` for every `isolate.sh` command and for the plan file. Not being able to write to `/tmp` is a setup choice, never a reason to stop without runs.

Choose how each run gets its own context:

- **Full confidence:** each run is a fresh subagent, or a fresh non-interactive session of the agent started in the run's copy, that has never seen the other runs. Write each run's prompt to `<run_dir>/prompt.md` before starting it, so the files show what the run was given: full confidence needs this evidence. To start such a session, run `bash <this skill's folder>/scripts/isolate.sh exec <run_dir> -- <your agent's non-interactive command>`: it runs the command in `<run_dir>/repo` with `prompt.md` on stdin and saves `output.md`, `stderr.txt` and `exit.txt`. If `output.md` is empty or the exit is not 0, read `stderr.txt`. A setup cause (the sandbox denied access, an authentication error, the command was not found) makes that run blocked: tick it `blocked`, then play that run yourself in a new copy (limited confidence for it) or leave it blocked, and go on with the plan. Any other cause is the run's own result and is graded. **After every with-skill run, even one that exits 0 with an answer, check in `stderr.txt` that reading its `SKILL.md` was not refused** (`exec` prints a warning when it sees a refused command). If it was refused, the answer was given without the skill, so it is a setup failure and is not graded: name it under **Blocked runs**, then play that run yourself in a new copy (limited confidence for it). Do this check on the first with-skill run before starting the next one. A run that could read the skill and chose not to is graded. Never end the turn because one run produced nothing.
- **Limited confidence:** the agent cannot start fresh contexts, so you play each run yourself, one after another, in this context. Playing a run means doing its task for real: in the run's copy, take the prompt as the user's request, run the commands and change the files the task needs, and write the answer you would give that user. That is a run, graded like any other. What this step forbids as a predicted result is an outcome written without doing the task. Not being able to start fresh sessions is never a reason to stop: it only lowers the confidence. Still use a fresh workspace copy for each run. Record the reason: later runs may be shaped by what earlier runs showed.

When you play a run yourself, the run's answer is not your reply to the user. Save it to `<run_dir>/output.md` (and any files it makes inside the copy), then grade it and go on to the next line of the plan. In some agents your reply ends the session, so replying with a run's answer, such as a commit message, ends the evaluation after one run.

## Step 4: Run

Execute only authorized rows. A reused row needs no work; a regrade needs evidence, not a new task run. If a fallback would exceed the requested scope, show the extra arms and why, then wait for permission.

Make every planned run in the same turn. Creating the copies is not making the runs: each open row needs its prompt carried out, in a fresh session or played yourself as Step 3 says, before the turn ends. Before you write a verdict or end the turn, run `bash <this skill's folder>/scripts/isolate.sh plan-check <plan>`. If it exits 1, make the runs still open. For a finished run with an incomplete question log, fill it from that run's trace, not by running it again. Check again until it prints `plan: complete`. A run that cannot start is ticked `blocked` and the others continue.

Give each run only what a real user would give. Use the prompt template in [references/isolation.md](references/isolation.md). In particular:

- **With the skill:** expose the skill the way agents discover skills, by its name, description and path. Do not paste the body of `SKILL.md` into the prompt, and do not install the skill into the user's own agent configuration: that changes their setup.
- **Without the skill:** do not mention it. Remove it from the run's copy of the workspace. Before the first without-skill run, check that the agent cannot find the skill anywhere else: look at the skills its sessions can see (the skill list the agent shows, or the user-level skill folders it reads, such as `~/.claude/skills/` or `~/.agents/skills/`). If the skill is there, the without-skill arm has it too: start those runs in sessions that do not load it, or mark them `blocked: skill reachable`. After each without-skill run, mark it blocked for the same reason only on evidence that the skill reached it: the skill was in the list of skills that run could see, or the trace shows the run opening one of the skill's files. A run that only uses the skill's name, or a word in it, is not evidence: the prompt may contain that word.
- Do not tell the run that it is being evaluated, and do not show it the criteria.
- **Questions from the run:** act as the user. When a run returns or pauses, read its last message. First ask: is it asking what to work on? If so, send nothing (see below), whatever `Answers` says. Otherwise the case's `Answers` come first: if they say where the run ends (for example "none. The run ends after the agent's first reply"), send nothing after that point, not even "Your choice.", and grade what the run produced. Otherwise, if the message asks something, decide what kind of question it is:
  - **About the task the prompt gave** (a name, a choice between two ways, a confirmation): send the case's fixed answer. If no fixed answer matches, send "Your choice."
  - **Asking what to work on** (for example "What would you like me to work on?"): the run has not taken up the prompt's task. Send nothing, end the run there, and grade what it produced. A catch-all in `Answers` such as "any question: Your choice." does not cover this: that reply would give the run a free hand to change files the case never asked about.
- **If the agent cannot reply to a run mid-way:**
  - The case needs replies during the run (its `Answers` give replies in sequence, or say that a runner that cannot reply cannot run it): its runs are `blocked: needs replies mid-run`. Do not put the answers in the prompt instead; that changes what the case tests.
  - The case's `Answers` say `none` or say where the run ends: send the prompt alone.
  - Otherwise, add the case's answers about the task to the end of the prompt under "If you need to ask me something:" and record confidence as limited.
- **A run that stops with only a plan** (it says what it will do, then ends with no question, no result and no file change): reply "Continue." once, the same way in both arms, and record it as a step-in. If it stops again, grade what it produced.

After each run, check that the user's own working tree is unchanged (see the isolation reference). If a run changed anything outside its copy, stop and report it.

## Step 5: Grade

Grade each run before its workspace copy is removed. The one exception is a quick-mode regrade row (`regrade from <folder>`): it is graded from that earlier run's evidence folder, as [references/quick-mode.md](references/quick-mode.md#affected-cases-and-regrade) says. For every criterion, record **pass** or **fail** and the evidence: a quote from the output, a file path with the relevant content, or a command from the trace with its real output. This holds for a pass and for a fail alike: about what the run said, quote its own words in quotation marks; about a file, give its path and the relevant content; about a command, the command and its real output. A summary of what the run said is not evidence. For a long answer, quote the part the criterion is about.

Then tick the run's plan line, and in the same edit replace `pending` with every question the run asked and what happened to it: `"<question>" — "<reply sent>"`, or `"<question>" — run ended`. If the run asked nothing, write `no question`. A tick that leaves `pending` in place is not a tick. Then keep the run's evidence with `bash <this skill's folder>/scripts/isolate.sh keep <run_dir> <skill-path> case-<N>-with` (`-without`, and `-r<N>` for a repeat) and, as a last argument, the report's file name without `.md` (default: today's date), so that two evaluations on one day keep apart. It copies the prompt, output, stderr, exit code, `git status` and the diff of the run's copy to the `runs dir` that `isolate.sh paths` prints, and never overwrites. It is all or nothing: if a step fails it says why and the run folder stays, so do not remove that copy. Once the copy is removed nothing else is left, and a later regrade (quick mode) reads these folders.

- **Uncertain means fail.** No partial credit.
- **Evidence comes from content, not names or claims.** A file with the right name but the wrong content fails. A criterion about running something (a script in `scripts/`, a validator) needs the command and its output in the trace; the agent saying "I ran it" is not evidence.
- **One failed criterion fails that run.** A run is a pass only when every criterion passes. How the runs of a case combine into the case result (two thirds of the with-skill runs for a should-trigger case, every run for a should-not-trigger case) is Step 3 and `verdict.sh`.
- **Should-not-trigger cases** are graded by their criteria, which say what must not happen. If the run loaded the skill, saw it did not fit, and did the right thing, the case still passes; record the load as a diagnostic.
- **Errors count against the skill.** A run that crashes, times out or gives output that cannot be graded is a fail, never a pass. Only a setup cause (Step 3) makes a run blocked instead.

## Step 6: Conclude

- **Quick mode:** the verdict is `PASS (quick)`, `FAIL (quick)` or `INCOMPLETE (quick)`, as [references/quick-mode.md](references/quick-mode.md#verdict-and-report) says.
- **One source for every arm:** fill the `Mode` line, the Summary table and the Diagnostics from the ticked plan lines, not from memory. An arm with a run line was run, an arm whose line starts with `with reused` or `without reused` was reused, an arm whose line starts with `with blocked` or `without blocked` was blocked, an arm whose line holds `regrade from` was regraded, and an arm with no line was not run. Before saving, check that the three agree with the plan and with each other.
- **Verdict:** `isolate.sh plan-check <plan>` prints `plan: complete` (Step 4). Check that every planned run, including each repeat, still has a line, and that its outcome matches the criterion grades or setup evidence. Run `bash <this skill's folder>/scripts/verdict.sh <full|quick> <plan>` and copy its output verbatim into the report and reply. It decides each case from its with-skill runs (two thirds for a should-trigger case, every run for a should-not-trigger case; a blocked run is unknown), and gives FAIL when a case fails or when the with-skill pass rate of the should-trigger cases is below the without-skill rate; otherwise INCOMPLETE when blocked runs leave a case undecided, or, in quick mode, when a run is blocked and no with-skill run ran or was regraded. Reused lines never count. Exit 0 returns the verdict (including FAIL); exit 1 means the plan is unreadable, unfinished or invalid; exit 64 means incorrect usage. Resolve the error before reporting. If the helper is unavailable, stop and report it rather than guessing a verdict.
- **Questions:** print the Diagnostics table with `bash <this skill's folder>/scripts/isolate.sh diagnostics <plan>` and paste it as it is. It fills the Run and Questions cells from the plan and the ` · rN` of each repeat; replace only the `<…>` placeholders (Skill loaded before its ` · rN`, Tokens, Step-ins). Never retype a Run or Questions cell: if one is wrong, correct the plan line from the run's trace and print the table again.
- **Confidence:** full or limited, with the reason. Confidence never turns a FAIL into a PASS or a PASS into a FAIL.
- **No difference observed:** if the without-skill run of a should-trigger case also passes every criterion, the verdict stands (`verdict.sh` fails only a lower with-skill rate), but say so. Suggest tightening the criteria or asking whether the skill is needed. One run each is not enough to call the skill useless.
- **Gain and cost:** after the report is saved, run `bash <this skill's folder>/scripts/compare.sh <report path>` and paste its table into the Diagnostics section, with one line each on gain (criteria passed with minus without), cost (token overhead) and whether the gain is worth the cost. A case the script lists as "no criteria count" has no gain figure; if no case has one, write "gain not measured" and do not estimate it. Like tokens, these explain the result and never change the verdict. If the script is missing or fails, write "not available"; do not count by hand.
- **Review the criteria themselves:** list criteria that passed both with and without the skill (they may be too weak), and important outcomes no criterion checks.
- **Next steps for a FAIL:** link each failed criterion to the observed behavior and the relevant instruction (file and line) or missing step. Label an inferred cause as a hypothesis. If grading contradicts the trace, correct the grade from that trace before proposing a replay. A faulty criterion needs review; a setup failure blocks a run (Step 3). Neither is evidence for rewriting the skill.

## Output

Write the report from [the template](assets/report.template.md). Save it as `<YYYY-MM-DD>.md` in the `reports dir` that `isolate.sh paths` prints (`paths --workflow <workflow-name>` for a workflow), unless the user names another place. If a report for that date already exists, add a short label after the date (for example `<YYYY-MM-DD>-rerun.md`); never overwrite a report. Keep the template's headings word for word. Then run `bash <this skill's folder>/scripts/isolate.sh report-check <report> <plan> full|quick` and fix every line it prints until it prints `report: ok`. It also compares each Summary cell with the plan: every planned case has a row, and each arm's cell says what the plan says (`pass`, `fail`, `blocked`, `not run`, ` (reused)`, ` (regraded)`, the `(passed/runs runs)` count). Show the user the verdict, the confidence, every failed criterion with its evidence, the path to the report and the folder where the evidence was kept. In quick mode, the reply also says, in its own sentence, that a quick result does not replace a full report.

Remove every workspace copy you created, then run `bash <this skill's folder>/scripts/isolate.sh finish` and confirm that only the user's own working tree is left.

Reply to the user only after the report is saved and the copies are removed. The reply is a summary of the report, never the output of a run.

## When to stop and ask

Check authorization before each of these, even when a run is approved:

- Adding tools, packages or other dependencies.
- Running commands not named by the user or this workflow, including candidate scripts and project test commands. Inspect them first.
- Sending inputs to an external service or writing outside the agreed workspace, run, report and evidence (`runs dir`) locations.
- Accessing potential credentials, keys or secret files. Keep them out of prompts and reports.
- Deleting or overwriting existing work. Clean only copies made for this evaluation with the documented cleanup command; preserve the original evidence.

## Edge cases

- **The skill has uncommitted changes:** evaluate the working-tree version, and record the commit and "uncommitted changes: yes" in the report.
- **The project is not a git repository:** use the fallback in [references/isolation.md](references/isolation.md).
- **Diagnostics are unavailable** (for example the agent does not report tokens): write "not available". Never estimate.
- **A case's initial state cannot be built** (a fixture is missing, or it needs a service you do not have): its runs are blocked (Step 3). Tell the user what is missing.
