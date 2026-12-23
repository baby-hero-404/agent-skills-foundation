# Skill Standard

| | |
| --- | --- |
| Purpose | Supports [VISION](../../docs/VISION.md) section 2 (Layer 1, “standards for writing skills”), section 3 (`core/standards/skill-standard.md`), and section 5 (the success criterion “evolve with new Agent Skills standards”). |
| Source | [Agent Skills Specification](https://agentskills.io/specification), accessed 2026-12-03 |
| Status | **Approved** (2026-12-03; B7 approved 2026-12-08; the note on `evals/` in B4 approved 2026-12-09; the B3 exception for unchanged Adopt skills approved 2026-12-10; B4, B7, and B8 updates for evals relocation approved 2026-12-10; B9 approved 2026-12-16, Phase 2 of the [working-principles OpenSpec](../../docs/openspecs/working-principles/proposal.md); B10 requested by the maintainer 2026-12-23, its wording is waiting for approval) |

The standard has two parts.

- **Part A** restates the Agent Skills specification. The Foundation uses the format defined by that specification. When the specification changes, update only Part A to reflect those changes.
- **Part B** adds Foundation-specific rules. These rules must be consistent with Part A.

This standard applies to every skill in the base, in packs, and in extensions.

## Part A — Agent Skills specification

### A1. Directory structure

```text
skill-name/
├── SKILL.md       # Required (metadata and instructions)
├── scripts/       # Optional (executable code)
├── references/    # Optional (reference material)
└── assets/        # Optional (templates, images, and data)
```

`SKILL.md` begins with YAML frontmatter followed by a Markdown body.

### A2. Frontmatter

| Field | Required | Constraints |
| --- | --- | --- |
| `name` | Yes | 1–64 characters. Use only lowercase letters `a-z`, digits `0-9`, and hyphens (`-`). The name must begin and end with a letter or digit and must not contain consecutive hyphens (`--`). **The name must match the directory name.** |
| `description` | Yes | 1–1024 characters. State **what the skill does** and **when to use it**. Include keywords that help an agent recognize relevant tasks. |
| `license` | No | The name of the license or the name of the bundled license file. |
| `compatibility` | No | 1–500 characters. Include this field only if the skill has specific environment requirements, such as installed software or network access. |
| `metadata` | No | A mapping whose keys and values are strings. |
| `allowed-tools` | No | A space-separated list of permitted tools. This field is experimental, and support varies by agent. |

The examples below illustrate what makes a description specific enough to use.

```yaml
# Good
description: Extracts text and tables from PDF files, fills PDF forms, and merges multiple PDFs. Use when working with PDF documents or when the user mentions PDFs, forms, or document extraction.
# Too vague
description: Helps with PDFs.
```

### A3. Progressive disclosure

| Layer | When the agent loads it | Guideline |
| --- | --- | --- |
| Metadata (`name` and `description`) | At startup, for every skill | About 100 tokens per skill |
| Body of `SKILL.md` | When the skill is activated | Aim for fewer than 5,000 tokens and **fewer than 500 lines** |
| `scripts/`, `references/`, `assets/` | When a step requires a resource | Keep each file focused on one topic |

Move lengthy material into `references/`.

### A4. File references

- Use paths relative to the skill directory, such as `references/REFERENCE.md`.
- Keep references one level deep from `SKILL.md`. Avoid chains of nested references.

## Part B — Foundation-specific rules

| # | Rule | Rationale (VISION) |
| --- | --- | --- |
| B1 | **Keep base skills free of personalization.** Personal preferences, preferred technology lists, individual conventions, and domain-specific knowledge belong in extensions. | “The base contains no personalization.” |
| B2 | **Give each skill one job.** Its description must be clear enough for an agent to distinguish it from other skills in the same system. | Section 4 calls for detecting duplication through `skill-audit`. |
| B3 | **Record the version in `metadata`.** Every skill must have a `metadata.version` field. For a skill adopted or adapted from a published skill, also record the source URL and commit in `metadata.origin` and retain the original `license`. **Exception (approved by the maintainer, 2026-12-10):** an Adopt skill kept byte-for-byte as published does not get these fields in `SKILL.md`, because editing the folder would break its checksum. Its row in the pack's `pins.md` (repository, commit, license, sha256) is the single source of truth for version, origin and license, and the pinned commit is its version. Any edit to the folder makes it an Adapt skill, which follows the rule above. | Section 5 calls for published skills to be replaceable and updatable. |
| B4 | **Provide at least three test cases per skill**, in `evals/cases/<namespace>/<skill-name>/cases.md` from the repository root, outside the skill folder, in the [test case format](#b4-test-case-format). At least one case should trigger the skill and at least one should not. Every case has an initial state, a prompt and criteria for the expected output. | Layer 1 includes validation and evaluation. The core aim is to develop “high-quality skills.” |
| B5 | **Write skills in English.** This includes the frontmatter, the body of `SKILL.md`, and bundled resources. Foundation development documentation in `docs/` is written in Vietnamese. | Section 5 calls for reuse across users and agents. |
| B6 | **Every skill must pass `skills-ref validate`**, the specification’s official validation tool. Before installing the tool, review its version, license, and source as you would for any dependency. Install it in an isolated environment. [skills-ref](https://github.com/agentskills/agentskills/tree/main/skills-ref) | Part A adopts the specification as the standard. The tool automates the conformance check. |
| B7 | **Put deterministic steps in `scripts/`.** A step whose result must be exact (checksums, locks, parsing, pattern matching, writing several files in order) is a script in `scripts/`, run with one command. `SKILL.md` and `references/` say which command to run and what each exit status means; they hold no code for the agent to type again, and a code sample in Markdown is at most two lines. See [B7. Scripts](#b7-scripts). | Layer 1 aims at “high-quality skills”: an agent that retypes code from Markdown needs many more shell calls and tokens, skips steps, and can carry a hidden bug (2026-12-08 evaluation of the Memory & Knowledge skills). |
| B8 | **Keep skill names unique within a repository, and keep the skill folder self-contained.** Two skills in one repository must not have the same `name`. A skill folder holds only `SKILL.md`, `references/`, `scripts/`, `assets/` and licence files, and no file in it refers to a path outside the folder. `make validate` checks both. | Layer 1 requires self-contained, reusable skills; adapters install skills flat by name into an agent's directory and refuse duplicate names. |
| B9 | **Carry the working principles as steps.** A skill with a step that writes, runs, installs or sends something has: (a) a step that reads the current state before its first write; (b) a final check that names the evidence to show (a command and its output, or a path and line); (c) the situations in which it stops and asks: at least everything Safety Policies P2–P4 cover (a dependency, a command that did not come from the user, an effect outside the workspace, a secret, an action that cannot be undone). A skill that creates a file, skill, tool or dependency first looks for an existing one. A read-only skill needs only (b). An Adopt skill kept unchanged (B3 exception) is exempt, because editing it breaks its checksum. The skill states each part in its own words and does not link to `core/policies/` (B8). | [Working Principles](../policies/working-principles.md) W1–W3 and W6: the agent reads before acting, reuses, claims only what it checked, and asks at the floor. VISION section 6, AI Agent gate (“verifies its own work”). A skill installed without the `working-principles` block still carries these steps. |
| B10 | **Let scripts hold the process, and the agent the judgment.** When steps must happen in a fixed order, survive a lost context, or be checked before the next one starts, prefer a script that enforces them to more instructions. Use the lightest form that works. This applies when writing a skill and when improving one. See [B10. Process in scripts](#b10-process-in-scripts). | Layer 1 aims at “high-quality skills”: an agent can forget or skip a written step. In `skill-evaluator`, rewording left the same two cases failing from 0.18.4 to 0.18.6; with a script that prints one step at a time (0.20.0) both passed 3 of 3 runs. The evidence is one skill and few runs, and the later runs also used a higher reasoning effort. |

### B4. Test case format

The cases and their fixture files live outside the skill folder, in `evals/cases/<namespace>/<skill-name>/` from the repository root. The namespace comes from the folder: `skills/<name>` is `meta`, `packs/<pack>/<name>` is `<pack>`, and a skill in an extension or example is named after that extension or example (for example the skill `handoff` in pack `general` has `evals/cases/general/handoff/`). Fixture files for a case, if any, live in `files/case-<N>/` next to `cases.md`. `skill-evaluator` ships a copy of this format in `references/case-format.md`; if the two differ, this section wins.

```markdown
# Test Cases: <skill-name>

## Case 1: <short name>

- **Type:** should trigger | should not trigger
- **Initial state:** <what exists before the run>. Optional fixture files in `files/case-1/`.
- **Prompt:**
  > <the user's message, verbatim>
- **Answers:** <fixed replies to the questions the skill is expected to ask>. Any other question about the task: "Your choice."
- **Criteria:** every item must pass.
  - [ ] <a statement another person can check from the output>
- **Why:** <optional: what this case tests>
```

Rules:

- A should-not-trigger case is a near miss: a request that shares words or topics with the skill but needs something else.
- Every case has `Initial state`, `Prompt` and `Criteria`. Add `Answers` when the skill asks the user something.
- A question asking for a new task is outside the case: end the run without replying. A catch-all in `Answers` only covers questions about the task.
- The `Initial state` lists everything the run starts with. A run starts from those files only, so a case that needs a project file, such as its `AGENTS.md`, names it.
- Should-not-trigger cases have criteria too, stating what must not happen. Example: “Does not create a `SKILL.md`.”
- Every criterion can be checked by reading the output, the files, or the execution trace. A criterion about running something is checked against the command and its real output.

**Test cases are a Foundation extension of A1, not part of the specification.** The specification lists `scripts/`, `references/` and `assets/`. The cases and fixtures are kept out of the skill folder, in `evals/cases/<namespace>/<skill-name>/`, so that the folder holds only what a user installs and reviews, and so that an installed copy never contains the criteria. A copy install and a symlink install of the same skill therefore show the same content. Cases that cover several skills together live in `evals/workflows/<name>/`. Saved reports live in `evals/reports/`, apart from the cases. A skill never depends at runtime on the cases, the tests or the development tooling of its repository; the evaluation and test infrastructure may depend on skills, not the reverse. The same layout applies to a skill in any repository, counted from that repository's root. If the specification later defines a place for evaluation files, move to it and update this section.

Evaluation reports are not part of the skill. They are saved at `evals/reports/<namespace>/<skill-name>/<YYYY-MM-DD>.md` from the repository root. If a report for that date already exists, add a short label after the date, such as `<YYYY-MM-DD>-rerun.md`. A report is never overwritten. Moving saved reports to a new location when the layout changes is allowed; the content of a report is not edited.

See the [skill evaluation guide](../../docs/guides/skill-evaluation.md) for preparing a baseline, running isolated comparisons, and recording evidence.

### B7. Scripts

- A script reads and writes only the paths it is given, never uses the network, and needs nothing beyond the tools it names at its top (for example bash, coreutils and git). Adding any other dependency follows the review in B6.
- A script shared by several skills has one source copy; every other copy is identical, checked with `sha256sum`. The source skill says where the copies are.
- Every script has tests of its success and failure paths, in `tests/<path of the skill folder>/<script-name>.test.sh` (for example `tests/skills/skill-evaluator/isolate.test.sh`) of the skill that holds the source copy, runnable with one command. They run in a temporary folder and find the script from the repository root.
- Templates of file formats (frontmatter, a table to fill in, a journal form) are not code and may be longer.
- The skill says what to do when the script is missing or fails to run (report it and stop), and never asks the agent to redo the script's steps by hand.

### B10. Process in scripts

Choose the first form that is enough:

| The skill needs | Form |
| --- | --- |
| A judgment (what matters, what a text means, whether a result is good) | An instruction with its reason. Never a script. |
| An exact result | A helper script (B7). |
| A result that must be right before work goes on | A script that checks it, refuses it, and says what is wrong and how to correct it. |
| Several steps in a fixed order, or state that must outlive the agent's context | A script that drives them: `start` once, then `next`, which does the mechanical work and prints one step for the agent. |

- **A driver step** says what to decide, shows only the material for that decision, and names the exact command that continues. State is kept in files, so `next` also works after the context is lost.
- **Gates come before the costly or irreversible action**, not in a review afterwards. At a stop point of B9 the script prints the question for the user and ends; it never answers it.
- **The script builds what follows from recorded answers** (counts, tables, a verdict, a report), and refuses an answer it can show to be wrong, such as a quote that is not in the file.
- **What a script cannot check stays visible.** Print the ready-made line for the agent to use, and say in the skill that it is not checked.
- **When improving a skill**, first check that the instruction was loaded and clear. If it was, and the agent skipped it in more than one run or the same miss came back after a rewording, do not add another sentence: propose the next form in the table. A single miss gets a clearer instruction first, unless repeating it would do harm. Remove the prose the script replaces.
- **Do not add a driver** to a short skill, to steps whose order does not matter, or before a trace shows the need. A new skill starts with a driver only when a skipped or reordered step would do harm or give a false result.
- A new check is first shown to fail on the old behavior. Where traces were saved, replay them through it.

## Checklist

Use this checklist when creating or reviewing a skill. In the future, `skill-creator` and `rule-enforcement` will automate these checks.

- [ ] The skill has a `SKILL.md` file, and its `name` matches the directory name.
- [ ] The `name` meets the constraints in A2.
- [ ] The `description` is 1–1024 characters long and states what the skill does and when to use it.
- [ ] The body of `SKILL.md` is under 500 lines. Lengthy material is in `references/`.
- [ ] All referenced files exist, and all references use relative paths and are only one level deep.
- [ ] Base skills are free of personalization (B1).
- [ ] The skill has `metadata.version`. Skills from external sources also have `metadata.origin` and `license` (B3). An Adopt skill kept unchanged instead has a row in `pins.md` (B3 exception).
- [ ] `evals/cases/<namespace>/<skill-name>/cases.md` has at least three cases in the B4 format, including a should-trigger case and a near-miss should-not-trigger case.
- [ ] The skill is written in English (B5).
- [ ] `skills-ref validate <skill-directory>` runs without errors (B6).
- [ ] Deterministic steps are scripts in `scripts/`, with tests; no code block in `SKILL.md` or `references/` longer than two lines for the agent to retype; shared copies are identical (B7).
- [ ] A skill that writes, runs, installs or sends: it reads the current state before the first write, ends with a check that names its evidence, and says when it stops and asks (at least P2–P4); if it creates something, it first looks for an existing one. A read-only skill: it ends with a check that names its evidence. Adopt skills kept unchanged are exempt (B9).
- [ ] Each ordered, stateful or must-be-checked step uses the lightest form in the B10 table; judgment stays with the agent; no prose repeats what a script enforces (B10).

### Using `skills-ref`

| | |
| --- | --- |
| Version | `skills-ref` 0.1.0, pinned to commit `83021e2be457a9b6679148719c1f6074f0ad975e` of `agentskills/agentskills` (Apache-2.0). The authors mark it as a demonstration library, not for production use. |
| Dependencies | Locked by the upstream `uv.lock`: `click` 8.3.1, `strictyaml` 1.7.3, `python-dateutil` 2.9.0.post0, `six` 1.17.0. |
| Install | `git clone --depth 1 https://github.com/agentskills/agentskills.git .tools/agentskills`, confirm `HEAD` is the pinned commit, then run `uv sync --frozen --no-dev` in `.tools/agentskills/skills-ref`. `.tools/` is ignored by git. |
| Run | `.tools/agentskills/skills-ref/.venv/bin/skills-ref validate skills/<skill-name>` |
| What it checks | Frontmatter only: `name` format and directory match, `description` and `compatibility` length, and no fields outside A2. |
| What it does not check | Every other checklist item. It also accepts Unicode letters in `name` (for example `phân-tích`), so check the `a-z`, `0-9` and `-` rule in A2 separately. |

## Maintainer decisions (2026-12-03)

| Question | Decision |
| --- | --- |
| What language should skills use? | English (B5). |
| Should skills use `skills-ref validate`? | Yes (B6). Reviewed and installed in step 6b; see [Using `skills-ref`](#using-skills-ref). |
| Should deterministic steps be scripts (B7)? | Yes, approved 2026-12-08, after the evaluation of the Memory & Knowledge skills; first applied in `skills/memory-management/scripts/store.sh`. |
| Should scripts hold the process when writing and improving skills (B10)? | Requested 2026-12-23, after the evaluations of `skill-evaluator` 0.18.4–0.20.0; first applied in `skills/skill-evaluator/scripts/quick.sh`. The wording is waiting for approval. |
| What format should test cases use (B4)? | The format proposed in `docs/research/skill-evaluator-comparison.md` (approved 2026-12-04). The wording of [B4. Test case format](#b4-test-case-format) was approved on 2026-12-04. |
