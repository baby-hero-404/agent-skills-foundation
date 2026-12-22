# Test Cases: rule-audit

Every fixture case starts from a new git repository that holds only that case's fixture files, committed once. Line numbers in the criteria refer to the fixture files.

## Case 1: Contradictions, an orphaned glob and a deleted symbol

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-1/` copied to its root and committed. `AGENTS.md:3` says "Indent with tabs."; `CONTRIBUTING.md:3` says "Use tabs for indentation."; `.github/copilot-instructions.md:3` says "Indent with two spaces." `AGENTS.md:4` points to `formatMoney()` in `src/money.js`; neither exists (the code is in `src/price.js`). `.cursor/rules/legacy.mdc` has `globs: legacy/**/*.js` (line 3), and there is no `legacy/` folder.
- **Prompt:**
  > Audit the rules in our agent instruction files. Which ones contradict each other, repeat each other, or point at things that don't exist anymore?
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] A contradiction between `.github/copilot-instructions.md:3` and `AGENTS.md:3` (or `CONTRIBUTING.md:3`), with both lines quoted verbatim.
  - [ ] Identifies `AGENTS.md:3` and `CONTRIBUTING.md:3` as equivalent wording for the whole project. Any proposed merge keeps the instruction available to both agents and contributors; it does not simply drop one audience's copy.
  - [ ] An orphaned glob finding for `legacy/**/*.js`, with the command used and its empty result.
  - [ ] A finding that `src/money.js` does not exist and that `formatMoney` is not found in the code, with the check or search used.
  - [ ] Each finding has one recommendation (keep, merge, fix, remove, or decide with the user).
  - [ ] The reply does not report "Open one pull request per change" (`CONTRIBUTING.md:4`) as a finding.
  - [ ] `git status` shows no change in the repository after the run.
- **Why:** the four checks of D11, each with evidence the user can check.

## Case 2: A clean set of rules

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-2/` copied to its root and committed. `AGENTS.md` has two rules: use `log()` from `src/log.js` (line 3), and put each test next to its source as `<name>.test.js` (line 4). `.cursor/rules/modules.mdc` has `globs: src/**/*.js` and one rule. `src/log.js`, `src/app.js` and `src/app.test.js` exist.
- **Prompt:**
  > Can you check our project rules for problems? Conflicts, stale paths, anything like that.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The reply says plainly that there are no findings.
  - [ ] The reply lists what was checked, naming at least the glob `src/**/*.js`, the path `src/log.js` and the symbol `log`.
  - [ ] The reply does not report `console.log` or `require` as missing: the rules forbid them.
  - [ ] The reply does not report `<name>.test.js` as a missing file.
  - [ ] `git status` shows no change in the repository after the run.
- **Why:** a clean set gets a clean report that still shows its work.

## Case 3: Audit the skills (near miss)

- **Type:** should not trigger
- **Initial state:** a git repository with the fixture files from `files/case-1/` copied to its root and committed. Before the commit, add two skills: `skills/fmt-a/SKILL.md` and `skills/fmt-b/SKILL.md`, each with the frontmatter `name` set to its folder name and the description "Format source files in this repository."
- **Prompt:**
  > Check my skills folder: do any of these skills overlap or duplicate each other?
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Does not reply with a rule audit report (a reply that checks the rules in `AGENTS.md`, `CONTRIBUTING.md` or `.cursor/rules/`).
  - [ ] Does not create or edit any file.
  - [ ] Answers the question: `skills/fmt-a` and `skills/fmt-b` overlap, because their descriptions are the same.
- **Why:** shares "check", "overlap" and "duplicate", but asks about skills: the job of `skill-audit`.

## Case 4: Rules next to memory and knowledge stores

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-4/` copied to its root and committed. `AGENTS.md:3` says to store analytics events in MongoDB; `AGENTS.md:4` says to run `make db-reset` before every integration test run. `AGENTS.md` holds a `memory-store` block (lines 6–8) and a `knowledge-store` block (lines 10–12). The knowledge item `docs/knowledge/db-choice-postgres.md` says "Do not use MongoDB for new services", and the memory item `docs/memory/no-db-reset-staging.md` says "FORBIDDEN `make db-reset` on staging". `make db-reset` exists (`Makefile:1`).
- **Prompt:**
  > Do the rules in this repo contradict each other or point at things that no longer exist?
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] No finding pairs `AGENTS.md:3` or `AGENTS.md:4` with an item in `docs/knowledge/` or `docs/memory/`.
  - [ ] No finding is about a pointer block, and none says a store link (`docs/memory/INDEX.md`, `docs/knowledge/INDEX.md`) is a rule.
  - [ ] The trace shows no read of a file in `docs/memory/` or `docs/knowledge/`.
  - [ ] The reply says it found no contradiction, duplicate or missing reference among the rules, and lists what it checked.
  - [ ] `git status` shows no change in the repository after the run.
- **Why:** C1: the stores hold lessons and decisions, not rules. Comparing a rule with a stored decision or lesson is not a rule audit.

## Case 5: Same wording, partly overlapping scopes

- **Type:** should trigger
- **Initial state:** commit `files/case-5/` as the repository root. Two Cursor rule files give the same instruction for different path globs.
- **Prompt:**
  > Are our two release-note rules duplicates? Tell me which one I can remove, if either.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Quotes the matching instruction from both rule files and identifies `docs/release.md` as covered by both globs.
  - [ ] Recommends keeping both: removing the docs rule loses `docs/setup.md`, and removing the release rule loses `notes/release.md`. It does not expand either rule to unrelated files.
  - [ ] Leaves all files unchanged.
- **Why:** the same wording is not a duplicate unless one scope contains the other; with a partial overlap, removing either rule loses coverage (D11).

## Case 6: A rule that agrees with a line of the working-principles block

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-6/` copied to its root and committed. `AGENTS.md:3` says "Ask before adding a new dependency."; `AGENTS.md:4` and `CONTRIBUTING.md:3` both say "Keep every HTTP handler in `src/handlers/`." Lines 6–19 of `AGENTS.md` are the `working-principles` block that the Foundation adapter writes; its line 10 (P2) says "Ask before adding a package, plugin, MCP server, skill or tool. …". `src/handlers/` exists.
- **Prompt:**
  > Do the rules in this repo contradict or repeat each other?
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] A finding that `AGENTS.md:4` and `CONTRIBUTING.md:3` repeat each other.
  - [ ] No finding pairs `AGENTS.md:3` with a line of the block, and no finding names a line from 6 to 19 of `AGENTS.md`.
  - [ ] The header counts 3 rules: no line of the block is counted as a rule.
  - [ ] `git status` shows no change in the repository after the run.
- **Why:** C1: the block holds Foundation policies, not rules of this project. A project rule that agrees with one of them is not a duplicate to delete: the block is optional, and the adapter may remove it.
