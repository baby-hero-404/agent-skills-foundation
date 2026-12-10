from report_builder.build import build


def test_build_joins_rows():
    assert build([{"name": "a", "value": 1}]) == "a: 1"
