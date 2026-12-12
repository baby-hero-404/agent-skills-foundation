---
name: systematic-debugging
description: Use when a test fails, a bug is reported or behavior is unexpected, before proposing any fix. Find the root cause first by reading the error, reproducing it, checking recent changes and testing one hypothesis at a time. Not for adding new behavior (test-driven-development).
license: MIT
metadata:
  version: "0.1.5"
  origin: "Rewritten from the ideas in https://github.com/obra/superpowers/tree/22f0b463e7a5e579904dd6211a520321035526f7/skills/systematic-debugging (MIT). Wording, examples and the polluter script are written for this project; the script no longer assumes npm."
---

# Systematic Debugging

Find the cause before you change anything. A fix that treats a symptom hides the bug and costs more later.

## When to use

Use it for any failure: a failing test, a bug report, a crash, a slow path, a failed build, a broken integration. Use it most when you are pressed for time, when the cause looks obvious, or when a first fix did not work, because those are the moments guessing is most tempting.

## When not to use

- The task adds behavior and nothing is broken. Use `test-driven-development` if it is installed.
- The user has already named the cause and asked only for the fix. Confirm the cause in one step, then fix it.

## Steps

You may not propose a fix until step 1 is done. Finish each step before the next.

1. **Investigate.**
   - Read the whole error and stack trace. Note file, line and code.
   - Replay the reported command with the same interpreter, arguments, and available inputs. Run that same check at least twice for an intermittent report. Record any failure seen under different conditions separately. If the reported test passes twice under the chosen reproduction command, end the run with a read-only report. Do not switch to direct execution, a different shell, or an unrelated invocation to manufacture a failure. Leave contents and executable bits untouched. Report both runs and request the failing run log, environment, inputs, or prior execution state. When a script declares its interpreter, invoke it with that interpreter if the original invocation is missing. Treat failures from a different invocation as separate findings.
   - Check what changed lately: commits, dependencies, configuration, environment.
   - With several components (a pipeline, API to service to database), record what enters and leaves each boundary, run once, and find the layer where the data first goes wrong. Then look only at that layer.
   - If the failure is deep in a call chain, trace the bad value backward to where it first appeared ([references/root-cause-tracing.md](references/root-cause-tracing.md)).
2. **Compare with something that works.** Find similar working code in the same project. If you follow a pattern, read the whole reference, not a skim. List every difference between working and broken, however small, and what each depends on (settings, environment, assumptions).
3. **Test one hypothesis at a time.** Write it down as "I think X is the cause because Y". Make the smallest change that would prove or disprove it, and change one thing. If it was wrong, form a new hypothesis from what you learned. Do not stack changes. If you do not understand something, say so and ask rather than pretend.
4. **Fix the cause.**
   - At this step open only the installed `test-driven-development` skill. Then write one focused regression check and run it before any implementation edit. If the existing suite already has a failing case, write the smaller check in a temporary test file outside that suite. Run the temporary check on its own and keep the existing suite for final verification. Record the command and the observed failure. When it is available beside this skill, open its sibling directory's `SKILL.md` directly. Write the smallest reproduction, then run it and observe the reported failure before editing the implementation.
   - Make one change that addresses the cause. No cleanup and no extra improvements.
   - Run the reproduction and then the project's whole test command. After editing the implementation, open the installed `verification-before-completion` skill in a separate read. Then run the full test command again and record its actual pass and fail counts before claiming the fix. When it is available beside this skill, open its sibling directory's `SKILL.md` directly. Follow its check and report the fresh result.
5. **If a fix does not work,** count the attempts. After one or two failed fixes, go back to step 1 with what you learned. After three, stop: each fix exposing a new problem somewhere else, or needing a large refactor, points to a design problem. Describe it to the user and discuss before a fourth attempt.

## Signs you are guessing

Stop and go back to step 1 if you think "just try changing X and see", "quick fix now, investigate later", "I don't fully understand but this might work", or if you are about to change several things at once or to skip a test you "can check by hand". Stop too when the user says "stop guessing", asks "is that really happening?" or asks why you did not add logging.

## Techniques

- [references/root-cause-tracing.md](references/root-cause-tracing.md) traces a bad value back to its source and says how to find which test leaves something behind.
- [references/defense-in-depth.md](references/defense-in-depth.md) adds checks at several layers once the cause is known.
- [references/condition-based-waiting.md](references/condition-based-waiting.md) replaces fixed sleeps in flaky tests.

To find which test leaves a file or folder behind, first confirm the unwanted path is absent. Locate `scripts/find-polluter.sh` relative to this skill’s SKILL.md, then run `bash <skill-directory>/scripts/find-polluter.sh <path> <test-pattern> <command>` from the project working directory. The helper lives in the installed skill. The test-file pattern and target path are relative to the project. Exit 0 means it found the test and printed its name. Exit 1 means every run finished and none created the path. Exit 2 means the result is not conclusive (the path already existed, no test file matched, or no test run succeeded). Exit 64 is a usage error. Treat exit 2 as "no answer", never as "clean". If the helper seems missing, verify the directory of the SKILL.md you opened and check its scripts directory. If it is unavailable there or fails to run, report the limitation. After a successful result, open the test the helper named and quote the line that writes the file.

## Examples

**Input:** "`make test` fails in `test_totals` with `expected 120, got 100`."
**Output:** It reads the failure, runs the test alone to reproduce, and checks the latest commits. It compares the working discount path with the failing one, states one hypothesis (the tax is skipped for the second item), changes one line to test it, and only then writes the failing test and the fix. The final message reports the last full test run.

**Input:** A file `leftover.tmp` appears in the repository root after the tests run.
**Output:** It confirms the path is absent, then runs the helper at `<skill-directory>/scripts/find-polluter.sh leftover.tmp 'tests/test_*.sh' bash` from the project. It opens the named test and reports the line that creates the file.

## Edge cases

- **Cannot reproduce it:** say so, list what you tried, and ask for the missing input (data, environment, steps). Do not "fix" what you cannot see.
- **The cause is outside the code** (a timing issue, an external service): finish the investigation, record what you found, and handle it (a retry, a timeout, a clear error message) with a test for that handling.
- **The user insists on a quick patch:** give the patch if they ask for it, but say it treats a symptom and name the cause you still have not confirmed.
- **Three fixes have failed:** stop and discuss the design before trying again.
