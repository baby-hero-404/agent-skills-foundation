# invoice-tracker

A small Node.js app that tracks invoices for a freelance business.

- One process, one developer, one small server.
- Data lives in a local SQLite file, `invoices.db`, table `invoices(id, client_email, amount, due_date, status)`.
- `reports.js` prints monthly totals by summing `amount` over all rows in `invoices`.
- A nightly job copies `invoices.db` to a backup folder. Backups are kept for 30 days.
- Invoices are deleted today with `DELETE FROM invoices WHERE id = ?`.
