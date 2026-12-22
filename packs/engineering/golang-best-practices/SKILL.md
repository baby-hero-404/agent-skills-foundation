---
name: golang-best-practices
description: Guides writing, refactoring and reviewing Go code, covering errors, context, goroutines, database transactions, structure and tests. Reads go.mod and the project tooling first and uses only features the declared Go version supports. Use for "add a timeout with context", "fix this goroutine leak", "is this good Go", or go.mod, errgroup, go test. For a diff or uncommitted changes start with code-review, then add this for the Go checks. Not for other languages.
metadata:
  version: "0.3.1"
  origin: "Brought up to standard from golang-best-practices at https://github.com/sunshine12396/prompt_base/tree/b68124b17284f6f6ade6fea46f31811729392b29/packs/pack-backend/skills/golang-best-practices. Wording and examples are written for this project; the fixed Go version and optional layered architecture are not carried over."
---

# Go Best Practices

Write Go that is simple, explicit and safe to run concurrently. The project's declared Go version and tooling decide what you may use; this skill tells you what to look for and what usually goes wrong.

## When not to use

- The code is not Go: use the skill for that language (for example `python-best-practices` for Python) if one is installed.
- The user wants a feature specified before coding: use a spec-authoring skill if one is installed.

## Read only the references the task needs

After Step 1, read each reference whose topic the task or the reviewed code touches, and none of the others. Use them in reviews too.

| The task or code touches | Read |
| --- | --- |
| Goroutines, channels, `sync`, `errgroup`, worker pools, shutdown | [references/concurrency.md](references/concurrency.md) |
| Error types, wrapping and comparison; slices or maps passed between functions, `append`; `defer`; closures that capture loop variables; a feature that depends on the Go version | [references/language-and-errors.md](references/language-and-errors.md) |
| `database/sql` or a database driver: queries, rows, transactions, timeouts | [references/database-and-transactions.md](references/database-and-transactions.md) |

## Database changes

When the request changes a query, a database timeout, or result handling, read the whole query and row loop before editing. In the final reply, account for both rows.Scan and rows.Err. Fix errors related to the changed flow or name any unchecked result explicitly as a remaining issue.

## Review only

When the user asks only for a review, change nothing: no edit, no new file, no formatter or fixer with a write option. Report findings with the file, the line and what goes wrong. If the user also asks for the fix, report first, then follow the Steps. If a code-review skill is installed, it owns the review process; this skill adds only the Go-specific checks.

Read the project settings in Step 1 even for a review. Check each `file:line` against a numbered listing of the reviewed version. Cite the operation that fails or blocks, not the surrounding function or goroutine declaration.

For goroutines and channels, trace both early success and cancellation: what stops the work, what unblocks each send, and who waits for every worker before returning? Recommend a targeted cancellation or leak test and `go test -race`; distinguish suggested checks from observed results.

## Steps

1. **Read the project first.** Open `go.mod` and note the `go` directive (the language version), the module path and the main dependencies. Look for `.golangci.yml`, a `Makefile` and the CI configuration, and use the project's own commands for lint and test.
2. **Match the declared Go version.** Use only language features and standard-library packages that version has; the version table in [references/language-and-errors.md](references/language-and-errors.md) gives the minimum for common features. If a feature you want is newer (for example the `slices` and `maps` packages and the builtin `min` and `max` arrived in Go 1.21), write it the older way, or ask before raising the version, and tell the user.
3. **Follow the code that is already there:** layout, router, error style, logger. Apply the defaults below only to new code or where the project has no convention.
4. **Write the change,** avoiding the traps below and in the references you read.
5. **Prefer the standard library.** Do not add a dependency for something it already does; ask before adding any, and pin its version.
6. **Check your work with the project's commands.** Typically `gofmt -l .`, `go vet ./...`, the project's linter, and `go test ./...` (with `-race` when concurrency is involved). Report the real output. If you cannot run them, say so and name them.

## Traps to avoid

- A goroutine with no owner and no way to stop. Every `go` statement needs a stop condition (a context or a closed channel) and a place where the caller waits for it to finish.
- Storing a `context.Context` in a struct. Pass it down as the first argument to any function that can block or do I/O.
- Ignoring an error (`_ = f()`, an unchecked `Close` or `Scan`). Handle it, pass it up with added context, or write down why discarding it is safe. When changing a database query or its result handling, inspect the returned rows, each Scan result, and rows.Err. Handle unchecked errors related to the change, or identify the exact remaining unchecked call if scope prevents fixing it. Match the existing error-handling convention.
- Comparing errors by their text or with `==` after they may have been wrapped. Use `errors.Is` and `errors.As`, and wrap with `%w`, not `%v`.
- `panic` for expected failures. Return an error; keep panic for programmer mistakes and failed start-up checks.
- An interface with one implementation and no test need. Use the concrete type and add an interface where a caller needs one, defined in the caller's package.
- Writing to a map or shared counter from several goroutines without synchronization.
- Appending to a slice that shares its backing array with another (a subslice, a package-level base, a caller's slice): the append can overwrite the other's data. Copy before appending when ownership is unclear.
- Under a `go` directive of 1.21 or lower, a closure or goroutine started in a loop shares the loop variable. Pass it as an argument or copy it.
- Leaving things open: check the error of the call that acquires a resource, then defer its cleanup on the next line (`resp.Body.Close()`, `rows.Close()`); defer a context's `cancel()` right after `WithTimeout` or `WithCancel`. A `defer` inside a loop runs only when the function returns, so close per iteration instead.

## Defaults for new code (use only when the project has no convention)

- Wrap errors with context and `%w`, for example `fmt.Errorf("load config %s: %w", path, err)`. Either log an error or return it, not both.
- Begin with concrete types and plain functions; keep interfaces small and declared by the code that uses them.
- Table-driven tests that cover success and failure paths.
- Standard library first (`net/http`, `log/slog` when the version has it, `errors`).
- A flat layout: `cmd/<app>/main.go` for wiring and `internal/<feature>/` for code. Add more structure only when the codebase needs it.

## When to stop and ask

- Before adding a new dependency: any module, including `golang.org/x/...` packages such as `errgroup`, and before raising the `go` directive or the `toolchain` line.
- Before running a command that neither the user nor this skill names, read-only ones included: this skill runs only `gofmt -l`, `go vet`, `go test` and the project's own lint and test commands found in Step 1, and in a review only without a write option. `go get`, `go mod tidy`, code generators, the project's other scripts and every other command need a yes first.
- Before acting outside the workspace: installing tools globally (`go install`), writing outside the module, pushing, publishing a tag, or calling an external service.
- Before reading or sending a secret: `.env` files, credential and key files, connection strings with passwords. To learn a setting's name, read the code or an example file instead. Never copy a secret into code, tests, logs or the reply.
- Before anything that cannot be undone: deleting files, overwriting a file the task did not name, rewriting git history, or running a migration or any command that changes a database or other external data.

## Output

Code that follows the project's conventions and declared Go version, plus a short verification note. Name go vet and go test when they are relevant, with the observed result or the reason each was unavailable. State the go.mod language version and the compatible form chosen whenever it rules out a newer idiom. Before responding, make the verification visible in a short block with one line each for go vet and go test for code changes that can be checked in a module. Write the result or the reason the command was unavailable. Leave any dependency question for the user.

Use this verification shape for Go code changes, with the commands used by the project if they differ:

```text
Go compatibility: <go.mod version and any decision it constrained>
go vet ./...: <observed result or why unrun>
go test ./...: <observed result or why unrun>
```

## Edge cases

- **`go.mod` declares an older version than the idiom you want:** use the compatible form and say why.
- **No `go.mod`:** say so and ask where the module root is before writing code that depends on the version.
- **The project uses a framework or library for something the standard library does:** follow the project.
