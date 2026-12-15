from shop import tax


def subtotal(items):
    return sum(item["price"] * item["qty"] for item in items)


def total(items, region):
    return round(subtotal(items) * (1 + tax.rate_for(region)), 2)


def discounted(price, rate):
    if not 0 <= rate <= 1:
        raise ValueError("rate must be between 0 and 1")
    return round(price * (1 - rate), 2)
