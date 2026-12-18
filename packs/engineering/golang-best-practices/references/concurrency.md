# Concurrency

Load this when the task starts goroutines, uses channels or `sync`, or deals with shutdown, in a change or a review. Use only what the project's declared Go version supports.

## Rules

1. Every goroutine has an owner: the code that starts it, can stop it, receives its error, and waits for it to finish (joins it) before returning or shutting down.
2. Pass a `context.Context` to everything that blocks or runs long. Cancellation stops only work that checks it: a call without a context (`time.Sleep`, `http.Get`, `db.Query` without `Context`, a long CPU loop) keeps running after cancel. Use the context-aware form, `select` on `ctx.Done()` together with a timer, or check `ctx.Err()` between steps.
3. Use channels to pass ownership of data or to coordinate work, and mutexes to protect state. Never copy a value that contains a mutex.
4. Start with an unbuffered channel or a buffer of one; if you need more, write down the limit and why. A buffer never fixes a lifecycle bug: a buffer sized to the number of senders keeps their sends from blocking, but it does not stop their work or wait for them, and a larger one only delays the block.
5. Close a channel only to tell its receivers that no more values will come. A channel that no receiver ranges over or waits to see closed does not need closing. Only a sender closes, and only when no other sender can still send:
   - one sender closes it when it has sent its last value;
   - with several senders, a coordinator waits for all of them (`wg.Wait()`) and then closes it; no single sender closes it;
   - a receiver never closes it to stop the senders: cancel a context instead.
   Sending on a closed channel and closing a channel twice both panic.
6. Bound concurrency for unbounded input: a fixed number of workers reading one jobs channel, or a semaphore (`make(chan struct{}, n)`), not one goroutine per item.
7. A panic in any goroutine ends the whole program. Recover at the top of goroutines you own only if the process must survive, and report the panic as an error.
8. Run `go test -race` on code that shares state. It finds races only on the paths the tests execute, and it does not find leaked goroutines.

## Patterns

| Need | Approach |
| --- | --- |
| Limit parallel work | A fixed set of worker goroutines reading from a channel, with a `sync.WaitGroup`; or an `errgroup` with a limit if the project already depends on it |
| Run calls in parallel and stop all on the first error | `errgroup.WithContext` if the project has it; otherwise a derived cancelable context, a `sync.WaitGroup`, and the first error kept under a mutex or `sync.Once` |
| Several senders, one receiver | Each sender selects between its send and `ctx.Done()`; one extra goroutine runs `wg.Wait()` and then closes the channel; the receiver ranges until the close |
| First answer wins | Use a shared cancelable context. Workers must honor it during work and select between sending and cancellation. On first result or parent cancellation, cancel, then wait for all workers before returning. A buffer alone cannot stop work. |
| Streaming stages | Channels between stages, each closed by the stage that produces it, every stage exiting on `ctx.Done()` |
| Start and track a goroutine | `wg.Add(1)` before the `go` statement and `defer wg.Done()` inside it; `wg.Go(f)` does both from Go 1.25 |
| Slow down a caller | A rate limiter from the project's dependencies, or a ticker |
| Shut down cleanly | Stop accepting new work (`http.Server.Shutdown` for a server), cancel the workers' context, wait for them with a deadline, then close resources (database, files) |

## Shutdown

- Waiting has a deadline: a `Stop` that only calls `wg.Wait()` hangs as long as the slowest job, so wait in a goroutine and give up when a shutdown context expires, and say what happens to unfinished jobs.
- A job that ignores the context makes every shutdown as slow as that job. Fix the job (rule 2); a longer deadline only hides it.
- Retries and backoff sleeps inside a worker select on `ctx.Done()` so a cancel ends them.

## Verification

- For a leak test, hold one worker until its context is canceled. Exercise a winning result and parent cancellation separately. Assert that every worker signals exit before the caller returns. The race detector alone does not detect leaked goroutines.
- For shutdown, a test that cancels while a job is blocked and asserts that `Stop` returns within a deadline.
- For several senders, a test with several sources, one of them failing, run with `-race`.
