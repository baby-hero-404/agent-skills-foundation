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

```bash
run_dir="$(mktemp -d)"
git worktree add --detach "$run_dir/repo" HEAD
```

`--detach` creates no branch, so git history is untouched.

Then prepare the copy:

1. **Remove the committed copy of the skill**, if the skill is inside the repository, so the run cannot find a stale version by accident:
   ```bash
   rm -rf "$run_dir/repo/<skill-path>"
   ```
2. **Add the fixture files** named in the case's `Initial state`, if any (usually `evals/files/case-<N>/`):
   ```bash
   cp -R "<skill-path>/evals/files/case-<N>/." "$run_dir/repo/"
   ```
3. **With-skill runs only:** copy the working-tree version of the skill next to the repository copy, so that the run can read it but cannot change the user's original:
   ```bash
   mkdir -p "$run_dir/skill"
   cp -R "<skill-path>" "$run_dir/skill/"
   ```

Start the run with `$run_dir/repo` as its working directory. If you play the run yourself (limited confidence), save its final answer to `$run_dir/output.md` instead of replying with it.

After the run, compare `git status --porcelain` in the user's working tree with the snapshot. Any difference means the run wrote outside its copy: stop and report it.

Grade the run while `$run_dir` still exists, then remove the copy. Only remove directories you created in this evaluation:

```bash
git worktree remove --force "$run_dir/repo"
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

If the project is not a git repository, make each run's copy by hand:

```bash
run_dir="$(mktemp -d)"
mkdir "$run_dir/repo"
cp -R "<project-root>/." "$run_dir/repo/"
```

Copy only what the case's initial state needs if the project is large. Then follow steps 1 to 3 above. Instead of comparing `git status`, list the files in the project root modified during the run (for example with `find <project-root> -newer <a file created just before the run>`). Remove `$run_dir` after grading.
