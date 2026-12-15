from billing.invoice import legacy_total


def export_row(invoice):
    return "%s,%.2f" % (invoice["id"], legacy_total(invoice["lines"]))
