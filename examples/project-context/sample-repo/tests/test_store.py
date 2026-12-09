from tasklist import store


def test_add_then_load(tmp_path):
    path = tmp_path / "tasks.json"
    store.add(path, "write docs")
    assert store.load(path) == [{"id": 1, "title": "write docs", "done": False}]


def test_complete_marks_done(tmp_path):
    path = tmp_path / "tasks.json"
    store.add(path, "write docs")
    assert store.complete(path, 1) is True
    assert store.load(path)[0]["done"] is True


def test_complete_unknown_id(tmp_path):
    assert store.complete(tmp_path / "tasks.json", 9) is False
