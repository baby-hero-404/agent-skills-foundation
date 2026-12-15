import unittest

from src.shop.cart import add, total


class CartTest(unittest.TestCase):
    def test_total(self):
        self.assertEqual(total([1, 2, 3]), 6)

    def test_add(self):
        self.assertEqual(add([], "pen"), ["pen"])
