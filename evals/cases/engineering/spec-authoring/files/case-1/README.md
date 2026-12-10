# invoice-tracker

A small Node.js app that tracks invoices for a freelance business. One developer, one process.
Data lives in a local SQLite file, table `invoices(id, client_email, amount, due_date, status)`.
The reports page (`reports.js`) shows monthly totals and the number of invoices in the month.
