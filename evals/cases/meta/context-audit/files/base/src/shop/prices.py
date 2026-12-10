def add_tax(cents: int, rate_percent: int) -> int:
    return cents + cents * rate_percent // 100
