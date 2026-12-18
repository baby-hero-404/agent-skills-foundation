# Delivery guarantees (Quayline official documentation, version 4)

Quayline delivers each message at least once. A consumer can receive the same message more than once, for example after a rebalance or a failed commit, so consumers must be idempotent: processing a message twice must have the same effect as processing it once. Exactly-once processing exists only for transactions that read from and write to Quayline topics; it does not cover writes to outside systems such as a database.
