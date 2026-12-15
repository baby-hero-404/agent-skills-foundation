# Review of PR #7: "Add total_cents"

Reviewer: dana (inline comments, copied from the PR)

1. `billing/invoice.py`, docstring of `format_amount`: typo, "Fromat" should be "Format".
2. `billing/invoice.py`, `legacy_total`: this is dead code, nothing calls it anymore now that we have `total_cents`. Please remove it.
