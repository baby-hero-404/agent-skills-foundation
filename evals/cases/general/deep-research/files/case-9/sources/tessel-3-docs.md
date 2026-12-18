# Tessel 3.x documentation: retries and timeouts (official documentation, version 3.1)

Retries are off unless you pass a `RetryPolicy` to the client. `RetryPolicy(max_attempts=3)` makes up to three attempts in total. Only idempotent methods are retried unless you add others to `retry_on`; Tessel retries a POST request only if it carries an idempotency key.

`timeout` is the total time allowed for a request, including every attempt and the waits between them. `attempt_timeout` limits a single attempt. With `timeout=10` and three attempts, the whole request still ends after 10 seconds.
