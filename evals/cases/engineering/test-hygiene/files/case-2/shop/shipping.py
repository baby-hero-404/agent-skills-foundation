FREE_SHIPPING_FROM = 50


def shipping_cost(subtotal):
    if subtotal > FREE_SHIPPING_FROM:
        return 0
    return 4.99
