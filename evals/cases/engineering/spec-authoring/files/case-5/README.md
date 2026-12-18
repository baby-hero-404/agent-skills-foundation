# shopdesk

An internal admin app for a web shop. Staff use the admin area to find products and orders.
Data lives in PostgreSQL 16, table `products(id, name, description, sku, updated_at)` with about 4.1 million rows.
The storefront has its own search, run by another team; it is out of scope here.
