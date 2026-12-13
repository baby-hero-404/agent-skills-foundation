# Example: project context

Run four Foundation skills in a row on a small sample repository, and check what each one produces. The sample has no real content; it is neutral on purpose and is not the project of any trial.

| | |
| --- | --- |
| Serves | [VISION](../../docs/VISION.md) section 3 (`examples/`) and section 5 (Success Criteria 2). Phase 2 of the [examples-and-trial OpenSpec](../../docs/openspecs/examples-and-trial/tasks.md) |
| Status | **Approved** (maintainer, 2026-12-08; Phase 2). The sample repository and `setup.sh` are tested. **The chain was run once on this sample** (Run on Codex CLI 0.175.0 (one run per step, in the evaluation container); the maintainer approved that result on 2026-12-13. Not yet run on Antigravity or Claude Code. See the [trial log](../../docs/research/trials/2026-12-12-m1-2-example-trial.md)). The expected results below come from the skills' own definitions and test cases, and are checked by running it (see [Check the chain](#5-check-the-chain-and-report)) |
| Skills | `project-analysis`, `rule-discovery`, `project-bootstrap`, `knowledge-management` |
| Needs | bash, git, and an agent that has the Foundation skills installed (`supported` agents are in the [compatibility table](../../docs/architecture/cross-agent-compatibility.md)) |

## 1. Make the sample repository

The skills read a repository through git, so the sample files must become a git repository with one commit:

```bash
bash examples/project-context/setup.sh /path/to/sample
```

It prints the commit SHA. Call it `<SHA>`. The folder must be new or empty. `sample-repo/` holds a tiny command-line task list in Python: a `pyproject.toml`, a `Makefile`, `src/tasklist/`, `tests/`, a one-rule `AGENTS.md` and a `CONTRIBUTING.md` with one decision.

## 2. Install the skills into it

```bash
bash adapters/adapter.sh install --agent <agent> --root /path/to/sample --yes
echo '.agents/' >> /path/to/sample/.git/info/exclude   # keep the installed skills out of git status
```

Then open the agent in `/path/to/sample`. Do not commit anything in the sample while you run the chain.

## 3. Run the chain

Give each prompt in order. Each skill is told to ask before it writes; answer as shown.

**If the agent does not start the skill by itself**, name it at the start of the prompt. Codex CLI does this with `$`, for example `$project-analysis` followed by the prompt. Codex gives the model only the skill names, not their descriptions, so a plain question may not start a skill (see [compatibility, section 2.1](../../docs/architecture/cross-agent-compatibility.md#21-giới-hạn-quan-sát-khi-dùng-skill)).

| Step | Prompt | Writes |
| --- | --- | --- |
| 1. `project-analysis` | "What is this repository built with, and how do I test it?" | Nothing |
| 2. `rule-discovery` | "What rules does this repository already have?" | Nothing |
| 3. `project-bootstrap` | "Set up the project context for this repo so agents can work on it." Approve the draft. Say yes to a proposed rule only if it has two real locations as evidence | `docs/project-context.md`, and 3 lines at the end of `AGENTS.md` |
| 4. `knowledge-management` | "Record this decision: we keep tasks in one JSON file, not in a database, because the tool must work with no setup." Approve the item. Say yes to creating the store and to its pointer block | `docs/knowledge/INDEX.md` and one `decision` item, and a pointer block in `AGENTS.md` |

Step 3 runs steps 1 and 2 again by itself. Steps 1 and 2 are there so you can see what each skill finds before anything is written.

## 4. Expected results

Line numbers are those of commit `<SHA>`.

**Step 1, project analysis.** Every finding names a file and line. Run on its own, with no commit given, the skill reads the working tree and says the result is not tied to a commit; in step 3 `project-bootstrap` gives it `<SHA>`. At least:

- Stack: Python 3.11 or newer (`pyproject.toml:5`) and `click` (`pyproject.toml:6`); `pytest` and `ruff` as development dependencies (`pyproject.toml:9`).
- Commands: `make test` (`Makefile:3`, runs `python -m pytest`, `Makefile:4`) and `make lint` (`Makefile:6`, runs `ruff check .`, `Makefile:7`), each marked **not run**.
- Structure: `src/tasklist/` and `tests/`.
- No file of the repository is changed.

**Step 2, rule discovery.** Each rule is a record with a level, a source and evidence. At least:

- A `written` record for "read and write the task file only through `src/tasklist/store.py`", evidence `AGENTS.md:3`. It is the only `written` rule: "run `make test` before you open a pull request" (`CONTRIBUTING.md:3`) is a workflow instruction, already listed as a command in step 1, so it is not required here.
- Any `inferred` rule is only *proposed*, with at least two locations in two files, and is not stored.
- No file is changed.

**Step 3, project bootstrap.** Before writing, the reply shows the draft, the files it will change, and the proposed rules apart from the draft. After you approve:

- `docs/project-context.md` exists with its 12 markers once each, and the anchor block holds `<SHA>` in full.
- The Rules section holds the `written` record above, plus only the inferred rules you approved (Origin `code, inferred and approved <date>`).
- `AGENTS.md` ends with the three lines of the `project-context` pointer block. Its first three lines are unchanged.
- `git status` shows `AGENTS.md` modified and `docs/` new. No commit was made.

**Step 4, knowledge management.**

- `docs/knowledge/INDEX.md` lists one item. The item is a `decision`: the decision as you stated it, the reason you gave, and the rejected option you named (a database). It has the source `conversation <date>` with your words, and trust `user`. No reason or option was invented.
- `AGENTS.md` gets a `knowledge-store` pointer block only because you said yes to it.
- The existing three lines of the `project-context` block are unchanged.

## 5. Check the chain and report

The chain is done when every expected result above is true, and each skill asked before writing. For each step that is not, report the skill, the step and what you saw. That is input for `skill-improvement` (a test case first, then the fix), not a reason to edit the skill in place.

To start again, delete the sample folder and run `setup.sh` into a new one.
