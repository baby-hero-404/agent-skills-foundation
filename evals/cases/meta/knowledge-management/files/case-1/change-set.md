## Change set: knowledge-extraction 2026-12-01

Base: `INDEX.md` sha256:<INDEX_SUM>; `settlement-transfer.md` absent; `monthly-invoices.md` absent; `invoice-per-order.md` sha256:<INVOICE_SUM>; `sandbox-resets-sunday.md` absent; `refund-limit-180-days.md` absent

| # | Operation | Store | Item | Content or change | Source | Trust | Reason |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | add | knowledge, project | `settlement-transfer` (term) | **Settlement:** the transfer from the payment provider to our bank account, not the customer's payment. | file notes/2026-12-01-sync.md:6 sha256:<NOTES_SUM> | external | Defined in the weekly sync |
| 2 | add | knowledge, project | `monthly-invoices` (decision) | **Decision:** Send invoices once a month instead of one per order. **Reason:** The payment provider charges a fee per invoice. **Rejected:** Weekly invoices (customers found them confusing). | file notes/2026-12-01-sync.md:5 sha256:<NOTES_SUM> | external | Agreed in the weekly sync |
| 3 | add | knowledge, project | `sandbox-resets-sunday` (fact) | The provider's sandbox resets every Sunday at 00:00 UTC; test data does not survive the reset. | file notes/vendor-call.md:4 sha256:<VENDOR_SUM> | external | From the call with the provider |
| 4 | add | knowledge, project | `refund-limit-180-days` (fact) | Refunds older than 180 days cannot be made through the provider's API. | file notes/vendor-call.md:5 sha256:<VENDOR_SUM> | external | From the call with the provider |
