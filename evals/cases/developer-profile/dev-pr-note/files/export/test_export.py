from export import export_csv


def test_export_writes_header(tmp_path):
    p = tmp_path / "t.csv"
    export_csv([], str(p))
    assert p.read_text().startswith("title,done")
