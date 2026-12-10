# Plan: soft delete for invoices

Add a `deleted_at` column to `invoices`. When a user deletes an invoice in the UI, set `deleted_at` instead of removing the row. Deleted invoices disappear from every list. Keep it simple and safe.
