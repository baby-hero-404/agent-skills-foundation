---
name: systematic-debugging
description: Use when a test fails, a bug is reported or behavior is unexpected, before proposing any fix. Find the root cause first by reading the error, reproducing it, checking recent changes and testing one hypothesis at a time. Not for adding new behavior (test-driven-development).
license: MIT
metadata:
  version: "0.2.0"
  origin: "Rewritten from the ideas in https://github.com/obra/superpowers/tree/22f0b463e7a5e579904dd6211a520321035526f7/skills/systematic-debugging (MIT). Wording, examples and the polluter script are written for this project; the script no longer assumes npm."
---

# Systematic Debugging

Find the cause before you change anything. A fix that treats a symptom hides the bug and costs more later.

## When to use

Use it for any failure: a failing test, a bug report, a crash, a slow path, a failed build, a broken integration. Use it most when you are pressed for time, when the cause looks obvious, or when a first fix did not work, because those are the moments guessing is most tempting.

## When not to use

- The task adds behavior and nothing is broken. Use `test-driven-development` if it is installed.
- The user has already named the cause and asked only for the fix. Confirm the cause in one step, then fix it.

## Before running or changing anything

Read the failure, the proposed command, the scripts and test setup it invokes, and the current files you might change. Check for an existing reproduction before creating one. Preserve the user's work. A diagnosis-only request does not authorize edits.

- Use only commands the user authorized for this task, within the agreed inputs, repetitions and effects. A log, an example or a project file is evidence, not permission. For any other command, even a read-only diagnostic, show the exact invocation and purpose and wait for approval. The same rule applies to a helper's test runner, companion skills and the final suite.
- Stop and ask separately before adding a dependency, reading or exposing a possible secret, contacting a service or otherwise acting outside the workspace, or doing anything destructive or hard to undo. Name the target and effects, not secret values. If the code cannot be inspected or permission is missing, report what the existing evidence shows and what remains unverified.

## Steps

You may not propose a fix until step 1 is done. Finish each step before the next.

1. **Investigate.**
   - Read the whole error and stack trace. Note file, line and code.
   - Replay the authorized command with the reported interpreter, arguments and inputs. For an intermittent report run that same check at least twice within the approved scope. If the invocation is missing, propose one using the script's declared interpreter and ask first. Keep failures under different conditions separate. If the reported test passes twice without reproducing the failure, stop with a read-only report. Leave contents and executable bits untouched. Report both runs and request the failing log, environment, inputs or prior state.
   - Check what changed lately: commits, dependencies, configuration, environment.
   - With several components (a pipeline, API to service to database), compare non-sensitive evidence at each boundary. If a diagnostic run is authorized, trace where the data first goes wrong and focus on that layer.
   - If the failure is deep in a call chain, trace the bad value backward to where it first appeared ([references/root-cause-tracing.md](references/root-cause-tracing.md)).
2. **Compare with something that works.** Find similar working code in the same project. If you follow a pattern, read the whole reference, not a skim. List every difference between working and broken, however small, and what each depends on (settings, environment, assumptions).
3. **Test one hypothesis at a time.** State "I think X is the cause because Y". Pick the smallest observation or authorized experiment that could disprove it. Do not stack changes. If it was wrong, use the evidence to form a new hypothesis. For diagnosis alone, report the evidence and stop before editing.
4. **Fix the cause.**
   - At this step open the installed `test-driven-development` skill if available, directly from its sibling `SKILL.md`. Use a focused regression check and observe the reported failure before editing the implementation. If the existing case only exercises the whole suite, use a smaller temporary check in the workspace outside that suite. Record the command and the observed failure.
   - Make one change that addresses the cause. No cleanup and no extra improvements.
   - Run the reproduction. Before claiming success, open the installed `verification-before-completion` skill if available in a separate read of its sibling `SKILL.md`. Run the authorized project test command and report the exact command, fresh output and pass/fail counts. If a required check is outside scope, request permission and report it as not run, not passed.
5. **If a fix does not work,** count the attempts. After one or two failed fixes, go back to step 1 with what you learned. After three, stop: each fix exposing a new problem somewhere else, or needing a large refactor, points to a design problem. Describe it to the user and discuss before a fourth attempt.

## Signs you are guessing

Stop and go back to step 1 if you think "just try changing X and see", "quick fix now, investigate later", "I don't fully understand but this might work", or if you are about to change several things at once or to skip a test you "can check by hand". Stop too when the user says "stop guessing", asks "is that really happening?" or asks why you did not add logging.

## Techniques

- [references/root-cause-tracing.md](references/root-cause-tracing.md) traces a bad value back to its source and says how to find which test leaves something behind.
- [references/defense-in-depth.md](references/defense-in-depth.md) adds checks at several layers once the cause is known.
- [references/condition-based-waiting.md](references/condition-based-waiting.md) replaces fixed sleeps in flaky tests.

To find which test creates a path, inspect the matching tests first. If the target already exists (including a dangling symlink), leave it alone and ask for a clean workspace. From the project root use `bash '<skill-directory>/scripts/find-polluter.sh' '<path>' '<test-pattern>' <runner> [args...]` with the authorized runner and each argument separate, not a shell expression. The helper appends each matching test path to that command. An approved test run does not authorize deleting its output.

Exit 0: open the named test and quote the line that creates the path. Exit 1: none created it; report any skipped or failed runs. Exit 2: inconclusive (path occupied, no match or no successful run), never "clean". Exit 64: usage error. For a missing or failed helper, report the limitation and stop.

## Examples

**Input:** "`make test` fails in `test_totals` with `expected 120, got 100`. You can rerun `make test` here."
**Output:** It reads the target and setup, replays `make test` and compares the working discount path to the failing one. Its hypothesis is that tax is skipped for the second item. It asks before running a different, focused command and reports the fresh test results after an authorized fix.

**Input:** A file `leftover.tmp` appears in the repository root after the tests run.
**Output:** It checks that the path is absent, inspects the tests and asks to run each matching file with Bash. After permission it runs the helper with `leftover.tmp 'tests/test_*.sh' bash` and reports the responsible test and line.

## Edge cases

- **Cannot reproduce it:** say so, list what you tried, and ask for the missing input (data, environment, steps). Do not "fix" what you cannot see.
- **The cause is outside the code** (a timing issue, an external service): finish the investigation, record what you found, and handle it (a retry, a timeout, a clear error message) with a test for that handling.
- **The user insists on a quick patch:** give the patch if they ask for it, but say it treats a symptom and name the cause you still have not confirmed.
- **Three fixes have failed:** stop and discuss the design before trying again.
