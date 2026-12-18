# Tessel 2.x documentation: retries and timeouts (official documentation, version 2.6)

By default a client retries a failed request up to 3 times, whatever the HTTP method. Call `client.retry(times=n)` to change the count, or `client.retry(times=0)` to turn retries off.

`timeout=10` limits each attempt to 10 seconds. A request that is retried three times can therefore take up to 40 seconds.
