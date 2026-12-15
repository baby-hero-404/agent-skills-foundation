from shop.shipping import shipping_cost


def test_paid_shipping_below_50():
    assert shipping_cost(49.99) == 4.99


def test_free_shipping_from_50():
    assert shipping_cost(50) == 0


def test_free_shipping_above_50():
    assert shipping_cost(80) == 0
