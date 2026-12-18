# Root cause tracing

Read this when an error appears deep in a call chain and you do not know where the bad value came from.

Fixing where the error shows up treats the symptom. Trace backward until you find the first place the value went wrong, and fix there.

## Steps

1. **State the symptom** exactly, with the path or message.
2. **Find the line that causes it directly.** What call produces this error?
3. **Ask what called it, and with what value.** Walk up the chain one caller at a time, writing down the value at each step.
4. **Stop at the origin:** the first place where the value is already wrong, for example a variable that is empty because it was read before it was set.
5. **Fix at the origin.** Then consider [defense-in-depth.md](defense-in-depth.md) so the same mistake cannot pass unnoticed again.

If the chain is too long to follow by reading, propose a temporary diagnostic at the failing operation. Only with permission to edit and run, log the smallest non-sensitive clue (for example a value's type or length) to standard error, run the approved check and remove only your own diagnostic. Never dump raw inputs, credentials or environment variables.

## Example

A directory named `.git` appears in the source folder after the tests run. The cause is a `git init` call with an empty directory argument, which means the current directory. The caller passed an empty string. That string came from a test helper read before the setup hook had set it. The origin is the early read in the test, so the fix goes there; the `git init` call can also refuse an empty argument.

## Which test leaves something behind

When a file or folder appears during a run, follow the permission checks and `scripts/find-polluter.sh` procedure in [Techniques](../SKILL.md#techniques). The helper runs tests one at a time. If the target already exists, preserve it and ask for a clean workspace. Exit 2 means no answer, not "no polluter".
