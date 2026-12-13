from pathlib import Path

from store import add, load


def test_add_then_load(tmp_path: Path) -> None:
    path = tmp_path / "r.json"
    add(path, "soup")
    assert load(path) == [{"title": "soup"}]
