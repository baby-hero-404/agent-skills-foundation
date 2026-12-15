import logging

log = logging.getLogger(__name__)


def health():
    log.info("health check")
    return "ok"
