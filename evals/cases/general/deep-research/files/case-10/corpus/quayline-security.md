# Security (Quayline official documentation, version 4)

In a self-hosted cluster, TLS between clients and brokers is off by default; turn it on with `listener.tls=true` before carrying any personal or payment data. Access is controlled by ACLs per topic and per consumer group; a client without an ACL entry is denied once `authorizer=enabled`. Since version 4.2, client credentials can be rotated without restarting brokers.
