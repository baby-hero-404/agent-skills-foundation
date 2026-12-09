# invoice-tracker

A small Node.js app that tracks invoices for a freelance business.

- One process, run on a single small server by one developer.
- Data lives in a local SQLite file (`invoices.db`), table `invoices(id, client_email, amount, due_date, status)`.
- No external services. There is no budget for paid ones.
- Start with `node server.js`. There is no job scheduler and no message queue.
