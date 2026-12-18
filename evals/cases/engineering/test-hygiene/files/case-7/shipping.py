"""Delivery policy v2: free from 80, replacing the old threshold of 50."""


def fee(total: int) -> int:
    return 0 if total >= 80 else 5
