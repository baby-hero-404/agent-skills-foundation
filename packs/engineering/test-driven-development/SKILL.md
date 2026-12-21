---
name: test-driven-development
description: Use when implementing a feature, fixing a bug or changing behavior in a project that can run tests. Write one failing test first, watch it fail for the right reason, then write the least code that passes. Not for throwaway prototypes, generated code, configuration files or documentation.
license: MIT
metadata:
  version: "0.3.1"
  origin: "Rewritten from the ideas in https://github.com/obra/superpowers/tree/22f0b463e7a5e579904dd6211a520321035526f7/skills/test-driven-development (MIT). Wording, examples and the rule for code that already exists are written for this project."
---

# Test-Driven Development

Write the test before the code, and watch it fail. A test you have never seen fail may not test anything.

## When to use

Use it for new behavior, bug fixes, refactors that could change behavior, and changes to existing behavior.

Skip it, after telling the user, for throwaway prototypes, generated code, configuration files and prose. If the user did not choose to skip it, do not decide that for them.

## When not to use

- You do not yet know why something fails. Find the cause first (a debugging skill if one is installed), then come back here to pin the fix with a test.
- The task is a single-line text change with no behavior, such as a typo in a README.

## The rule

No production code without a failing test that asks for it.

**Code that already exists.** If production code was written before its test:

1. Do not delete it, overwrite it or discard it with `git checkout` or `git stash drop`. If it is not committed, it may be the only copy, and deleting it is hard to undo.
2. Say plainly that the code was written first, so a test added now cannot show the code was driven by a test.
3. Name the existing code path and ask the user how to preserve the work before attempting a test-first rebuild. Offer two choices: keep the implementation and add tests afterwards, or save a recoverable copy and rebuild from tests. When the user already requested tests, add and run the tests while leaving the existing implementation alone. In your final report state its exact path, whether it was kept or copied, and what the first test run showed. Ask one explicit follow-up choice even when the requested tests were added successfully: keep these tests against the existing code, or plan a separate test-first rebuild with a preserved copy? Keep the implementation intact while waiting. Setting aside means a copy, a commit on a side branch or a stash, with the path or name given to the user.
4. Never keep the code open as a "reference" while you rebuild it. If you rebuild, write from the tests.

## Steps

**Stop and ask first** before installing a dependency, running a command not named by the user or this skill (even read-only), acting outside the workspace, accessing a secret, or doing anything hard to undo. Name the action and risk, then wait. Permission for one action does not cover the others.

Read the existing tests and implementation first. Look for the right test file and production file before creating either. Prefer extending them. A test command found in project configuration is not permission to run it.

**Baseline before the first edit.** Identify the project's test command and any focused check. If the user names a test command, use it for every red and green run too, not only at the end. For an existing suite, run the authorized project command on the unchanged tree and record the exit status and failing tests by name. Reuse a result already observed on that same state. If the command needs permission, ask first. If no baseline is available, label it unknown rather than guessing which failures predate the change.

1. **Red: write one test.** It checks one behavior, has a name that states that behavior, and uses real code. Use a mock only when the real dependency is slow or outside your control. Before writing it, name the change to production code that would make it fail.
2. **Watch it fail.** Run it. Confirm it fails (not errors), that the message is the one you expected, and that it fails because the behavior is missing, not because of a typo. If it passes immediately, say explicitly that you did not observe a failing test and that this result cannot demonstrate test-first work. In the final report, use a sentence that explicitly states the limitation: “This test passed on its first run and does not demonstrate a red-to-green TDD cycle.” Then report the existing behavior or make the test demonstrate the failure safely. If it errors, fix the error and run again.
3. **Green: write the least code that passes.** No options, no extra features, no cleanup of other code.
4. **Watch it pass.** Run the focused check. A green result here proves only the behavior under test. Compare any other failures with the baseline; leave unrelated failures untouched.
5. **Refactor, only while green.** Remove duplication, improve names, extract helpers. Add no behavior. Run the focused check again after edits.
6. **Repeat** with the next failing test.

After the last edit, rerun the same project command as the baseline. Report the focused result and project result separately, naming unchanged failures and any new ones. Read the output for errors and warnings, not only the exit status. A pre-existing failure still means the suite is red. If you cannot run the project command, say why and do not claim the suite passed.

For a bug, the first test reproduces it. Watch it fail, fix, watch it pass. The test stays as the regression check.

When you write or change a test, read [references/writing-good-tests.md](references/writing-good-tests.md).

## Excuses that mean you are skipping the rule

| Excuse | What is true |
| --- | --- |
| "Too simple to test" | Simple code breaks too, and the test takes a minute. |
| "I'll add the test after" | A test written after the code passes at once, so it proves nothing about whether it can catch a bug. |
| "I tested it by hand" | A hand test leaves no record and cannot be repeated. |
| "I need to explore first" | Explore in a separate scratch copy. Discard only your own scratch work; for existing code, committed or not, use the preservation rule above. |
| "It is hard to test" | Hard to test usually means hard to use. Simplify the interface. |
| "It would be wasteful to throw this away" | The time is spent either way. Ask the user rather than deciding for them. |

## When stuck

| Problem | What to do |
| --- | --- |
| You do not know how to test it | Write the call you wish existed, then the assertion, then ask the user. |
| The test is long | The design is probably too big. Simplify the interface. |
| You must mock everything | The code is too tightly coupled. Pass dependencies in. |
| The setup is huge | Extract helpers. If it is still large, simplify the design. |

## Before you say it is done

- [ ] Every new function or behavior has a test.
- [ ] You saw each new test fail, for the reason you expected. A test of behavior that already existed and passed at once is reported as such, with the sentence from Step 2, not as a red-to-green cycle.
- [ ] You wrote only enough code to pass.
- [ ] You reported the final project check against the baseline, including failures or limits, separately from the focused result.
- [ ] Edge cases and error paths have tests.
- [ ] If any code came before its test, you said so.

## Examples

**Input:** "Add `parse_duration("1h30m")` returning minutes, with TDD." No such function exists.
**Output:** A test for `"1h30m"` equal to 90 is written and run, and fails because the function does not exist. The smallest function is written, the test passes, and the next test (a bad input is rejected) starts a second cycle. The final message shows the last run of the whole suite.

**Input:** "I wrote `slugify` already but it has no test. Add tests with TDD." The file is not committed.
**Output:** It does not delete the file. It says the code came first, asks whether to keep it and add tests afterwards or to set it aside and rebuild, and meanwhile writes a test and runs it, stating if it passed at once.

## Edge cases

- **A new test passes at once:** do not present it as evidence of test-first work. Either report that the behavior already existed, or show the test failing against a deliberately broken version that you then restore.
- **The project has no test runner:** say so and ask the user how to run checks before writing code.
- **The failure is in a test you did not write:** report it by name; do not edit or skip it to get green.
- **Unrelated tests were failing before you started:** record which, and report them separately from your change.
