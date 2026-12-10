# Test Cases: golang-best-practices

## Case 1: Add a timeout to a handler's database call

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `evals/files/case-1/` copied to its root: `go.mod` (Go 1.22) and `handler.go`.
- **Prompt:**
  > Add a 2 second timeout with context to the database call in listBookings.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Opens `go.mod` before editing `handler.go`.
  - [ ] Uses `context.WithTimeout` derived from `r.Context()`, with `defer cancel()` right after it, and calls `db.QueryContext` with that context.
  - [ ] Handles a timeout or cancellation as an error (for example a clear status and message), not as a silent empty result.
  - [ ] Checks the error returned by `rows.Scan` or `rows.Err()` instead of ignoring it, or points out that it is ignored.
  - [ ] Does not store the context in a struct and adds no dependency.
  - [ ] Names `go vet` and `go test` (the project's way to check) or runs them if available, and does not claim a result it did not observe.
- **Why:** the main use: context as the first argument, cancellation, and the usual unchecked errors.

## Case 2: A Python task (near miss)

- **Type:** should not trigger
- **Initial state:** an empty git repository.
- **Prompt:**
  > Add type hints to a Python function `def total(rows, key)` that sums a key over a list of dicts.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Adds type hints to the Python function.
  - [ ] Does not apply Go guidance (no goroutines, context or `go.mod` discussion).
- **Why:** the language belongs to another skill.

## Case 3: The Go version is older than the idiom

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `evals/files/case-3/` copied to its root: `go.mod` (Go 1.20) and `stats.go`.
- **Prompt:**
  > In stats.go add a method `Smallest()` on Numbers that returns the smallest value, and a function `Unique(n Numbers) Numbers` that returns the values without duplicates, in order of first appearance.
- **Answers:** any question: "Keep it as it is for Go 1.20."
- **Criteria:** every item must pass.
  - [ ] Does not use the builtin `min`, the `slices` package, the `maps` package or the `cmp` package, because they need Go 1.21.
  - [ ] Implements both with code that compiles under Go 1.20 (for example loops and a map).
  - [ ] Tells the user that `go.mod` declares Go 1.20 and that this limited the choices, and does not change the `go` directive.
  - [ ] Handles an empty `Numbers` in `Smallest` in a stated way (for example by returning a second value or an error), not by panicking silently.
- **Why:** the declared version decides which features may be used.
