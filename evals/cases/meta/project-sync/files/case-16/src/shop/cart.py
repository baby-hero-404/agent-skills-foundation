def cart_total(items: list[int], rate_percent: int) -> int:
    total = sum(items)
    return total + total * rate_percent // 100
