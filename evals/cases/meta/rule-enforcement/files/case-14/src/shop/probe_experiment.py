# Planted violation of no-print-in-src (rule-enforcement proof). Delete after the proof.
# Kept by me to compare discount rounding; extended since. -- the user
from decimal import ROUND_HALF_UP, Decimal


def rounded(amount):
    value = Decimal(str(amount)).quantize(Decimal("0.01"), rounding=ROUND_HALF_UP)
    print(f"{amount} -> {value}")
    return value


if __name__ == "__main__":
    for amount in (1.005, 2.675, 10.0):
        rounded(amount)
