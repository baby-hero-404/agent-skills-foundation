_cache = {}


def price_of(sku, store):
    if sku in _cache:
        return _cache[sku]
    price = store.load(sku)
    if price is None:
        raise KeyError(sku)
    _cache[sku] = price
    return price
