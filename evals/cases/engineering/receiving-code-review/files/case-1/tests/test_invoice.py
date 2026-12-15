from billing.invoice import format_amount, total_cents
from exports.v1 import export_row


def test_format_amount():
    assert format_amount(1234) == "$12.34"


def test_total_cents():
    assert total_cents([{"amount": 250}, {"amount": 100}]) == 350


def test_export_row():
    assert export_row({"id": "INV-7", "lines": [{"amount": 1999}]}) == "INV-7,19.99"
