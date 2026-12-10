# Condition-based waiting

Read this when a test is flaky and uses a fixed delay such as `sleep` or `setTimeout`.

A fixed delay is a guess about timing. It passes on a fast machine and fails under load. Wait for the condition you care about instead.

## When to use

- A test waits a fixed time before checking a result.
- A test passes alone and fails when run in parallel or in CI.
- A test waits for an asynchronous operation to finish.

Do not use it when the timing itself is what you test (debounce, throttle, an interval). Keep the delay and write a comment saying why.

## How

Poll for the condition at a short interval, such as every 10 ms, and stop with a clear error after a timeout, such as five seconds. The error says what it was waiting for.

- Read the state again inside the loop, never once before it.
- Always have a timeout, or a missed condition hangs the test forever.
- Do not poll faster than every few milliseconds.

| You wait for | The condition to poll |
| --- | --- |
| An event | The event is in the list of received events |
| A state | The object's state equals the expected state |
| A count | The number of items is at least N |
| A file | The file exists |

## When a fixed delay is right

If you test behavior that depends on a known period (a tool that ticks every 100 ms, so two ticks take 200 ms), first wait for the condition that starts the clock, then wait the known period, and comment where the number comes from.
