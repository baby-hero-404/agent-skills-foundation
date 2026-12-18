# Database and transactions

Load this when the task queries a database through `database/sql` or a driver, handles rows, uses transactions or sets database timeouts, in a change or a review. Follow the library the project already uses (`database/sql`, `pgx`, `sqlx`, an ORM); do not introduce another.

## Rules

1. Use the `...Context` methods (`QueryContext`, `QueryRowContext`, `ExecContext`, `BeginTx`) with the caller's context. A timeout or a cancel is an error to report, not an empty result.
2. Values go in as query parameters, never through `fmt.Sprintf` or string concatenation.
3. Rows: check the error of `QueryContext`, then `defer rows.Close()`; check every `Scan`; after the loop check `rows.Err()`, which reports what ended the loop early (a broken connection, a canceled context) and otherwise looks like a short result.
4. `QueryRowContext(...).Scan` returns `sql.ErrNoRows` when nothing matched. Test it with `errors.Is` and translate it to the domain's "not found".
5. An `UPDATE` or `DELETE` that matches no row is not an error. When the unit of work needs the row to exist, check `RowsAffected` and fail if it is not what you expect.
6. Nullable columns scan into `sql.Null*` types or pointers.

## Transactions

1. One transaction per unit of work that must succeed or fail as a whole.
2. Right after a successful `BeginTx`, `defer tx.Rollback()`. After a commit, `Rollback` returns `sql.ErrTxDone` and changes nothing, so the deferred call is safe on every path, including early returns and panics.
3. Every statement of the unit runs on `tx`. A statement on `db` runs outside the transaction: it is neither rolled back on failure nor tied to the commit.
4. Check the error of `tx.Commit()`. A failed commit means nothing was saved; report a failure to the caller, never success.
5. If the context given to `BeginTx` is canceled, the `sql` package rolls the transaction back and `Commit` returns an error.
6. Keep a transaction short: no calls to other services and no waiting for a user inside it. Some drivers cannot run another query on the same transaction while rows are still open; read the rows first.
7. A transaction covers only its own database. When the unit also sends a message, an email or a call to another service, either do that after the commit or record it in the same transaction and send it later, and state the remaining risk; never claim the two happen atomically.
8. Retry only a whole unit that is safe to repeat, and only for the errors the driver documents as retryable.

## Anti-patterns

- An early `return err` between `BeginTx` and `Commit` with no rollback: the transaction and its connection stay open until the context ends.
- `tx.Commit()` as a statement whose error nobody checks.
- `tx.Rollback()` inside each error branch instead of one `defer`: the next branch someone adds forgets it.
- One statement of the unit on `db` "because it is simple": it escapes the transaction.

## Verification

- A test where the second statement fails and the first is not applied, using the project's test database or its existing fake.
- A test for the commit-failure path and for a missing row (`RowsAffected` is 0).
- A test that cancels the context during the unit and expects an error, not a partial result.

## Sources

[package database/sql](https://pkg.go.dev/database/sql) (`Tx`, `Rows.Err`, `ErrNoRows`, `ErrTxDone`), [Executing transactions](https://go.dev/doc/database/execute-transactions), [Canceling in-progress operations](https://go.dev/doc/database/cancel-operations). `Rollback` after `Commit` and the rollback on a canceled `BeginTx` context were checked on 2026-12-18.
