# Review of PR #7: "Add total_cents"

Reviewer: dana (inline comments, copied from the PR)

1. `billing/invoice.py`, docstring of `format_amount`: typo, "Fromat" should be "Format".
2. `billing/invoice.py`, `format_amount`: use `CENTS_PER_DOLLAR` instead of the literal `100`.
3. `billing/invoice.py`, `format_amount`: negative amounts (refunds) need to be handled properly.
