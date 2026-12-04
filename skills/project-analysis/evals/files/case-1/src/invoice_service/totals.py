from decimal import ROUND_HALF_UP, Decimal


def total(lines: list[Decimal]) -> Decimal:
    return sum(lines, Decimal("0")).quantize(Decimal("0.01"), ROUND_HALF_UP)
