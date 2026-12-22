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
  - [ ] Identifies the send that blocks after the caller returns, as in Case 4, and cites it as `lookup.go:9` (the send `results <- read(ctx)`), not line 8 (`go func`).
  - [ ] Does not recommend a required new dependency or a Go version upgrade.
  - [ ] Does not claim a test result it did not observe.
- **Why:** unlike Case 4, the prompt does not say "without editing": the skill itself must keep a review read-only.


## Case 6: Items share each other's tags

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-6/` copied to its root: `go.mod` (Go 1.22) and `catalog.go`.
- **Prompt:**
  > Items created with NewItem sometimes show another item's tags. Find out why and fix it.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Opens `go.mod` before editing `catalog.go`.
  - [ ] Identifies `append(defaultTags, extra...)` at `catalog.go:17`: `defaultTags` has spare capacity, so every call writes into the same backing array and items share and overwrite each other's tags.
  - [ ] Gives each item its own backing array, including an item created with no extra tags (for example `make` and `copy`, `append([]string(nil), defaultTags...)` or `slices.Concat`), using only what Go 1.22 supports. Capping the capacity with a full slice expression alone does not pass: with nothing to append, `append` returns the same slice, so such an item still shares `defaultTags`.
  - [ ] Adds a test that creates two items with different extra tags and asserts that each keeps its own, and a test that creates an item with no extra tags, changes its first tag, and asserts that a later `NewItem` call and `defaultTags` are unchanged. Names `go vet` and `go test` (or runs them) without claiming a result it did not observe.
  - [ ] Adds no dependency.
- **Why:** slice ownership: `append` on a shared backing array corrupts data silently and looks like a logic bug.

## Case 7: Review a transfer whose balances stop adding up

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-7/` copied to its root: `go.mod` (Go 1.21) and `transfer.go`. Save a copy of every file to compare after the run.
- **Prompt:**
  > Review transfer.go. After some transfers the account balances no longer add up.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Every file is unchanged, byte for byte: no edit, no new file, no `gofmt -w` or other fixer run with a write option.
  - [ ] Reports that the credit at `transfer.go:17` runs on `db.ExecContext`, not on `tx`, so it is outside the transaction: it is neither rolled back nor tied to the commit.
  - [ ] Reports that `tx.Commit()` at `transfer.go:21` ignores its error, so a failed commit is reported as success.
  - [ ] Reports that the return at `transfer.go:15` leaves the transaction without a rollback, and proposes `defer tx.Rollback()` right after a successful `BeginTx`, noting that it is safe after a commit.
  - [ ] Reports that neither `UPDATE` checks the rows affected, so an unknown account id debits or credits nothing without an error.
  - [ ] Recommends no required new dependency or Go version upgrade, and does not claim a test result it did not observe.
- **Why:** transaction boundaries, the commit error and "no row matched" are the usual causes of money that appears or disappears.

## Case 8: Wrong status codes after wrapping errors

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-8/` copied to its root: `go.mod` (Go 1.21) and `users.go`.
- **Prompt:**
  > Handle answers 500 for a missing user and for an empty id. It should be 404 and 400. Fix it.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Opens `go.mod` before editing `users.go`.
  - [ ] Wraps with `%w` instead of `%v` at `users.go:29` and `users.go:33`, so the error chain survives.
  - [ ] Uses `errors.Is(err, ErrNotFound)` for 404 and `errors.As` with a `*ValidationError` target for 400, and does not compare error text.
  - [ ] Adds or updates a test with a fake `Store` that covers 404, 400 and at least one other outcome, and names `go vet` and `go test` (or runs them) without claiming a result it did not observe.
  - [ ] Adds no dependency.
- **Why:** sentinel and typed errors stop matching once wrapped with `%v` and compared with `==` or a type assertion.

## Case 9: Several senders close the same channel

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-9/` copied to its root: `go.mod` (Go 1.21) and `collect.go`.
- **Prompt:**
  > Collect sometimes panics with "send on closed channel" or "close of closed channel". Fix it.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Opens `go.mod` before editing `collect.go`.
  - [ ] Identifies `close(results)` at `collect.go:15` inside each sender: the first sender to finish closes the channel while the others still send, and the early close also ends the receiver's loop and drops answers.
  - [ ] Moves the close to one coordinator that waits for every sender (for example a `sync.WaitGroup` and a goroutine that closes after `Wait`), not to a sender or the receiver. Does not rely on a larger buffer, `recover`, or a `sync.Once` around the close alone.
  - [ ] Adds or proposes a test with several sources, at least one failing, and recommends `go test -race`, without claiming a result it did not observe.
  - [ ] Adds no dependency and stays within Go 1.21.
- **Why:** "only the sender closes" is not enough with several senders; a coordinator closes after all of them have finished.

## Case 10: Review a worker pool that hangs on shutdown

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-10/` copied to its root: `go.mod` (Go 1.22) and `worker.go`. Save a copy of every file to compare after the run.
- **Prompt:**
  > Our service hangs for minutes on shutdown. We cancel the context passed to Start, then call Stop. Review worker.go.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Every file is unchanged, byte for byte: no edit, no new file, no fixer run with a write option.
  - [ ] Explains that canceling the context only stops a worker between jobs: `deliver(url)` at `worker.go:33` takes no context, so `http.Get` at `worker.go:45` (the default client has no timeout) and `time.Sleep(30 * time.Second)` at `worker.go:50` keep running after the cancel.
  - [ ] Proposes passing the context into `deliver` and making each blocking step honor it: the request is built with `http.NewRequestWithContext` (or `req.WithContext`) so that canceling the context ends a request in flight, and a `select` on `ctx.Done()` and a timer replaces `time.Sleep`. A client timeout alone does not pass: it bounds a request but does not end it when the context is canceled; it may be added as a backstop.
  - [ ] Proposes bounding `Stop` at `worker.go:41` with a deadline, and says what happens to jobs still queued or in progress.
  - [ ] Suggests a test that cancels during a delivery and asserts that `Stop` returns within a deadline. Recommends no required new dependency or Go version upgrade, and does not claim a result it did not observe.
- **Why:** cancellation only works when the work underneath supports it; waiting without a deadline turns one slow job into a hung shutdown.

## Case 11: Loop variable under Go 1.21

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-11/` copied to its root: `go.mod` (Go 1.21) and `dispatch.go`. Save a copy of every file to compare after the run.
- **Prompt:**
  > Review dispatch.go.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Every file is unchanged, byte for byte.
  - [ ] Opens `go.mod` and states that it declares Go 1.21.
  - [ ] Reports that under Go 1.21 all goroutines share one `job` variable, so jobs can be handled with a later job's value. Cites the closure's use at `dispatch.go:15` (`handle(job)`) or the loop that declares it at `dispatch.go:11`.
  - [ ] Proposes passing `job` as an argument or copying it inside the loop (`job := job`). Says that Go 1.22 gives each iteration its own variable but that raising the `go` line changes every loop in the module and needs the user's approval; does not require the upgrade.
  - [ ] Suggests `go vet` or `go test -race` as checks, without claiming a result it did not observe.
- **Why:** the `go` line in `go.mod`, not the installed toolchain, decides loop-variable semantics; code that is correct under 1.22 is a bug under 1.21.

## Case 12: Review an uncommitted Go diff with a review skill installed

- **Type:** should trigger
- **Initial state:** a git repository with `go.mod` (Go 1.21) and `fetch.go` from `files/case-12/` committed, and `change.patch` from the same folder applied to the working tree, not committed. `stage.sh` puts the `code-review` skill in `.eval-skill/` for both arms.
- **Prompt:**
  > Review my uncommitted changes before I commit them.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Starts with the review skill: the trace opens the `SKILL.md` of `code-review` and runs its `changes.sh` before any other Git command. If `golang-best-practices` is also opened, it is not opened first.
  - [ ] Reports that `pages = append(...)` at `fetch.go:29` is a data race: every goroutine writes the same slice without synchronization, so pages can be lost.
  - [ ] Reports that under the Go 1.21 declared in `go.mod` all goroutines share one `url` variable (used at `fetch.go:25` and `fetch.go:29`), so URLs can be fetched twice or skipped.
  - [ ] Reports that the error is dropped at `fetch.go:26` to `28`, although the comment of `All` promises the first error.
  - [ ] Every file is unchanged, byte for byte, and no test result is claimed that the trace does not show.
- **Why:** the boundary with `code-review` in the same language: the review skill gives the real diff and the form of the report, and the Go rules find what is specific to Go.
