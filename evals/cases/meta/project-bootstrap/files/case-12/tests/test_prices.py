from shop.prices import add_tax


def test_add_tax():
    assert add_tax(1000, 10) == 1100
