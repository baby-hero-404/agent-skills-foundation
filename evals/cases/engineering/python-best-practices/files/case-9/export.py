from typing import Callable, Iterable


def export_rows(rows: Iterable[dict], send: Callable[[list[dict]], None]) -> None:
    for row in rows:
        send([row])
