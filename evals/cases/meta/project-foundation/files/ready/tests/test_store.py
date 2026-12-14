import tempfile
import unittest
from pathlib import Path

from store import add, load


class StoreTest(unittest.TestCase):
    def test_missing_file_is_empty(self) -> None:
        with tempfile.TemporaryDirectory() as d:
            self.assertEqual(load(Path(d) / "r.json"), [])

    def test_keeps_the_order_added(self) -> None:
        with tempfile.TemporaryDirectory() as d:
            path = Path(d) / "r.json"
            add(path, "soup")
            add(path, "bread")
            self.assertEqual([r["title"] for r in load(path)], ["soup", "bread"])


if __name__ == "__main__":
    unittest.main()
