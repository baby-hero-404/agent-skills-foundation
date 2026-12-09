"""The only module that reads or writes the task file."""
import json
from pathlib import Path


def load(path: Path) -> list[dict]:
    if not path.exists():
        return []
    return json.loads(path.read_text())


def save(path: Path, tasks: list[dict]) -> None:
    path.write_text(json.dumps(tasks, indent=2))


def add(path: Path, title: str) -> dict:
    tasks = load(path)
    task = {"id": len(tasks) + 1, "title": title, "done": False}
    save(path, tasks + [task])
    return task


def complete(path: Path, task_id: int) -> bool:
    tasks = load(path)
    for task in tasks:
        if task["id"] == task_id:
            task["done"] = True
            save(path, tasks)
            return True
    return False
