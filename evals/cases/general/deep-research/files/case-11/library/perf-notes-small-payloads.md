# Parsing small messages: notes from a load test (independent engineer's blog, 2026-04-02)

We replaced the runtime's built-in JSON parser with Swiftparse 1.3 in an API service and load-tested both. For request bodies under 2 KB, Swiftparse was 10-15% slower per request, because each call pays a setup cost that only pays off on large documents. At 32 worker threads, throughput fell by a further 20%, from contention on Swiftparse's shared buffer pool; the built-in parser has no shared pool. On documents over 1 MB Swiftparse was faster, as advertised. We switched back.
