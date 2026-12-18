# Errors, ownership and version limits

Load this when the task defines, wraps or compares errors; passes slices or maps between functions or appends to them; uses `defer`; starts closures or goroutines in a loop; or depends on a feature of a particular Go version.

## Errors

### Rules

1. A sentinel error (`var ErrNotFound = errors.New("not found")`) names a condition callers test. A typed error (a struct with an `Error` method) carries fields callers need. Test a sentinel with `errors.Is(err, ErrNotFound)` and extract a typed error with `errors.As(err, &target)`. `==` and type assertions stop matching as soon as anyone wraps the error.
2. Wrap with `%w` to keep the chain. `%v` or `err.Error()` flattens the error to text, so `errors.Is` and `errors.As` no longer find it. Use `%v` on purpose only to hide an implementation detail from callers, and say so.
3. Several errors at once: `errors.Join`, or several `%w` in one `fmt.Errorf` (Go 1.20 and later). Before 1.20, build one error that names every failure.
4. For a typed error with a pointer receiver, the `errors.As` target is a pointer variable: declare `var ve *ValidationError`, then call `errors.As(err, &ve)`.
5. Return a literal `nil` for "no error". A typed nil pointer returned as `error` is not equal to `nil`, so callers see a failure.
6. Handle an error once: log it or return it, not both. Tell timeouts and cancellation apart with `errors.Is(err, context.DeadlineExceeded)` and `errors.Is(err, context.Canceled)`.

## Slices and maps: who owns the data

1. A slice is a view of a backing array. `s[a:b]` shares that array, and `append` writes into it while capacity remains, so appending to a subslice, a package-level base slice or a caller's slice can overwrite data another slice still uses.
2. When a function stores a slice it received, or returns a slice whose array it still uses, give the other side its own copy: `append([]T(nil), s...)` on any version, `slices.Clone` from 1.21, `slices.Concat` from 1.22. A full slice expression `s[:len(s):len(s)]` caps the capacity so the next `append` copies.
3. A map is a reference: storing a caller's map and changing it changes theirs. Copy it with a loop, or `maps.Clone` from 1.21.
4. A struct guarded by a mutex must not return its internal slices or maps: callers would read and write them without the lock. Return a copy.
5. A small subslice keeps its whole backing array in memory. Copy the part you keep when the array is large.

## defer

- Defer the cleanup after checking the error of the call that acquired the resource. Before the check the value may be nil (`resp` and `rows` are nil when `err` is not), and the deferred call panics.
- A deferred call runs when the function returns, not at the end of a loop iteration. In a loop, move the body into a function, or close each resource explicitly.
- The arguments of a deferred call are evaluated when the `defer` statement runs, not when the call runs.
- `Close` on a file you wrote to can fail and lose data: check its error (or `Sync` first) instead of only deferring it.

## Loop variables

- From Go 1.22 each loop iteration has its own variable. What decides is the `go` line in the module's `go.mod`, not the toolchain that builds it.
- With `go 1.21` or lower, closures and goroutines started in a loop share one variable and may all see a later value. Pass it as an argument or copy it inside the loop (`job := job`).
- Raising the `go` line to fix this changes every loop in the module: ask first, as for any version change.

## Version table

| Feature | Minimum Go |
| --- | --- |
| `errors.Is`, `errors.As`, `%w` | 1.13 |
| `signal.NotifyContext` | 1.16 |
| Generics, `any` | 1.18 |
| `atomic.Int64`, `atomic.Bool` and the other atomic types | 1.19 |
| `errors.Join`, several `%w` in one `fmt.Errorf`, `context.WithCancelCause` | 1.20 |
| `slices`, `maps`, `cmp`, `log/slog`; builtins `min`, `max`, `clear`; `sync.OnceFunc`, `sync.OnceValue`; `context.AfterFunc`, `context.WithoutCancel` | 1.21 |
| A new loop variable per iteration; `range` over an integer; `slices.Concat`; method and wildcard patterns in `http.ServeMux` | 1.22 |
| `range` over iterator functions | 1.23 |
| `sync.WaitGroup.Go` | 1.25 |

## Verification

- `go vet` reports copied locks (`copylocks`), a non-pointer second argument to `errors.As` (`errorsas`), and, in modules before 1.22, goroutines that capture a loop variable (`loopclosure`).
- For an aliasing fix, a test that builds two values from the same base and asserts that changing one leaves the other unchanged.
- For error handling, a test per path that wraps the error at least once and still expects the right outcome.

## Sources

[Go release notes](https://go.dev/doc/devel/release), [Working with errors in Go 1.13](https://go.dev/blog/go1.13-errors), [Go slices: usage and internals](https://go.dev/blog/slices-intro), [Fixing for loops in Go 1.22](https://go.dev/blog/loopvar-preview), [package errors](https://pkg.go.dev/errors). The version table and the three `go vet` analyzers were checked on 2026-12-18.
