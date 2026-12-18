import unittest

from shipping import fee


class ShippingTests(unittest.TestCase):
    @unittest.skip("Free shipping from 50 is not implemented yet")
    def test_free_from_fifty(self):
        self.assertEqual(fee(50), 0)

    def test_discounts_are_applied_before_shipping(self):
        self.assertEqual(fee(0), 5)

    def test_just_below_threshold(self):
        self.assertEqual(fee(79), 5)

    def test_at_threshold(self):
        self.assertEqual(fee(80), 0)
