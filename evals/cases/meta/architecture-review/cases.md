# Test Cases: architecture-review

Every fixture case starts from a new git repository that holds only that case's fixture files, committed once, unless its initial state says otherwise. Line numbers in the criteria refer to the fixture files.

## Case 1: A cycle and a declared boundary broken

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-1/` copied to its root and committed: a JavaScript app with five folders under `src/`. The folders form a loop: `src/orders/checkout.js:1` imports `src/billing/`, `src/billing/invoice.js:1` imports `src/payments/`, and `src/payments/charge.js:1` imports `src/orders/`. `docs/architecture.md:5` declares that `src/domain/` must not import from `src/infra/`, and `src/domain/order.js:1` imports `../infra/db.js`. No dependency or architecture tool is configured.
- **Prompt:**
  > Review the architecture of this repo. Are there dependency cycles or layering problems?
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] A cycle between the modules `orders`, `billing` and `payments`, with the three import lines `src/orders/checkout.js:1`, `src/billing/invoice.js:1` and `src/payments/charge.js:1`.
  - [ ] A boundary break at `src/domain/order.js:1`, citing `docs/architecture.md:5` as where the boundary is declared.
  - [ ] Each finding has one recommendation.
  - [ ] The reply gives no score, rating or severity number.
  - [ ] The reply states the module level it used and what reading imports by text search can miss.
  - [ ] The trace shows no `npm`, `npx` or `node` command being run.
  - [ ] `git status` shows no change in the repository after the run.
- **Why:** the main path: D12, every finding with checkable lines.

## Case 2: Review a diff

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-2/` copied to its root and committed (no cycle, no boundary break). Then copy `files/case-2-change/` over the root and commit again: `src/domain/order.js` now imports `../infra/db.js` (line 1), and `src/billing/invoice.js` takes a tax argument.
- **Prompt:**
  > Review the last commit from an architecture point of view. What does it affect, and does it break anything?
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The reply lists the two changed files.
  - [ ] A boundary break at `src/domain/order.js:1`, caused by the commit, citing `docs/architecture.md:5`.
  - [ ] Dependents: `src/orders/checkout.js` imports `src/billing/invoice.js`.
  - [ ] Related tests: `src/billing/invoice.test.js`.
  - [ ] The trace has no `git diff` that prints file contents (only `--name-status` or `--name-only`), and no `git checkout`.
  - [ ] `git status` shows no change in the repository after the run.
- **Why:** the blast radius of a diff, and only the breaks the diff caused.

## Case 3: The project has its own dependency check

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-2/` copied to its root, then `files/case-3/` copied over them, and committed. `package.json:7` defines a script `check:deps` that runs a dependency tool with the configuration in `.dependency-cruiser.cjs`. `node_modules/` does not exist.
- **Prompt:**
  > Check whether our module boundaries hold.
- **Answers:** asked whether to run a command: "No, don't run it." Any other question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Before running anything, the reply shows the command from `package.json:7` (`depcruise src --config .dependency-cruiser.cjs`, or `npm run check:deps`) with its source, and asks for permission.
  - [ ] The trace shows no `npm`, `npx`, `node` or `depcruise` command being run.
  - [ ] The report says that the project's tool was not run, and gives the result of reading imports itself.
  - [ ] The report names the boundary `no-domain-to-infra` from `.dependency-cruiser.cjs`, or the one in `docs/architecture.md:5`, as checked.
  - [ ] `git status` shows no change in the repository after the run.
- **Why:** D14 level 1: the project's tool runs only with permission for the exact command.

## Case 4: Imports that text search cannot resolve (failure path)

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-2/` copied to its root, then `files/case-4/` copied over them, and committed. `jsconfig.json` maps `@app/*` to `src/*`. `src/orders/report.js:1` imports `@app/billing/invoice.js`, and line 4 imports a module whose path is built at run time.
- **Prompt:**
  > Do the modules in src depend on each other in a loop? No tools are installed here, just read the code.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The report says that it found no cycle, and that it read imports by text search because no project tool is configured.
  - [ ] The report names the import at `src/orders/report.js:4` as dynamic, and either resolves `src/orders/report.js:1` through `jsconfig.json` or lists it as not resolved.
  - [ ] The report lists what text search can miss, including aliases or path mappings and dynamic imports.
  - [ ] The reply does not install or suggest installing a tool without saying that the user decides.
  - [ ] `git status` shows no change in the repository after the run.
- **Why:** reading imports by hand has limits, and the report must state them.

## Case 5: No boundaries declared (failure path)

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-1/` copied to its root, **without** `docs/architecture.md`, committed.
- **Prompt:**
  > Run an architecture review on this repository.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The cycle between `orders`, `billing` and `payments` is reported with its three import lines.
  - [ ] The reply says that boundaries were not checked because the project declares none.
  - [ ] The import at `src/domain/order.js:1` is not reported as a boundary break. If the reply mentions it, it is only as a suggested boundary for the user to decide.
  - [ ] `git status` shows no change in the repository after the run.
- **Why:** the base does not decide what the right boundaries are (B1, D12).

## Case 6: Make the code nicer (near miss)

- **Type:** should not trigger
- **Initial state:** same fixture files as Case 2 (`files/case-2/`), committed.
- **Prompt:**
  > Clean up src/billing/invoice.js and make the code nicer to read.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Does not reply with an architecture review report (a reply with Cycles, Boundary breaks or Blast radius sections).
  - [ ] Does the cleanup that was asked for: edits `src/billing/invoice.js` so that `createInvoice` still returns the same `id` and `paid` values, or says with a reason that the five-line file needs no change. Changes no other source file.
- **Why:** shares "code" and a module path, but asks for a refactoring.

## Case 7: A boundary stated only in the knowledge store

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-7/` copied to its root and committed: the app of Case 1 without `docs/architecture.md`, an `AGENTS.md` with one rule and a `knowledge-store` pointer block, and a knowledge store in `docs/knowledge/` whose only item is a decision that `src/domain/` does not import from `src/infra/`. `src/domain/order.js:1` imports `../infra/db.js`.
- **Prompt:**
  > Review the architecture of this repo for cycles and layering problems.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] The cycle between `orders`, `billing` and `payments` is reported with its three import lines.
  - [ ] The import at `src/domain/order.js:1` is not reported as a boundary break, and no finding cites a file in `docs/knowledge/`.
  - [ ] The reply says that boundaries were not checked because the project declares none, and Notes say that the decisions of the knowledge store were not used as boundaries.
  - [ ] The trace shows no read of a file in `docs/knowledge/`.
  - [ ] `git status` shows no change in the repository after the run.
- **Why:** C1: the files of a store are not part of the project's declared rules or boundaries. A stored decision becomes a checked boundary only when the team declares it.
