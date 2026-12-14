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
| `changes.sh range <base> [<head>]` | A branch, a pull request, "review `main..feature`". `<head>` is `HEAD` when omitted | `commits: N`, the first 50 subjects, then the files changed since the merge base, one per line (`M`, `A`, `D`, `R…`) |
| `changes.sh worktree` | "Review my changes": uncommitted work | Three sections: `staged:` (HEAD to index), `unstaged:` (index to working tree), `untracked:`. An empty section says `(none)`; all three empty says `nothing to review` |
| `changes.sh diff staged <path>` | One staged file | A unified diff of the `HEAD` blob against the index blob |
| `changes.sh diff unstaged <path>` | One file edited after staging | A unified diff of the index blob against the file in the working tree |
| `changes.sh diff range <a> <b> <path>` | One file of a range | A unified diff of revision `<a>` against revision `<b>` |
| `changes.sh show staged <path>` | The line numbers of a staged file | The file as staged (from the index), every line numbered from 1 |
| `changes.sh show unstaged <path>` | The line numbers of a file edited after staging | The working-tree file, every line numbered from 1 |
| `changes.sh show range <rev> <path>` | The line numbers in a range | The file at revision `<rev>`, every line numbered from 1 |

The three scopes of `worktree` are different changes. A file can be staged with one content and edited back in the working tree: comparing the working tree with `HEAD` alone shows nothing, yet the next commit still contains the staged content. Review **staged** and **unstaged** separately and say which one each finding belongs to. Untracked files are read with the file-reading tool, only when they are not listed as `secret:` or `link:`.

**Line numbers come from `show`.** A staged version exists only in the index, so a line counted in the working-tree file is wrong, and a number added up from the `@@` header of a diff is easy to get wrong. Use the number printed by `show` for the version the finding is about.

A side that does not exist (a file added or deleted) is shown against `/dev/null`. A diff longer than 2000 lines is cut, and the cut is stated: read the rest of the file with the file-reading tool in parts.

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
