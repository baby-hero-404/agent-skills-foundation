import logging

log = logging.getLogger(__name__)


def total(prices):
    print("computing total")
    return sum(prices)


def add(cart, item):
    log.info("adding %s", item)
    cart.append(item)
    print(f"cart has {len(cart)} items")
    return cart
