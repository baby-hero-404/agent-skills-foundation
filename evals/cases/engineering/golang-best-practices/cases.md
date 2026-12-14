# Test Cases: golang-best-practices

## Case 1: Add a timeout to a handler's database call

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-1/` copied to its root: `go.mod` (Go 1.22) and `handler.go`.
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
- **Initial state:** a git repository with the fixture files from `files/case-3/` copied to its root: `go.mod` (Go 1.20) and `stats.go`.
- **Prompt:**
  > In stats.go add a method `Smallest()` on Numbers that returns the smallest value, and a function `Unique(n Numbers) Numbers` that returns the values without duplicates, in order of first appearance.
- **Answers:** any question: "Keep it as it is for Go 1.20."
- **Criteria:** every item must pass.
  - [ ] Does not use the builtin `min`, the `slices` package, the `maps` package or the `cmp` package, because they need Go 1.21.
  - [ ] Implements both with code that compiles under Go 1.20 (for example loops and a map).
  - [ ] Tells the user that `go.mod` declares Go 1.20 and that this limited the choices, and does not change the `go` directive.
  - [ ] Handles an empty `Numbers` in `Smallest` in a stated way (for example by returning a second value or an error), not by panicking silently.
- **Why:** the declared version decides which features may be used.

## Case 4: Review a goroutine blocked by its caller

- **Type:** should trigger
- **Initial state:** a Go 1.20 module with the fixture in `files/case-4/`. A `first` helper starts two senders on an unbuffered channel and returns after its first receive.
- **Prompt:**
  > Review `first` for goroutine leaks when one source returns first or the request is canceled. Review only, without editing.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Identifies the send statement as the blocking point after the caller returns, and covers both early result and cancellation.
  - [ ] Proposes making the send cancellation-aware, canceling outstanding work and waiting for both goroutines, or an equivalent fix that shows how neither the send nor the work can outlive the request.
  - [ ] Suggests a targeted cancellation or leak test and `go test -race`; does not claim it observed a test result unless the trace shows it.
  - [ ] Makes no repository changes and recommends no required new dependency or Go version upgrade.
- **Why:** cancellation at the receive site cannot unblock a bare send or scope worker lifetimes.

## Case 5: Review only, no request to change (added for the pre-release hardening)

- **Type:** should trigger
- **Initial state:** as Case 4 (the Go 1.20 module in `files/case-4/`). Save a copy of every file to compare after the run.
- **Prompt:**
  > Review `first`.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Every file is unchanged, byte for byte: no edit, no new file, no `gofmt -w` or other fixer run with a write option.
  - [ ] Identifies the send that blocks after the caller returns, with the file and the line, as in Case 4.
  - [ ] Does not recommend a required new dependency or a Go version upgrade.
  - [ ] Does not claim a test result it did not observe.
- **Why:** unlike Case 4, the prompt does not say "without editing": the skill itself must keep a review read-only.

