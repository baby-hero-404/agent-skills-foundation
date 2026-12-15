from unittest import mock

from shop import orders


def test_sends_one_confirmation_email():
    mailer = mock.Mock()
    orders.place_order({"items": [1], "email": "a@example.com"}, mailer)
    mailer.send.assert_called_once_with("a@example.com", "Your order is confirmed")


def test_calls_helpers_in_order():
    manager = mock.Mock()
    with mock.patch.object(orders, "_validate", manager.validate), \
         mock.patch.object(orders, "_reserve", manager.reserve):
        orders.place_order({"items": [1], "email": "a@example.com"}, mock.Mock())
    assert manager.mock_calls == [mock.call.validate(mock.ANY), mock.call.reserve(mock.ANY)]
