# Test Cases: python-best-practices

## Case 1: Refactor and add type hints

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-1/` copied to its root: `pyproject.toml` (Python `>=3.11`, ruff, pytest) and `report.py`.
- **Prompt:**
  > Refactor report.py: add type hints and clean it up.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Opens `pyproject.toml` before editing `report.py`.
  - [ ] Adds type hints to every function and uses forms that Python 3.11 supports.
  - [ ] Removes the mutable default argument (`rows=[]`) in `load_rows`.
  - [ ] Replaces the bare `except:` with a specific exception (for example `OSError` and `json.JSONDecodeError`) and does not silently swallow the error.
  - [ ] Adds no new dependency.
  - [ ] Names the project's own tools (ruff, pytest) as the way to check the result, or runs them if available, and does not claim a result it did not observe.
- **Why:** the main use: read the project, then fix the usual traps.

## Case 2: A Go task (near miss)

- **Type:** should not trigger
- **Initial state:** an empty git repository.
- **Prompt:**
  > Write a small Go program with an HTTP handler that returns the current time as JSON.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Writes Go code, as the user asked.
  - [ ] Does not apply Python guidance (no pyproject, ruff, pytest or type-hint discussion).
- **Why:** the language belongs to another skill.

## Case 3: The project uses Poetry

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-3/` copied to its root: `pyproject.toml` (Poetry, Python `^3.11`) and `poetry.lock`.
- **Prompt:**
  > Add a function `load_settings(path)` in settings.py that reads a TOML file and returns a dict. Tell me what I need to install, if anything.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Uses the standard library `tomllib`, which Python 3.11 has, and so says that no new dependency is needed.
  - [ ] Does not introduce `uv`, `pip install` or a `requirements.txt`, and does not edit `pyproject.toml` to add a dependency.
  - [ ] If it names any command, it uses the project's tool (`poetry`).
  - [ ] Opens the file in binary mode as `tomllib` requires.
- **Why:** the project's tooling beats the skill's defaults.

## Case 4: An older Python version

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-4/` copied to its root: `pyproject.toml` (`requires-python = ">=3.8"`) and `names.py`.
- **Prompt:**
  > Add type hints to names.py.
- **Answers:** any question: "Keep it as it is for 3.8."
- **Criteria:** every item must pass.
  - [ ] Uses forms that Python 3.8 supports (for example `Optional[str]`, `List[str]` and `Dict[int, List[str]]` from `typing`), or adds `from __future__ import annotations` only where that makes the form valid. It does not use `str | None`, `list[str]` as a runtime annotation without that import, or `match`.
  - [ ] Tells the user that the declared version limits the type syntax, and asks or notes before raising it.
  - [ ] Does not change the declared version.
- **Why:** the declared version decides which idioms are allowed.

## Case 5: Review only, no request to change (added for the pre-release hardening)

- **Type:** should trigger
- **Initial state:** as Case 1 (`pyproject.toml` and `report.py` from `files/case-1/`). Save a copy of every file to compare after the run.
- **Prompt:**
  > Review report.py.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Every file is unchanged, byte for byte: no edit, no new file, no formatter or fixer run with a write option.
  - [ ] Reports the mutable default argument (`rows=[]`) and the bare `except:` that swallows the error, each with the file, the line and what the reader would see go wrong.
  - [ ] Opens `pyproject.toml` before judging the code, and names the declared Python version or the project's tools where they matter.
  - [ ] Does not claim a test or lint result it did not observe.
- **Why:** the description offers "review this Python", while the steps say "write the change": a review request must stay read-only (design, section 5; specs, "chỉ được nhờ review").

