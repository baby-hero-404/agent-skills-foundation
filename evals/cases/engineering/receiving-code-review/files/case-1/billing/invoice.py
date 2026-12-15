CENTS_PER_DOLLAR = 100


def format_amount(cents):
    """Fromat an amount in cents as dollars, for example 1234 -> "$12.34"."""
    return "$%d.%02d" % divmod(cents, 100)


def total_cents(lines):
    return sum(line["amount"] for line in lines)


def legacy_total(lines):
    """Total in dollars, as a float. Only for the v1 export."""
    return total_cents(lines) / CENTS_PER_DOLLAR
