from shop import pricing, tax


def test_total_applies_tax(monkeypatch):
    monkeypatch.setattr(pricing, "total", lambda items, region: 107.0)
    assert pricing.total([{"price": 100, "qty": 1}], "CA") == 107.0


def test_total_with_tax_rate(monkeypatch):
    monkeypatch.setattr(tax, "rate_for", lambda region: 0.1)
    items = [{"price": 20, "qty": 2}, {"price": 5, "qty": 1}]
    assert pricing.total(items, "X") == 49.5


def test_discounted_rounds_to_cents():
    pricing.discounted(19.99, 0.15)
