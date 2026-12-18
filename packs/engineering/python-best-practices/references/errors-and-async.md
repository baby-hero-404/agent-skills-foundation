# Errors and async

Load this when the task writes or reviews exception handling, logging of errors, `async def` code, asyncio tasks, threads, timeouts or shutdown. Async is part of the language: this applies with or without a web framework. Use only what the project's declared Python version supports; newer APIs show their minimum version.

## Errors

### Rules

1. Catch the narrowest exception, around the one call that can raise it. A `try` that wraps many lines hides which call failed and catches errors nobody planned for.
2. Keep the `try` body to the call that can fail; put the code that runs only on success in `else`, so the `except` does not cover it.
3. Prefer trying the operation and handling its error (EAFP) when a check and the use can race: open the file and handle `FileNotFoundError`, instead of `os.path.exists` followed by `open`.
4. When translating an error, keep the cause: `raise NewError(...) from err`. Use `from None` only when the cause would leak a secret or adds nothing, and say why.
5. Never swallow errors. A bare `except:` also catches `KeyboardInterrupt`, `SystemExit` and `asyncio.CancelledError`; `except Exception: pass` hides real failures. An intended ignore is `contextlib.suppress(SpecificError)`.
6. Handle an error once: log it with its traceback (`logger.exception` inside `except`) or raise it, not both at every layer. Map errors to status codes or exit codes at the edge (request handler, CLI `main`, job runner).
7. `assert` checks internal invariants only. `python -O` removes it, so it never validates input.
8. Clean up in `finally` or with a context manager. A `return` inside `finally` discards the exception in flight.

### Patterns

| Need | Approach |
| --- | --- |
| Callers handle some failures differently | One base exception for the package and a subclass per case callers treat differently; carry the data callers need as attributes |
| Several failures at once | `ExceptionGroup` and `except*` (3.11 and later). Before 3.11, collect the errors and raise one exception that holds all of them, each with its cause |
| A transient failure | Retry only errors known to be transient and only idempotent operations, with a limit and a growing delay; re-raise the last error |
| A failure the caller must see | Raise; do not return `None` or an empty value, which the caller cannot tell from a real result |

### Anti-patterns

- `except Exception as err: return None`: "not found" and "database down" look the same to the caller.
- `logger.error(str(err))`: the traceback and the cause are lost; use `logger.exception` inside `except`.
- `raise OtherError(...)` inside `except` without `from`: the traceback reads as a second failure during handling, not as a translation.

## Async

### Rules

1. Async is for waiting on I/O concurrently. CPU-heavy work goes to a process pool; a blocking call goes to `asyncio.to_thread` (3.9 and later) or `loop.run_in_executor`.
2. Every task has an owner that awaits it. A task from `asyncio.create_task` whose reference is dropped can be garbage-collected before it finishes, and its exception is never seen. Keep the reference and await it, or start it in an `asyncio.TaskGroup` (3.11 and later).
3. Cancellation must propagate. `asyncio.CancelledError` derives from `BaseException` (3.8 and later), so `except Exception` does not catch it, but a bare `except:` or `except BaseException:` does. Re-raise it after cleanup; a task that swallows it cannot be stopped and shutdown hangs.
4. Every call to an outside service has a timeout: `async with asyncio.timeout(seconds)` (3.11 and later) or `asyncio.wait_for` (any version). On timeout the awaited work is cancelled, so it must clean up.
5. Bound concurrency for unbounded input: an `asyncio.Semaphore` or a fixed number of worker tasks reading a queue, not one task per item.
6. Shut down in order: stop taking new work, cancel the background tasks, await them (`gather(..., return_exceptions=True)` collects their outcomes), then close clients and connections.
7. Create long-lived clients once at startup and close them on shutdown. Do not call `asyncio.run` inside a running event loop, and do not mix event-loop libraries unless the project already does.

### Patterns

| Need | 3.11 and later | Before 3.11 |
| --- | --- | --- |
| Run several, cancel the rest on the first failure | `asyncio.TaskGroup` | `asyncio.wait(tasks, return_when=FIRST_EXCEPTION)`, then cancel and await the pending ones |
| Collect each result or failure | `asyncio.gather(*aws, return_exceptions=True)` | the same |
| Deadline | `asyncio.timeout(seconds)` | `asyncio.wait_for(aw, seconds)` |
| Blocking call from async code | `asyncio.to_thread(fn, *args)` | the same from 3.9; earlier `loop.run_in_executor(None, fn, *args)` |
| Background task that lives as long as the app | Keep it in a set, remove it with `add_done_callback`, cancel and await it on shutdown | the same |

### Anti-patterns

- `asyncio.create_task(send(message))` as a statement whose result nobody keeps.
- A worker loop with a bare `except:` around `await`: it traps the cancellation and keeps looping.
- `asyncio.gather` without `return_exceptions=True` where the caller assumes the other awaitables stop on the first failure: they keep running, unobserved.
- `time.sleep`, `requests` or a synchronous database driver inside `async def`.

## Threads and processes

- Blocking I/O in synchronous code: `concurrent.futures.ThreadPoolExecutor`. CPU-bound pure Python: `ProcessPoolExecutor`.
- Share state between threads through `queue.Queue` or protect it with a `threading.Lock`; prefer passing messages.

## Verification

- For cancellation, a test that cancels the task while it waits and asserts that cleanup ran and the task ended. For timeouts, a fake that never answers. Use the async test support the project already has; adding a plugin is a dependency question.
- `asyncio.run(main(), debug=True)` reports slow callbacks and where a never-awaited coroutine was created.
- A test for each failure path: the error raised, its cause kept, nothing logged twice.

## Sources

Python documentation: [Errors and exceptions](https://docs.python.org/3/tutorial/errors.html), [Coroutines and tasks](https://docs.python.org/3/library/asyncio-task.html), [Logging HOWTO](https://docs.python.org/3/howto/logging.html). The version of each asyncio API and the `BaseException` base of `CancelledError` were checked on 2026-12-18.
