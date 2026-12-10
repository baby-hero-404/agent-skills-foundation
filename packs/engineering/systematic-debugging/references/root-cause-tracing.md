# Root cause tracing

Read this when an error appears deep in a call chain and you do not know where the bad value came from.

Fixing where the error shows up treats the symptom. Trace backward until you find the first place the value went wrong, and fix there.

## Steps

1. **State the symptom** exactly, with the path or message.
2. **Find the line that causes it directly.** What call produces this error?
3. **Ask what called it, and with what value.** Walk up the chain one caller at a time, writing down the value at each step.
4. **Stop at the origin:** the first place where the value is already wrong, for example a variable that is empty because it was read before it was set.
5. **Fix at the origin.** Then consider [defense-in-depth.md](defense-in-depth.md) so the same mistake cannot pass unnoticed again.

If the chain is too long to follow by reading, add a temporary line that prints the value, the working directory and the call stack just before the failing operation. Print to standard error, because a logger may be silent in tests. Run once, read where the stack points, and remove the line afterwards.

## Example

A directory named `.git` appears in the source folder after the tests run. The cause is a `git init` call with an empty directory argument, which means the current directory. The caller passed an empty string. That string came from a test helper read before the setup hook had set it. The origin is the early read in the test, so the fix goes there; the `git init` call can also refuse an empty argument.

## Which test leaves something behind

When a file or folder appears during a run and you do not know which test creates it, use `scripts/find-polluter.sh <path> '<test-file pattern>' <command>`. It runs the test files one at a time and stops at the first one after which the path exists. The path must not exist before the run; remove it first. See the exit statuses in `SKILL.md`: exit 2 means no answer, not "no polluter".
