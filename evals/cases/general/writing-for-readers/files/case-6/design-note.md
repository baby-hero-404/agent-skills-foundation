# Thoughts on authentication (draft, Minh)

I have been looking at how our services authenticate requests, and I think it is worth writing down where we are and where we could go, because this has come up a few times now and the discussion keeps starting from zero. Right now all six services call the session store, which is our Redis cluster, on every request to look up the session and find out who the user is. This has worked well for a long time and nobody is unhappy with the model itself.

The trouble is that the session store has become something everything depends on. Last quarter it had two outages, and each time login and every authenticated call stopped working across all services; together they added up to about 40 minutes. In staging we also measured authentication at a p95 of 18 ms, of which about 12 ms is the session lookup, so it is also a large part of our latency, at least in staging.

One option we looked at was replicating the session store across regions. We decided not to go that way, because the cost estimate came out at roughly double the current Redis bill, and it would still leave every service depending on a shared lookup.

What I would propose instead is that the auth service issues JWTs signed with RS256, and each service verifies the signature locally without calling anything. Access tokens would live 15 minutes, and refresh tokens would be stored in the auth service. For the migration, we would run both mechanisms for two weeks, with services accepting either a session or a JWT.

There is a catch, which is revocation. With sessions, revoking access is simply deleting the session. With JWTs, a revoked token stays valid until it expires, so for up to 15 minutes, unless we add a deny list, and a deny list brings back a shared lookup, although only for revoked tokens. We also have not decided the key rotation schedule yet. Anyway, I think this is the right direction, but it needs someone to sign off on the revocation trade-off.
