---
name: golang-best-practices
description: Guides writing, refactoring and reviewing Go code, covering errors, context, goroutines, structure and tests. Reads go.mod and the project tooling first and uses only features the declared Go version supports. Use for "add a timeout with context", "fix this goroutine leak", "review this Go", or go.mod, errgroup, go test. Not for other languages.
metadata:
  version: "0.1.8"
  origin: "Brought up to standard from golang-best-practices at https://github.com/sunshine12396/prompt_base/tree/b68124b17284f6f6ade6fea46f31811729392b29/packs/pack-backend/skills/golang-best-practices. Wording and examples are written for this project; the fixed Go version and optional layered architecture are not carried over."
---

# Go Best Practices

Write Go that is simple, explicit and safe to run concurrently. The project's declared Go version and tooling decide what you may use; this skill tells you what to look for and what usually goes wrong.

## When not to use

- The code is not Go: use the skill for that language (for example `python-best-practices` for Python) if one is installed.
- The task involves goroutines, channels or shutdown: still read this skill, and also load [references/concurrency.md](references/concurrency.md).
- The user wants a feature specified before coding: use a spec-authoring skill if one is installed.

## Database changes

When the request changes a query, a database timeout, or result handling, read the whole query and row loop before editing. In the final reply, account for both rows.Scan and rows.Err. Fix errors related to the changed flow or name any unchecked result explicitly as a remaining issue.

## Review only

When the user asks only for a review, change nothing: no edit, no new file, no formatter or fixer with a write option. Report findings with the file, the line and what goes wrong. If the user also asks for the fix, report first, then follow the Steps. If a code-review skill is installed, it owns the review process; this skill adds only the Go-specific checks.

## Steps

1. **Read the project first.** Open `go.mod` and note the `go` directive (the language version), the module path and the main dependencies. Look for `.golangci.yml`, a `Makefile` and the CI configuration, and use the project's own commands for lint and test.
2. **Match the declared Go version.** Use only language features and standard-library packages that version has. If a feature you want is newer (for example the `slices` and `maps` packages and the builtin `min` and `max` arrived in Go 1.21), write it the older way, or ask before raising the version, and tell the user.
3. **Follow the code that is already there:** layout, router, error style, logger. Apply the defaults below only to new code or where the project has no convention.
4. **Write the change,** avoiding the traps below.
5. **Prefer the standard library.** Do not add a dependency for something it already does; ask before adding any, and pin its version.
6. **Check your work with the project's commands.** Typically `gofmt -l .`, `go vet ./...`, the project's linter, and `go test ./...` (with `-race` when concurrency is involved). Report the real output. If you cannot run them, say so and name them.

## Traps to avoid

- A goroutine with no owner and no way to stop. Every `go` statement needs a stop condition (a context or a closed channel) and a place where the caller waits for it to finish.
- Storing a `context.Context` in a struct. Pass it down as the first argument to any function that can block or do I/O.
- Ignoring an error (`_ = f()`, an unchecked `Close` or `Scan`). Handle it, pass it up with added context, or write down why discarding it is safe. When changing a database query or its result handling, inspect the returned rows, each Scan result, and rows.Err. Handle unchecked errors related to the change, or identify the exact remaining unchecked call if scope prevents fixing it. Match the existing error-handling convention.
- Comparing errors by their text. Use `errors.Is` and `errors.As`.
- `panic` for expected failures. Return an error; keep panic for programmer mistakes and failed start-up checks.
- An interface with one implementation and no test need. Use the concrete type and add an interface where a caller needs one, defined in the caller's package.
- Writing to a map or shared counter from several goroutines without synchronization.
- Leaving things open: put the `defer` for `resp.Body.Close()`, `rows.Close()` and a context's `cancel()` on the line after you obtain each.

## Defaults for new code (use only when the project has no convention)

- Wrap errors with context and `%w`, for example `fmt.Errorf("load config %s: %w", path, err)`. Either log an error or return it, not both.
- Begin with concrete types and plain functions; keep interfaces small and declared by the code that uses them.
- Table-driven tests that cover success and failure paths.
- Standard library first (`net/http`, `log/slog` when the version has it, `errors`).
- A flat layout: `cmd/<app>/main.go` for wiring and `internal/<feature>/` for code. Add more structure only when the codebase needs it.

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
