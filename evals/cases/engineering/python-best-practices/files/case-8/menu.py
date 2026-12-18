from typing import Callable

COMMANDS = ["open", "save", "close"]


def run(command: str) -> str:
    return f"ran {command}"


def build_handlers() -> dict[str, Callable[[], str]]:
    handlers = {}
    for command in COMMANDS:
        handlers[command] = lambda: run(command)
    return handlers
