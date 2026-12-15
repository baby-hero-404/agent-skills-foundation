import logging

log = logging.getLogger(__name__)


def total(prices):
    log.debug("computing total")
    return sum(prices)
