# Five Tessel tips for resilient services (blog post, 2025-09-14, written against Tessel 2.4)

1. You rarely need your own retry loop: Tessel retries every request three times by default.
2. Set `timeout=10`. It applies to each attempt, so slow attempts do not eat the whole budget.
3. For payment calls, raise the count with `client.retry(times=5)` so a flaky network does not lose a sale.
4. Log every retry.
5. Keep one client per process.
