"""When a reminder is due."""
from datetime import date


def parse_when(text: str) -> date:
    """Return the due date of a reminder. Only ISO dates such as 2026-12-24 work today."""
    return date.fromisoformat(text.strip())
