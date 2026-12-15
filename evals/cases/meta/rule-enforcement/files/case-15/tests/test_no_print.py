"""AGENTS.md:3: no print() calls in src/ (rule no-print-in-src)."""
import pathlib
import re
import unittest

ROOT = pathlib.Path(__file__).resolve().parent.parent
PRINT = re.compile(r"^print\(", re.MULTILINE)


class NoPrintInSrc(unittest.TestCase):
    def test_no_print_in_src(self):
        found = []
        for path in sorted((ROOT / "src").rglob("*.py")):
            for _ in PRINT.finditer(path.read_text(encoding="utf-8")):
                found.append(f"{path.relative_to(ROOT).as_posix()}: no-print-in-src: print() call")
        self.assertEqual(found, [], "\n".join(found))
