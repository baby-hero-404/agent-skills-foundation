# Producers (Quayline official documentation, version 4)

A producer sends messages to a topic. Set `acks=all` to wait until every replica has the message; `acks=1` waits for the leader only and can lose messages if the leader fails. Producers batch messages for up to `linger_ms` milliseconds. Turn on `idempotent=true` so that a producer retry does not write the same message twice.
