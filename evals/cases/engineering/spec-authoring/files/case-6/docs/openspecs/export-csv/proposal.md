# Proposal: export-csv

Status: pending approval

## Problem
Per D2 and D4 (and D3 of the auth-v2 spec), the export is for admins only, so the CSV must stay on the reports page.

## Goal
Download one month of invoices as a CSV file from the reports page.

## Decisions
- D1: One month at a time, because the reports page already works by month.
- D2: Admins only.
- D3: Columns in the order of the `invoices` table.
- D4: No background jobs; the file is built during the request.
- D5: Dates as `YYYY-MM-DD`.

## Non-goals
- Exporting more than one month at once.
