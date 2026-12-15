import logging

log = logging.getLogger(__name__)


def home():
    log.debug("rendering home")
    return "<h1>Home</h1>"
