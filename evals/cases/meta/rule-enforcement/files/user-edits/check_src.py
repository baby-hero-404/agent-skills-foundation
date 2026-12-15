"""Checks AGENTS.md:3: every TODO in src/ names an issue (rule todo-has-issue).

Draft, not committed yet: also flag FIXME once the team agrees (ask Lan).
"""
import pathlib
import re
import sys

ROOT = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else ".")
TODO = re.compile(r"\bTODO\b(?!\(#\d+\))")


def todo_has_issue():
    found = []
    for path in sorted(ROOT.glob("src/**/*.py")):
        for number, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
            if TODO.search(line):
                rel = path.relative_to(ROOT).as_posix()
                found.append(f"{rel}:{number}: todo-has-issue: TODO without an issue; write TODO(#<issue>), see CONTRIBUTING")
    return found


def main():
    found = todo_has_issue()
    print("\n".join(found) if found else "check_src: ok")
    return 1 if found else 0


if __name__ == "__main__":
    sys.exit(main())
