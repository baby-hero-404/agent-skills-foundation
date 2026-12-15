# Check Recipes

Used by `rule-enforcement` at Step 4. Five kinds of rules that a program can judge from files, where each usually fits, and how a failing check should read. Prefer a rule the project's own tools already have over writing new code.

## Kinds of checks

| Kind | Example rule | Usual host | How the check decides |
| --- | --- | --- | --- |
| **Banned pattern** | "Do not call `print` in `src/`"; "no `TODO` without an issue number" | A linter rule the project already runs | A pattern or syntax node is present in a file inside the Scope |
| **Import boundary** | "Handlers must not import the database layer"; "`web/` never imports from `api/internal`"; "no import cycles in `src/`" | An import or architecture linter; otherwise a test that reads imports | An import in a file of one area names a module of a forbidden area |
| **Size limit** | "Rule files stay under 60 lines"; "no function over 80 lines" | The linter's size rule; otherwise a test or a check script | A count of lines, items or bytes exceeds a stated number |
| **Required pair** | "Every module has a test file"; "every migration has a down step" | A test or a check script | A file matching one pattern has no partner matching another |
| **Two places must agree** | "The version in the catalog equals the version in the manifest"; "a status that says PASS links a report of that version" | A test or a check script | A value read from one file differs from a value read from another |

A rule that needs a number the rule does not give ("keep functions short") is not a size limit yet. Ask for the number, or treat the rule as judgment.

## Tools that often have the rule built in

Check first whether the project already runs one of these and only needs a rule turned on or an entry added.

| Ecosystem | Banned pattern | Import boundary | Size limit |
| --- | --- | --- | --- |
| JavaScript, TypeScript | ESLint `no-restricted-syntax`, `no-restricted-globals`, `no-console` | ESLint `no-restricted-imports`; cycles: `import/no-cycle` (eslint-plugin-import), dependency-cruiser `no-circular`, madge; `tsc` finds none | ESLint `max-lines`, `max-lines-per-function` |
| Python | Ruff banned API (`TID251`), `T20` (print) | import-linter contracts; Ruff `TID251` in a per-folder config; cycles: Pylint `cyclic-import` | Pylint `too-many-lines` |
| Go | golangci-lint `forbidigo` | golangci-lint `depguard`; the compiler already rejects package cycles | golangci-lint `funlen` |
| Ruby | RuboCop custom cop or `Style` rules | Packwerk | RuboCop `Metrics/MethodLength`, `Metrics/ClassLength` |
| Java, Kotlin | Checkstyle `IllegalImport`, `RegexpSingleline` | ArchUnit | Checkstyle `FileLength`, `MethodLength` |
| Any language | ast-grep or Semgrep rules; `git grep` in a test | — | `wc -l` in a test |

A built-in rule can ban more than the project's rule. ESLint `no-console` bans every `console` method unless its `allow` option lists the others; a rule against `console.log` alone needs that list, or a rule aimed at `console.log` only (`no-restricted-properties`, `no-restricted-syntax`). Match the rule's content, not the closest rule name.

Rule names and options change between versions: read the project's installed version of the tool, not memory, before writing the config. A tool the project does not have yet is a new dependency: name its licence, its install command, and the files the install writes, and wait for the user's consent.

Required pairs and two-places-must-agree rules rarely have a linter rule. Write them as a test in the project's test runner, or add them to a check script the project already runs.

## Writing a check by hand

- Read only files inside the rule's Scope, and only what the check needs. Use no network.
- List the files to check so that a new file inside the Scope is included and ignored build output is not: for example tracked files plus untracked files that are not ignored. A check that reads only tracked files cannot see a new, uncommitted violation. Exclude generated or vendored paths with an explicit list, each with its reason.
- Resolve imports the way the project's tooling does: path aliases (`paths` in `tsconfig.json`, package roots in Python), index files and re-exports. A check that reads only relative imports misses edges and must say so.
- Report every violation, not only the first, then exit with a failure status.
- Keep the check in the language the project already uses for its tests or scripts. Do not add a second language for one check.
- Give the check a test of its own when it lives in a script: one fixture that passes and one fixture per way to break the rule.

## Failure messages

A failure message lets someone fix the problem without reading the check. One line per violation:

`<file>:<line>: <rule id>: <what was found> (<expected value>); <what to change>`

Examples:

- `src/api/handler.py:42: no-print-in-src: print() call; use the logger`
- `docs/status.md:14: pass-matches-version: PASS for 0.4.6 links a report that grades 0.4.5; rerun the evaluation or change the claim`
- `packages/web/src/page.ts:3: web-not-internal: imports api/internal/db; import from api/public instead`

Name the rule ID from the rule record so the message leads back to the written rule. When a check reads two files, name both.
