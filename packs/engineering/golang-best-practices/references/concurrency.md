# Concurrency

Load this when the task starts goroutines, uses channels, or deals with shutdown. Use only what the project's declared Go version supports.

## Rules

1. Know how every goroutine stops before you start it, and who waits for it.
2. Pass a `context.Context` to everything that blocks or runs long, and honor its cancellation.
3. Use channels to pass ownership of data or to coordinate work, and mutexes to protect state. Never copy a value that contains a mutex.
4. Start with an unbuffered channel or a buffer of one. If you need more, write down the limit and why.
5. The side that sends is the side that closes a channel; never close from the receiver.
6. Run `go test -race` on code that shares state.

## Patterns

| Need | Approach |
| --- | --- |
| Limit parallel work | A fixed set of worker goroutines reading from a channel, with a `sync.WaitGroup`; or an `errgroup` with a limit if the project already depends on it |
| Run calls in parallel and stop all on the first error | `errgroup.WithContext` |
| First answer wins | `select` on the result channel and the context |
| Streaming stages | Channels between stages, closed by the producer of each stage |
| Slow down a caller | A rate limiter from the project's dependencies, or a ticker |
| Shut down cleanly | Cancel the root context, wait for goroutines, then close resources |
