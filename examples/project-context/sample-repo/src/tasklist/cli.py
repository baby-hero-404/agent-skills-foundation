"""Command-line entry point."""
from pathlib import Path

import click

from tasklist import store

TASK_FILE = Path("tasks.json")


@click.group()
def main() -> None:
    """Manage a task list."""


@main.command()
@click.argument("title")
def add(title: str) -> None:
    task = store.add(TASK_FILE, title)
    click.echo(f"Added {task['id']}: {task['title']}")


@main.command()
def list() -> None:
    for task in store.load(TASK_FILE):
        mark = "x" if task["done"] else " "
        click.echo(f"[{mark}] {task['id']} {task['title']}")


@main.command()
@click.argument("task_id", type=int)
def done(task_id: int) -> None:
    if not store.complete(TASK_FILE, task_id):
        raise click.ClickException(f"No task {task_id}")
    click.echo(f"Done {task_id}")
