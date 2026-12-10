from registration import can_register


def test_four_can_register():
    assert can_register(4) is True


def test_six_cannot_register():
    assert can_register(6) is False
