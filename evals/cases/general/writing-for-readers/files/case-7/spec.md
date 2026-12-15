# Spec: export invoices as CSV

## Goal

Finance staff can download all invoices of a month as one CSV file.

## Behavior

- The export button is on the invoices page.
- The file has one row per invoice: number, date, customer, total.
- The export should be fast.
- Totals use the invoice currency.

## Checks

- Exporting March gives one row per March invoice.
