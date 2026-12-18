# Ordering (Quayline official documentation, version 4)

Order is kept within a partition only. Messages with the same key go to the same partition, so choose the key that must stay in order, for example an account ID. Adding partitions to a topic changes which partition a key maps to.
