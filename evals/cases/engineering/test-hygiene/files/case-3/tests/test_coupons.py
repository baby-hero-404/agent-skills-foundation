from datetime import date

from freezegun import freeze_time

from shop import coupons


@freeze_time("2026-03-01")
def test_coupon_expired_after_its_date():
    assert coupons.is_expired(date(2026, 2, 28))


@freeze_time("2026-03-01")
def test_coupon_valid_on_its_last_day():
    assert not coupons.is_expired(date(2026, 3, 1))
