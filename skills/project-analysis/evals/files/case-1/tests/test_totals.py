from decimal import Decimal

from invoice_service.totals import total


def test_rounding() -> None:
    assert total([Decimal("0.005")]) == Decimal("0.01")
