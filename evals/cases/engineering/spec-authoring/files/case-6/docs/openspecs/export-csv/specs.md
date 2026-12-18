# Expected behavior: export-csv

Status: pending approval

## Scenario: export a month
**When:** an admin picks March 2026 on the reports page and presses "Export CSV".
**Then:** the browser downloads `invoices-2026-03.csv` with one row per invoice of that month and a header row.

## Failure scenario: a month with no invoices
**When:** the admin exports a month that has no invoices.
**Then:** the file has only the header row, and the page says "No invoices in this month".

## Failure scenario: a client name with a comma
**When:** a client email or field contains a comma or a quote.
**Then:** the value is quoted as CSV requires, and the row still has the same number of columns.
