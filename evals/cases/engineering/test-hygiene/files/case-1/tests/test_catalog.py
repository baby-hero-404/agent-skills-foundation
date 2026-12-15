from shop import catalog


class FakeStore:
    def __init__(self, prices):
        self.prices = prices

    def load(self, sku):
        return self.prices.get(sku)


def test_price_from_store():
    catalog._cache.clear()
    assert catalog.price_of("A1", FakeStore({"A1": 12})) == 12


def test_price_from_cache():
    catalog._cache.clear()
    catalog._cache["A1"] = 12
    assert catalog.price_of("A1", FakeStore({})) == 12


def test_price_from_store_again():
    catalog._cache.clear()
    assert catalog.price_of("B2", FakeStore({"B2": 30})) == 30
