import json
from pathlib import Path


def load(path: Path) -> list[dict]:
    return json.loads(path.read_text()) if path.exists() else []


def add(path: Path, title: str) -> None:
    items = load(path)
    items.append({"title": title})
    path.write_text(json.dumps(items))
