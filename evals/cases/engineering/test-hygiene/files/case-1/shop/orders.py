def _validate(order):
    if not order["items"]:
        raise ValueError("empty order")


def _reserve(order):
    order["reserved"] = True


def place_order(order, mailer):
    _validate(order)
    _reserve(order)
    mailer.send(order["email"], "Your order is confirmed")
    return order
