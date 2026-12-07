# Reading a Repository with Git

Shared by `project-analysis` (the source copy), `rule-discovery`, `project-bootstrap`, `project-sync`, `rule-audit`, `architecture-review` and `context-audit`. Every copy is identical: change the source in `project-analysis`, then copy it to the others.

A repository can carry its own git configuration in `.git/config` when it was copied or unpacked as a folder (`git clone` does not bring that file along). Some of this configuration runs programs, even for commands that only read. The commands below were tested against such a configuration (git 2.43.0, Linux): use only them.

## Contents

- [Files that may hold secrets](#files-that-may-hold-secrets)
- [First checks](#first-checks)
- [Read the configuration as data](#read-the-configuration-as-data)
- [Allowed commands](#allowed-commands)
- [Never run](#never-run)
- [Reading at a commit](#reading-at-a-commit)
- [Reading the working tree](#reading-the-working-tree)
- [A folder that is not a git repository](#a-folder-that-is-not-a-git-repository)

## Files that may hold secrets

Decide by the file name alone, before any command reads the file. A file whose name matches is never read and never printed, not even one line, not even to check whether it holds a secret, and not even at a commit: no `cat-file -p`, no `head`, `sed` or `grep` on it, no file-reading tool. List it under Skipped, by path only.

```bash
git -c core.quotePath=false ls-tree -r --name-only "$sha" | grep -i -E '(^|/)(\.env(\.[^/]*)?|id_rsa[^/]*|[^/]*\.(pem|key)|[^/]*(credential|secret)[^/]*)$'
```

The names: `.env` and `.env.*`, `*.pem`, `*.key`, `id_rsa*`, and any name containing `credential` or `secret`, in any case. Only `.env.example`, `.env.sample` and `.env.template` may be read, one at a time with `cat-file -p`. Take environment variable names only from those files or from the code that reads them, and report names only, never values.

Every search excludes these files, with these pathspecs after `--`:

```bash
X=(':(exclude,glob,icase)**/.env' ':(exclude,glob,icase)**/.env.*' ':(exclude,glob,icase)**/*.pem' ':(exclude,glob,icase)**/*.key' ':(exclude,glob,icase)**/id_rsa*' ':(exclude,glob,icase)**/*credential*' ':(exclude,glob,icase)**/*secret*')
git -c core.quotePath=false grep -n -I --no-textconv -e '<pattern>' "$sha" -- . "${X[@]}"          # the whole tree
git -c core.quotePath=false grep -n -I --no-textconv -e '<pattern>' "$sha" -- <path> "${X[@]}"     # one folder
```

These also skip `.env.example`: read it on its own if needed.

## First checks

```bash
git -C <dir> rev-parse --show-toplevel
```

| Result | Meaning | What to do |
| --- | --- | --- |
| Prints `<dir>` itself | A repository | Continue |
| Exit 128, "not a git repository" | Not a git repository | See [A folder that is not a git repository](#a-folder-that-is-not-a-git-repository) |
| Exit 128, "dubious ownership" | The folder belongs to another user | Stop and report. Do not add `safe.directory`: that changes the user's global git configuration |
| Prints a parent of `<dir>` | `<dir>` is inside a larger repository | Ask the user: the whole repository, or only `<dir>`. For only `<dir>`, end every listing and search with `-- <path>` |

Then, from the repository root:

```bash
git rev-parse --verify --quiet 'HEAD^{commit}'   # prints the commit; exit 1 means no commit yet
git rev-parse --is-shallow-repository             # "true": history is cut short, but every tree is complete
```

## Read the configuration as data

Before any other command:

```bash
git config --list --show-scope --show-origin --name-only | awk '$1 == "local" || $1 == "worktree"'
ls "$(git rev-parse --git-path hooks)"
```

The first command prints the scope, the file and the name of each setting that came with the repository (scope `local` or `worktree`, including files they include), and never a value. A value can hold a password or a command, for example a `credential.helper` that prints a token, so never print one: no `git config --get`, no `--list` without `--name-only`, no reading `.git/config` or an included file with any tool.

Report each of these keys that appears, by name and file only, because they run a program or change where git reads:

`core.fsmonitor`, `core.hooksPath`, `filter.*`, `diff.external`, `diff.*.textconv`, `diff.*.command`, `merge.*.driver`, `core.pager`, `pager.*`, `core.editor`, `core.sshCommand`, `core.askPass`, `credential.helper`, `credential.*.helper`, `gpg.program`, `gpg.*.program`, `log.showSignature`, `core.worktree`, `include.*`, `includeIf.*`, and every `alias.*`.

Also report every file in the hooks folder that does not end in `.sample`, by name.

Do not remove or change any of them. They do not stop the reading, because the allowed commands do not trigger them. A `filter.*` key does decide whether uncommitted changes can be checked (see the table below).

## Allowed commands

Add `-c core.quotePath=false` to every command that prints paths, so that non-ASCII names are not quoted.

| Purpose | Command |
| --- | --- |
| Check a commit exists | `git rev-parse --verify --quiet '<rev>^{commit}'` |
| Date of a commit | `git log -1 --no-show-signature --format=%cI <sha>` |
| Is one commit an ancestor of another | `git merge-base --is-ancestor <a> <b>` (exit 0: yes, 1: no) |
| List files at a commit | `git -c core.quotePath=false ls-tree -r -l --full-tree <sha>`, optionally `-- <path>` |
| Read a file at a commit | `git cat-file -p <sha>:<path>`. Size in bytes: `git cat-file -s <sha>:<path>` |
| Search at a commit | `git -c core.quotePath=false grep -n -I --no-textconv -e '<pattern>' <sha> -- . "${X[@]}"`, or `-- <path> "${X[@]}"`: always with the excludes of [Files that may hold secrets](#files-that-may-hold-secrets) |
| Files matching a glob at a commit | `git -c core.quotePath=false grep -l --no-textconv -e '' <sha> -- ':(glob)<glob>'`. It misses empty files: when it finds nothing, list the folder before the first wildcard with `ls-tree -r --name-only <sha> -- <folder>/`; if that is empty too, nothing matches |
| Files changed between two commits | `git -c core.quotePath=false diff --name-status -M --no-ext-diff --no-textconv <a> <b>` |
| How one file changed between two commits | `diff <(git cat-file -p "<a>:<path>") <(git cat-file -p "<b>:<path>")`: compares the raw blobs, so no filter or `diff.external` runs |
| List working-tree files | `git -c core.fsmonitor=false -c core.hooksPath=/dev/null -c core.quotePath=false ls-files --cached --others --exclude-standard` |
| Files matching a glob in the working tree | The working-tree listing command above, followed by `-- ':(glob)<glob>'` |
| List ignored folders | `git -c core.fsmonitor=false -c core.hooksPath=/dev/null -c core.quotePath=false ls-files --others --ignored --exclude-standard --directory` |
| List uncommitted changes | `git -c core.fsmonitor=false -c core.hooksPath=/dev/null -c core.quotePath=false status --porcelain`, **only if** no `filter.*` key was found. Otherwise say: "Uncommitted changes were not checked: checking them would run the filter `<key>`." |

## Never run

- `git status` or `git diff` against the working tree when a `filter.*` key is set: the `clean` filter may run.
- `git diff` that prints file contents (without `--name-status` or `--name-only`): it runs `diff.external` and filters.
- `git show`, `git log -p` (or `--patch`, `-u`), `git whatchanged -p`: they print file contents through textconv and `diff.external`, and can print a file that holds secrets. Read one file with `cat-file -p`; compare two versions with the `diff <(git cat-file -p …)` form above.
- `git config --get`, `git config --list` without `--name-only`, or reading `.git/config`: they print values, which can hold credentials.
- `git log` without `--no-show-signature`: on a signed commit it runs `gpg.program`.
- Any command on a file named in [Files that may hold secrets](#files-that-may-hold-secrets), or a search without its excludes.
- `git ls-files`, `git status`, or `git grep` without a commit, without `-c core.fsmonitor=false -c core.hooksPath=/dev/null`: they run `core.fsmonitor` and hooks.
- `git worktree add`, `checkout`, `switch`, `restore`, `stash`, `reset`, `clean`, `submodule`, `fetch`, `pull`, or any command that writes. `worktree add` runs `core.fsmonitor` and `smudge` even with hooks turned off.
- A git alias.
- `git config` with any value: never change the configuration.

## Reading at a commit

Keep the full listing in a temporary file outside the repository, and put only summaries into the context. A large repository lists thousands of files.

```bash
tree_file="$(mktemp)"
git -c core.quotePath=false ls-tree -r -l --full-tree "$sha" > "$tree_file"
wc -l < "$tree_file"                                                        # number of entries
cut -f2 "$tree_file" | awk -F/ '{print (NF > 1 ? $1 "/" : $1)}' | sort | uniq -c | sort -rn | head -40   # files per top-level entry
cut -f2 "$tree_file" | awk -F/ -v d="<folder>" '$1 == d && NF > 2 {print $2 "/"}' | sort | uniq -c | sort -rn | head -40   # inside one folder
cut -f2 "$tree_file" | awk -F/ '{print $NF}' | grep -o '\.[^.]*$' | sort | uniq -c | sort -rn | head -15   # file extensions
awk '$2 == "blob" && $4 > 1048576 {print $4, $0}' "$tree_file" | cut -f2  # files over 1 MB
```

Read a file with line numbers: `git cat-file -p "$sha:<path>" | cat -n`. Remove the temporary files at the end.

Special entries in the listing:

- **Mode `120000`, a symlink:** `cat-file` prints the path it points to and does not follow it. Record the target; do not read it.
- **Mode `160000`, a submodule:** list it; it cannot be read from this repository.
- **A blob whose first line is `version https://git-lfs`:** a pointer to a file stored elsewhere. Say that its content is not in the repository.

Before reading any file, check its name against [Files that may hold secrets](#files-that-may-hold-secrets).

## Reading the working tree

Only when no commit is given and the calling skill allows it. List the files with the working-tree command in the table above. Read them with the agent's file-reading tool, not with git, and never open a file named in [Files that may hold secrets](#files-that-may-hold-secrets). Before reading a symlink, check that it points inside the repository; if it does not, skip it. Say in the result that it describes the working tree and is not tied to a commit.

## A folder that is not a git repository

List the files without following symlinks:

```bash
find <dir> -type f -not -path '*/.git/*' -not -path '*/node_modules/*'
find <dir> -type l          # symlinks: read only those that point inside <dir>
```

Read the root `.gitignore`, if any, as data, and skip the paths it names. Never open a file named in [Files that may hold secrets](#files-that-may-hold-secrets). Say in the result that the folder is not a git repository, that the result is not tied to a commit, and that `.gitignore` was applied only partly.
