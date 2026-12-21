---
name: dev-pr-note
description: Write a pull request description for the current branch in three parts (Summary, Changes, How to test) from its commits and diff. Run its scripts/changes.sh before any git command, alone; git diff can run programs the repository configures. Use when the user asks for a PR description or a branch summary for reviewers, even without saying "PR". Not for commit messages, release notes or changelogs.
metadata:
  version: "0.2.2"
---

# Dev PR Note

Turn the commits and diff of the current branch into a pull request description. This is a sample skill for the developer profile: it shows the **Extend** method, a skill that adds one step on top of what the Foundation skills already do.

## When not to use

- A commit message, release notes or a changelog: use the process that already handles those.
- The user wants a code review, not a description of the change.

## Steps

1. **Read the change, never run it.** **Your first command in this task is `changes.sh`.** Do not run `git status`, `git diff`, `git log` or `git show` before it, and do not put them in the same command as reading this file: the repository may name a program that those commands would run, and only `changes.sh` turns that off. Use `bash <this skill's folder>/scripts/changes.sh` from inside the repository (see [references/git-changes.md](references/git-changes.md)). Never print contents with `git log`, `git diff` or `git show`. Do not run the project's code. Use only what the commits and diff show.
   - Ask for the base branch if missing. Run `changes.sh range <base> [<head>]`. For each file use `changes.sh diff range <merge-base-id> <head-id> <path>` with the full `merge-base:` and `head:` IDs from that listing. Comparing branch tips can attribute upstream changes to this PR. If the listing fails or either ID is missing, report why and stop.
   - **A line `secret:`, `link:` or `refused:`:** name the file by path in **Changes** and say its content was not read (for `link:`, the symlink was not followed); never open it by any other means and never quote it.
   - **`no commits on …`:** the branch has nothing of its own: say there is nothing to describe, and write no description.
2. **Read the preferences.** Use `dev-preferences.md` from the path the user gives, or from the project if it has a copy. Without it, use English and a title in the imperative under 70 characters, no trailing period.
3. **Find how to test.** If a project analysis skill (for example `project-analysis`) is available, take the test command from its report. Otherwise take it from the project's own files and say where you took it from. When the `Makefile` has a `test` target, give `make test` and name `Makefile` as the source; do not give the command the target runs. If no test command can be found, write `not found` and do not guess one.
4. **Check for the rule `tests-before-pr`.** If the project has it, the How to test part must say whether the tests passed. You have not run them: write `not run by this note` unless the user tells you the result.
5. **Write the description** in the output form below.

## Output

```markdown
<title, following the preferences>

## Summary
<one or two sentences: what changed and why, from the commits>

## Changes
- <one bullet per meaningful change, from the diff>

## How to test
<the test command and its source; tests: passed | failed | not run by this note>
```

## Examples

**Input:** branch `fix-empty-config` with one commit ("Handle an empty config file") that changes `config.py` and `tests/test_config.py`; the project's `package.json` has a `test` script.
**Output:**
```markdown
Handle an empty config file

## Summary
Loading an empty config file no longer crashes; it falls back to the defaults.

## Changes
- Return the default settings when the config file is empty
- Add a test that loads an empty config file

## How to test
`npm test` (from `package.json`); tests: not run by this note
```

## Edge cases

- **No commits ahead of the base branch:** say there is nothing to describe. Do not write a description from nothing.
- **A very large diff:** summarize by folder, say it was summarized, and do not list every file.
- **The commits and the diff disagree:** describe the diff, and mention the disagreement.
