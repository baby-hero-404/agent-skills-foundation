# Reading a change with `changes.sh`

`scripts/changes.sh` reads what a change contains. It runs git with the repository's own programs turned off (file monitor, hooks, pager, external diff, text conversion) and compares file contents as stored blobs, so nothing the repository names is run. Run it by its path from inside the repository; never copy its code into a command, and never use `git diff`, `git show` or `git log -p` to print contents (see [Never run](git-reading.md#never-run)).

## Contents

- [Commands](#commands)
- [Exit status](#exit-status)
- [Refusals](#refusals)
- [What it does not cover](#what-it-does-not-cover)

## Commands

| Command | Use it for | It prints |
| --- | --- | --- |
| `changes.sh range <base> [<head>]` | A branch, a pull request, "review `main..feature`". `<head>` defaults to `HEAD` | `commits: N`, `merge-base:` and `head:` with full commit IDs, up to 50 subjects, then files changed between those IDs (`M`, `A`, `D`, `R…`) |
| `changes.sh worktree` | "Review my changes": uncommitted work | Three sections: `staged:` (HEAD to index), `unstaged:` (index to working tree), `untracked:`. An empty section says `(none)`; all three empty says `nothing to review` |
| `changes.sh diff staged <path>` | One staged file | A unified diff of the `HEAD` blob against the index blob |
| `changes.sh diff unstaged <path>` | One file edited after staging | A unified diff of the index blob against the file in the working tree |
| `changes.sh diff range <a> <b> <path>` | Compare one file at two exact revisions | A unified diff from `<a>` to `<b>`; this command does not compute a merge base |
| `changes.sh show staged <path>` | The line numbers of a staged file | The file as staged (from the index), every line numbered from 1 |
| `changes.sh show unstaged <path>` | The line numbers of a file edited after staging | The working-tree file, every line numbered from 1 |
| `changes.sh show range <rev> <path>` | The line numbers in a range | The file at revision `<rev>`, every line numbered from 1 |

**For a PR**, use the two IDs at the top of the same successful `range` output: `changes.sh diff range <merge-base-id> <head-id> <path>`. The base branch tip can include unrelated edits after the fork. Use `show range` at the printed head for new lines and at the printed merge base for removed lines. If either ID is unavailable, stop rather than substituting a branch name or a working file.

The three scopes of `worktree` are different changes. A file can be staged with one content and edited back in the working tree: comparing the working tree with `HEAD` alone shows nothing, yet the next commit still contains the staged content. Review **staged** and **unstaged** separately and say which one each finding belongs to. Untracked files are read with the file-reading tool, only when they are not listed as `secret:` or `link:`.

**Line numbers come from `show`.** A staged version exists only in the index, so a line counted in the working-tree file is wrong, and a number added up from the `@@` header of a diff is easy to get wrong. Use the number printed by `show` for the version the finding is about.

A side that does not exist (a file added or deleted) is shown against `/dev/null`. A diff longer than 2000 lines is cut, and the cut is stated. Report any part you cannot read at the same revision as not reviewed.

## Exit status

| Status | Meaning |
| --- | --- |
| 0 | Done. `no difference: <path>` and `nothing to review` also exit 0 |
| 1 | Refused, or nothing to show. The reason follows `refused:` or is one of `not a commit: <x>`, `no commits on <head> since <base>`, `no common ancestor of <a> and <b>`, or the `Uncommitted changes were not checked …` line. Say it in the review; do not look for another way around it |
| 64 | Wrong arguments. The usage is printed |

## Refusals

| Line | Meaning | What to do |
| --- | --- | --- |
| `secret: <path> (not read)` | The name says the file may hold secrets (`.env`, `*.pem`, `*.key`, `id_rsa*`, any name with `credential` or `secret`; `.env.example` is allowed) | List it under **Skipped**, by path only. Do not open it by any other means |
| `link: <path> -> <target> (not followed)` | An untracked symlink | Name it and its target; do not read it |
| `refused: symlink`, `submodule`, `binary`, `lfs pointer`, `not a file` | The content cannot be shown as text | Name the file and the reason; review the rest |
| `refused: bad path`, `secret name`, `outside` | The path is not one this script reads | Say so; do not retry with another spelling |
| `Uncommitted changes were not checked: … (filter.<name>…)` | The repository sets a filter that checking would run | Say which part was not reviewed, name the setting, and offer to review a commit range instead. Do not commit, stash or change the setting |

## What it does not cover

- A program set in the user's own git configuration (global or system), such as the one a large-file extension installs.
- A secret inside a file whose name looks ordinary. The name is the only test.
- A hard link, and a file changed while a command runs.

These are limits of the script, not promises: do not tell the user a review is "safe" beyond what is listed above.
