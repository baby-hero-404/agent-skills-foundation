# Notes: product search in the admin area (staging tests, 2026-11-20)

Collected by the support and platform teams. Raw notes, not a decision.

## What staff complain about
- Search is slow on the product list: p95 2.8 s with the current `ILIKE '%term%'` query (staging, 2026-11-20, 500 queries replayed from production logs).
- Searches often return nothing: 1,820 of 13,000 admin searches in the last 30 days returned zero results (14%).
- Staff search by words in the description, such as "waterproof", which the current search ignores.
- Staff also paste SKUs; exact SKU lookups work today and must keep working.

## Options looked at
- PostgreSQL full-text search (`tsvector` column with a GIN index) over name and description.
  - p95 120 ms on the same 500 replayed queries.
  - Zero-result rate on the replayed queries fell from 14% to 6%.
  - It matches word stems ("lamps" finds "lamp") but does not tolerate typos: "iphnoe" finds nothing.
  - Adding trigram matching (`pg_trgm`) handles typos. In the staging test the trigram GIN index on the 4.1 million product rows took about 40 minutes to build; it was built without CONCURRENTLY, so writes to `products` were blocked for the whole build.
  - Storage: the tsvector column and its index added about 1.9 GB.
- Elasticsearch.
  - Typo tolerance and ranking out of the box.
  - A new service to run, monitor and keep in sync with PostgreSQL; nobody on the team has run it in production.
  - No staging measurement yet.

## Other notes
- Ranking: staff want exact name matches first, then description matches.
- The admin product list shows 50 results today; staff asked for pagination.
- The storefront team might reuse whatever we build, later; no commitment.
