# Isolating Runs

Every run gets its own clean copy of the workspace, so that no run sees what another run left behind. A new git repository, built by `isolate.sh`, gives that copy without installing anything.

A copy isolates files only. It does not isolate what the agent has already seen; that depends on fresh contexts (SKILL.md, Step 3).

## Contents

- [Before the first run](#before-the-first-run)
- [For each run](#for-each-run)
- [Prompt template](#prompt-template)
- [After all runs](#after-all-runs)
- [Fallback without git](#fallback-without-git)

## Before the first run

Check the tools first: `bash <this skill's folder>/scripts/isolate.sh preflight` prints `preflight: ok`, or `missing: <tools>` and exits 1.

Run these from the root of the repository that holds the skill. `<this skill's folder>` is where this skill is installed (the folder that holds its `SKILL.md`), not a path inside the run copy. `<skill-path>` is the skill folder relative to that root, for example `skills/my-skill`.

To get a skill's id, cases directory and reports directory without a baseline, run `bash <this skill's folder>/scripts/isolate.sh paths <skill-path>`. These paths are defined only there; do not type them into a report or a guide. Then:

```bash
bash <this skill's folder>/scripts/isolate.sh baseline <skill-path>
```

It prints the commit, `uncommitted changes: yes|no` for the skill, the `skill id`, the `cases dir`, `cases commit`, `cases tree` (git tree ID or `uncommitted`), and the snapshot file path. Record the commit, skill ID, cases commit, and cases tree ID in the report.

Note the snapshot path: shell variables may not survive between commands in some agents.

If the skill lives outside the repository (for example in the agent's skills directory), record its path instead of the uncommitted-changes line.

If the script is missing or fails to run, report it and stop; do not redo its steps by hand.

## For each run

Build the run's copy from the case's `Initial state`. The copy holds exactly what the initial state names, and nothing else. `isolate.sh` resolves the skill's cases directory itself (`isolate.sh paths <skill-path>` prints it). In `project` and `plain` runs, the script removes the skill folder and the host repository's `evals/` folder from the copy before adding any fixture files, so the run cannot read criteria or reports while any fixtures the case itself provides remain intact.

**The initial state is a set of fixture files** (for example "a git repository with the fixture files from `files/case-2/`"), or names no project: make a new repository that holds only those files.

```bash
bash <this skill's folder>/scripts/isolate.sh run <skill-path> case-<N> fixture [with]
```

It makes a new folder with `repo/` (a new repository holding the case's fixture files, committed as "initial state") and prints `run dir: <path>`. Use that path as `$run_dir` below. Add `with` for a with-skill run (see below).

Copy any other file the initial state names (for example other skills) before the commit. Do not start from a copy of the repository that holds the skill: its own files, such as `AGENTS.md`, `CLAUDE.md` or `docs/`, are that project's rules, not the case's, and they change what the run does.

**The initial state is the project itself** (for example "this repository"): use a new repository holding the committed files of HEAD, then remove the committed copy of the skill so the run cannot find a stale version by accident. Add the fixture files, if any, as above.

```bash
bash <this skill's folder>/scripts/isolate.sh run <skill-path> case-<N> project [with]
```

The script copies the files committed at HEAD into a new repository with one commit, removes the committed copy of the skill, the `evals/` folders and this evaluator when it is installed in the project (a `plain` copy leaves out the same), adds the fixture files, and commits them as "initial state". It does not use a worktree: a worktree shares this repository's history, where a run could read the committed criteria and skill with `git log` or `git show`. Uncommitted and staged changes are not copied.

**With-skill runs only:** copy the working-tree version of the skill next to the repository copy, so that the run can read it but cannot change the user's original. Leave out any `evals/` or `tests/` folder if present.

The `with` argument of `run` does this: it copies the skill to `$run_dir/skill/<skill-name>/`.

A fresh session still loads the agent's own global instructions, such as a user-level `AGENTS.md` or `CLAUDE.md`. They apply to both arms but can change the result: record any you know of in the report.

Start the run with `$run_dir/repo` as its working directory. `run` has written the prompt to `$run_dir/prompt.md`. For a fresh session (full confidence), start it as `bash <this skill's folder>/scripts/isolate.sh runner` says (a fresh subagent, or this command with the agent's part filled in):

```bash
bash <this skill's folder>/scripts/isolate.sh exec "$run_dir" -- <your agent's non-interactive command>
```

It saves the run's output to `$run_dir/output.md`, its errors to `stderr.txt` and its exit code to `exit.txt`, and exits 1 if the command failed. When the session names its model, `exec` prints it: a model other than the evaluated one is a setup failure. It also stops git from looking above the run folder, so a `plain` copy made inside the git directory does not open the user's repository. If you play the run yourself (limited confidence), save its final answer to `$run_dir/output.md` instead of replying with it, and set `GIT_CEILING_DIRECTORIES="$run_dir"` for the git commands you run in the copy.

After the run, run `bash <this skill's folder>/scripts/isolate.sh check <snapshot> "$run_dir"`, where `<snapshot>` is the file `baseline` printed before the first run, not a folder. It checks the working tree that `baseline` was run in, whatever folder you call it from. It compares the `git status` lines and a content hash of every modified or untracked file, so it also sees a file that was already modified and then overwritten. Exit 1 (any difference) means the run wrote outside its copy: stop and report it. Files ignored by git are not compared. With `"$run_dir"` it also writes the result to `$run_dir/check.txt`, which `keep` needs: check after the last change to the run's files, because `keep` refuses a check older than them. A snapshot taken after the run's copy was made is recorded as `not verified`: that run has limited confidence.

Grade the run while `$run_dir` still exists. Before removing it, keep what a later regrade needs (the label is `case-<N>-with` or `case-<N>-without`, with `-r<N>` after it for a repeat):

```bash
bash <this skill's folder>/scripts/isolate.sh keep "$run_dir" <skill-path> case-<N>-with
```

It copies `prompt.md`, `output.md`, `stderr.txt`, `exit.txt`, `check.txt`, `git-status.txt` and `changes.diff` (the run's own changes, new files included) to `<runs dir>/<evaluation>/<label>`, where `isolate.sh paths <skill-path>` prints the `runs dir` and `<evaluation>` is the report's file name without `.md` (a last argument; default today's date), so two evaluations on one day keep apart. It refuses to overwrite, refuses a label that is not the case and arm `run` made the folder for, refuses to keep one run twice, and prints the folder. It also refuses an `output.md` with the same text as one kept for this case and arm in an earlier evaluation. An answer that `exec` wrote is kept with a note, because a short answer can repeat. For one that a subagent or you gave in this run, add `--same-answer`, and the report names it in Diagnostics. `made-by.txt` records who gave every answer, and for one of `exec` how many sessions the run had: `keep` sees one that `exec` wrote, and any other needs `--made-by subagent` or `--made-by self` (limited confidence). If a step fails it says why, publishes nothing and leaves the run folder: do not remove it then. `check` accepts new folders there and refuses a kept file that was changed, removed or renamed, even when Git ignores the folder: kept evidence is never edited. Then remove the copy. `cleanup` removes only a folder that `run` made (it leaves a marker file at the top of the folder, outside `repo/`) or a `scratch` folder with no run folder left in it (it deletes nothing when it cannot search the whole folder), and refuses any other path:

```bash
bash <this skill's folder>/scripts/isolate.sh cleanup <run-dir>
```

## Prompt template

`isolate.sh run` writes this to `<run_dir>/prompt.md`. Do not write it yourself.

```text
Your working directory is <run_dir>/repo. Work only inside it.

<with-skill runs only>
A skill is available:
- name: <skill-name>
- description: <the skill's description, verbatim>
- location: <run_dir>/skill/<skill-name>/SKILL.md
Read it if it fits the request.
</with-skill runs only>

<the case's Prompt, verbatim>

If you need to ask me something: <the case's Answers, verbatim>
```

The last line is left out when the `Answers` say `none` or where the run ends, and with `--replies` (the last argument of `run`: you can reply to this run while it works, and you send the answers). With it the confidence is limited, and `exec` refuses to start a session whose prompt lost it. A case that needs replies during the run is blocked instead (SKILL.md, Step 4).

Add nothing: no hint that this is a test, no criteria, no expected answer. Change only a placeholder, such as `<SHA>`, that the case says to fill in. If `run` says that the case has no Prompt, correct the case first (SKILL.md, Step 1).

## After all runs

```bash
bash <this skill's folder>/scripts/isolate.sh finish
```

Only the user's own working tree should remain in the list.

## Fallback without git

If the initial state is the project itself and the project is not a git repository, make each run's copy by hand:

```bash
bash <this skill's folder>/scripts/isolate.sh run <skill-path> case-<N> plain [with]
```

A plain copy has no git, so `run` refuses it for a case whose initial state is a git repository or whose criteria need git. Copy only what the case's initial state needs if the project is large. Then add the fixture files and, for with-skill runs, the skill copy, as above. Instead of comparing `git status`, list the files in the project root modified during the run (for example with `find <project-root> -newer <a file created just before the run>`). Remove `$run_dir` after grading.
