from datetime import date


def is_expired(expiry, today=None):
    return (today or date.today()) > expiry
