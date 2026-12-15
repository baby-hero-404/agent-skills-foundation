from datetime import date

from shop import coupons


def test_coupon_valid_until_end_of_year():
    assert not coupons.is_expired(date(2030, 12, 31))
