import sys
from pathlib import Path

from store import add, load


def main() -> int:
    path = Path("recipes.json")
    if len(sys.argv) > 1:
        add(path, " ".join(sys.argv[1:]))
    for item in load(path):
        print(item["title"])
    return 0


if __name__ == "__main__":
    sys.exit(main())
