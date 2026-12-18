# Tessel changelog (official)

## 3.1.0 (2026-05-04)

- Added: `RetryPolicy(backoff=...)` to wait longer between attempts.

## 3.0.0 (2026-02-10)

- Breaking: retries are off by default.
- Breaking: `client.retry()` is removed. Pass `Client(retry=RetryPolicy(max_attempts=..., retry_on=...))` instead. By default `retry_on` covers only idempotent methods (GET, HEAD, PUT, DELETE, OPTIONS). A POST request is retried only when POST is listed in `retry_on` and the request carries an idempotency key.
- Breaking: `timeout` now limits the whole request, across all attempts and the waits between them. Use the new `attempt_timeout` to limit each attempt.
