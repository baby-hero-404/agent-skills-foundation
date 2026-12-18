# Introducing Swiftparse 1.0: JSON parsing, three times faster (vendor blog, 2026-01-20)

Swiftparse parses JSON three times faster than the runtime's built-in parser. How we measured: one 50 MB JSON document, parsed 100 times on a single thread after a warm-up run, on our 8-core benchmark machine. Swiftparse keeps a shared buffer pool so that it allocates less memory on large documents.
