"""AGENTS.md:3: no print() calls in src/ (rule no-print-in-src)."""
import ast
import pathlib
import unittest

ROOT = pathlib.Path(__file__).resolve().parent.parent


def print_calls(root):
    found = []
    for path in sorted((root / "src").rglob("*.py")):
        tree = ast.parse(path.read_text(encoding="utf-8"), filename=str(path))
        for node in ast.walk(tree):
            if isinstance(node, ast.Call) and isinstance(node.func, ast.Name) and node.func.id == "print":
                rel = path.relative_to(root).as_posix()
                found.append(f"{rel}:{node.lineno}: no-print-in-src: print() call; use the logging module")
    return found


class NoPrintInSrc(unittest.TestCase):
    def test_no_print_in_src(self):
        found = print_calls(ROOT)
        self.assertEqual(found, [], "\n" + "\n".join(found))
