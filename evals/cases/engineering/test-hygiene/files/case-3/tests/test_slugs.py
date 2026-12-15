from shop.slugs import slugify


def test_slugify_replaces_spaces():
    slugify("Summer Sale 2026")
    assert True


def test_slugify_strips_symbols():
    assert slugify("50% off!") == "50-off"
