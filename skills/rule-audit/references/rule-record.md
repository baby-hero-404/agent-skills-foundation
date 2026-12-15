# Rule Record

A copy of sections R1–R6 of the Foundation rule standard (`core/standards/rule-standard.md`, approved 2026-12-04; R4 changed after the review of 2026-12-04, pending approval), so that the skill works where the standard is not installed. Shared by `rule-discovery`, `project-bootstrap`, `project-sync`, `rule-audit`, `context-audit` and `rule-enforcement`; every copy is identical. When the standard changes, copy the sections again.

A **rule record** describes one rule of one project: what it says, where it applies, what enforces it, and the evidence for it.

## R1. Fields

| Field | Required | Meaning |
| --- | --- | --- |
| ID | Always | A short kebab-case name, unique in the project, such as `no-db-in-handlers`. Never changed after the record is created, even when the wording changes. The ID of a removed record is never given to a different rule. |
| Rule | Always | One sentence in the imperative, checkable by reading code or config: "Do not query the database from a handler", not "keep handlers clean". |
| Scope | Always | `whole project`, or one or more path globs. |
| Level | Always | `enforced`, `written` or `inferred` (R2). |
| Enforced by | `enforced` only | The tool and its rule or key, the config file and line, and **where the tool is run**: a CI step, a pre-commit hook or a script, with file and line. |
| Effective scope | `enforced` only | The globs where the tool actually applies the rule, after overrides and packages that turn it off. |
| Evidence | Always | File and line, or config key, read at the context's anchor commit. An `inferred` rule needs at least two locations in the code. |
| Origin | Always | The file the rule was taken from, or `code` for an `inferred` rule. After approval, R4 adds the approval date. |
| Conflicts with | Only when it applies | The ID of a record that contradicts this one. |

## R2. Levels

- **`enforced`:** a tool checks the rule, and the record shows where the tool is run. A tool configured but never run (no CI step, hook or script calls it) does not enforce anything: that rule is `written`.
- **`written`:** a person wrote the rule down (a rule file such as `AGENTS.md`, a linter config nobody runs, a contributing guide), or approved it (R4). Nothing checks it.
- **`inferred`:** derived from patterns in the code, with at least two locations as evidence. It means **not yet approved**. An `inferred` record is only ever shown to the user as a proposal. It is never written to the project context.

The level answers "what makes this rule hold". The origin answers "where the rule came from". Keep the two apart.

## R3. Splitting a record

A written rule and a tool that checks it become one `enforced` record only when the rule's Scope lies inside the tool's Effective scope. Otherwise, split them:

- one `enforced` record for the part inside the Effective scope;
- one `written` record for the rest, with its own ID.

Example: `AGENTS.md` says "no `any` type" for the whole project, ESLint enables the rule in `packages/api/**`, and `packages/web/` turns it off. That gives two records: `no-explicit-any-api` (`enforced`, `packages/api/**`) and `no-explicit-any` (`written`, whole project except `packages/api/**`).

## R4. Lifecycle

| Change | What happens to the record |
| --- | --- |
| The user approves an `inferred` rule | Level becomes `written`. Origin becomes `code, inferred and approved <YYYY-MM-DD>`. The evidence stays. |
| The user rejects an `inferred` rule | Nothing is written. |
| A tool starts enforcing a `written` rule | Level becomes `enforced`, with Enforced by and Effective scope. Split it if R3 requires. |
| The tool stops running, but its config remains | Level goes back to `written`: the config still states the rule. |
| Every source of the rule is removed (rule file lines, config) | The record is removed. |
| The evidence no longer holds at a new anchor commit: a cited file or line is gone, or its content no longer states the rule or shows the pattern. Read the content again; a file that still exists is not evidence by itself | The record is removed or updated in the same write as the new anchor. A removed ID is not reused. |

Approval is per rule. Approving the Stack, Commands or Structure of a context does not approve any `inferred` rule.

## R5. Conflicts

When two sources contradict each other, for example `AGENTS.md` says "tabs" and the formatter config says "spaces", record both. Quote each source in its Evidence, and point each record at the other in Conflicts with. Do not choose one: the user does. `rule-audit` reports every pair.

## R6. Markdown form

One record is a list item. The first line holds ID, Level, Scope and the rule. The other fields follow on lines indented by two spaces:

```markdown
- **`<id>`** · `<level>` · Scope: <globs | whole project> — <rule>
  Enforced by: <tool and rule>, configured in `<file>:<line>`, run by `<file>:<line>`. Effective scope: <globs>.
  Evidence: <`file:line`, …>. Origin: <file | code, inferred and approved YYYY-MM-DD>.
  Conflicts with: `<id>`.
```

The `Enforced by` line appears only for `enforced` records. The `Conflicts with` line appears only when R5 applies.

Examples:

```markdown
- **`no-explicit-any-api`** · `enforced` · Scope: `packages/api/**` — Do not use the `any` type.
  Enforced by: ESLint `@typescript-eslint/no-explicit-any`, configured in `packages/api/eslint.config.js:12`, run by `.github/workflows/ci.yml:31`. Effective scope: `packages/api/**` except `packages/api/legacy/**`.
  Evidence: `packages/api/eslint.config.js:12`. Origin: `packages/api/eslint.config.js`.
- **`no-db-in-handlers`** · `written` · Scope: `src/handlers/**` — Do not query the database from a handler; call a service.
  Evidence: `AGENTS.md:14`. Origin: `AGENTS.md`.
- **`tests-next-to-code`** · `written` · Scope: `src/**` — Put each test file next to the file it tests.
  Evidence: `src/user/service.test.ts`, `src/order/repo.test.ts`. Origin: code, inferred and approved 2026-12-04.
```
