from shop.prices import add_tax


def cart_total(items: list[int], rate_percent: int) -> int:
    return add_tax(sum(items), rate_percent)
