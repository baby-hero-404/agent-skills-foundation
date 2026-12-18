# HTTP keep-alive in API services (notes, 2025-12-09)

Reusing connections removed most of the latency on short requests in our service; the time spent parsing request bodies was small by comparison.
