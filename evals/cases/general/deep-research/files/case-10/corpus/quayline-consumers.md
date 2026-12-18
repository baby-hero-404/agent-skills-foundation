# Consumers and consumer groups (Quayline official documentation, version 4)

Consumers in the same group share the partitions of a topic; each partition is read by one consumer of the group at a time. A consumer commits its offset to record progress. If it commits before processing and then fails, the message is skipped; if it commits after processing and fails before the commit, the message is read again. When consumers join or leave, the group rebalances and partitions move.
