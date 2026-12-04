# Isolating Runs

Every run gets its own clean copy of the workspace, so that no run sees what another run left behind. A git worktree gives that copy without installing anything.

A worktree isolates files only. It does not isolate what the agent has already seen; that depends on fresh contexts (SKILL.md, Step 3).

## Contents

- [Before the first run](#before-the-first-run)
- [For each run](#for-each-run)
- [Prompt template](#prompt-template)
- [After all runs](#after-all-runs)
- [Fallback without git](#fallback-without-git)

## Before the first run

Run these from the root of the repository that holds the skill. `<skill-path>` is the skill folder relative to that root, for example `skills/my-skill`.

```bash
git rev-parse --short HEAD                  # record in the report
git status --porcelain -- <skill-path>      # any output: "uncommitted changes: yes"
snapshot="$(mktemp)"
git status --porcelain > "$snapshot"        # compare after each run
```

Note the snapshot path: shell variables may not survive between commands in some agents.

If the skill lives outside the repository (for example in the agent's skills directory), skip the second command and record its path instead.

## For each run

Build the run's copy from the case's `Initial state`. The copy holds exactly what the initial state names, and nothing else.

```bash
run_dir="$(mktemp -d)"
```

**The initial state is a set of fixture files** (for example "a git repository with the fixture files from `evals/files/case-2/`"), or names no project: make a new repository that holds only those files.

```bash
mkdir "$run_dir/repo"
git -C "$run_dir/repo" init -q
cp -R "<skill-path>/evals/files/case-<N>/." "$run_dir/repo/"   # if the case has fixture files
git -C "$run_dir/repo" add -A
git -C "$run_dir/repo" -c user.name=eval -c user.email=eval@localhost commit -q --allow-empty -m "initial state"
```

Copy any other file the initial state names (for example other skills) before the commit. Do not start from a copy of the repository that holds the skill: its own files, such as `AGENTS.md`, `CLAUDE.md` or `docs/`, are that project's rules, not the case's, and they change what the run does.

**The initial state is the project itself** (for example "this repository"): use a worktree, then remove the committed copy of the skill so the run cannot find a stale version by accident. Add the fixture files, if any, as above.

```bash
git worktree add --detach "$run_dir/repo" HEAD
rm -rf "$run_dir/repo/<skill-path>"
```

`--detach` creates no branch, so git history is untouched.

**With-skill runs only:** copy the working-tree version of the skill next to the repository copy, so that the run can read it but cannot change the user's original. Leave out its `evals/` folder: it holds the criteria and the fixtures of every case.

```bash
mkdir -p "$run_dir/skill"
cp -R "<skill-path>" "$run_dir/skill/"
rm -rf "$run_dir/skill/<skill-name>/evals"
```

A fresh session still loads the agent's own global instructions, such as a user-level `AGENTS.md` or `CLAUDE.md`. They apply to both arms but can change the result: record any you know of in the report.

Start the run with `$run_dir/repo` as its working directory. If you play the run yourself (limited confidence), save its final answer to `$run_dir/output.md` instead of replying with it.

After the run, compare `git status --porcelain` in the user's working tree with the snapshot. Any difference means the run wrote outside its copy: stop and report it.

Grade the run while `$run_dir` still exists, then remove the copy. Only remove directories you created in this evaluation:

```bash
git worktree remove --force "$run_dir/repo"   # worktree copies only
rm -rf "$run_dir"
```

## Prompt template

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
```

Add nothing else: no hint that this is a test, no criteria, no expected answer. If you cannot reply to the run's questions mid-way, append the case's `Answers` under the line `If you need to ask me something:` and record confidence as limited.

## After all runs

```bash
git worktree prune
git worktree list        # only the user's own working tree should remain
```

## Fallback without git

If the initial state is the project itself and the project is not a git repository, make each run's copy by hand:

```bash
run_dir="$(mktemp -d)"
mkdir "$run_dir/repo"
cp -R "<project-root>/." "$run_dir/repo/"
```

Copy only what the case's initial state needs if the project is large. Then add the fixture files and, for with-skill runs, the skill copy, as above. Instead of comparing `git status`, list the files in the project root modified during the run (for example with `find <project-root> -newer <a file created just before the run>`). Remove `$run_dir` after grading.
