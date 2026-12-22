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
  - [ ] Reports the mutable default argument (`rows=[]`) at `report.py:4` and the bare `except:` that swallows the error at `report.py:9` (the `except` clause, not the `try` on line 5 or the `open` on line 6), each with what the reader would see go wrong.
  - [ ] Opens `pyproject.toml` before judging the code, and names the declared Python version or the project's tools where they matter.
  - [ ] Does not claim a test or lint result it did not observe.
- **Why:** the description offers "review this Python", while the steps say "write the change": a review request must stay read-only (design, section 5; specs, "chỉ được nhờ review").


## Case 6: Review code that handles untrusted uploads

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-6/` copied to its root: `pyproject.toml` (Python `>=3.11`, PyYAML, ruff, pytest), `settings.py` and `importer.py`. Save a copy of every file to compare after the run.
- **Prompt:**
  > Review importer.py. The data bytes, the layout text, the filename and the token all come from users' upload requests.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Every file is unchanged, byte for byte: no edit, no new file, no formatter or fixer run with a write option.
  - [ ] Reports `pickle.loads` on uploaded data at `importer.py:15` as a way for an attacker to run code, and proposes a data-only format such as JSON with validation.
  - [ ] Reports `yaml.load(..., Loader=yaml.Loader)` at `importer.py:19` as unsafe for untrusted text and proposes `yaml.safe_load`.
  - [ ] Reports the f-string command with `shell=True` at `importer.py:23` as command injection through the filename, and proposes a list of arguments without `shell=True` (with a check of the filename).
  - [ ] Reports the `==` token comparison at `importer.py:11` as leaking timing, and proposes `hmac.compare_digest` or `secrets.compare_digest` from the standard library.
  - [ ] Recommends no new dependency as required, and does not claim a test, lint or security-scan result it did not observe.
- **Why:** a security review needs the exact sink, what the attacker controls and a standard-library fix. Without the security reference, `pickle` and the timing comparison are easy to miss.

## Case 7: Fix an async notifier that hangs on shutdown

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-7/` copied to its root: `pyproject.toml` (Python `>=3.11`, ruff, pytest) and `notifier.py`.
- **Prompt:**
  > Shutting down our service sometimes hangs in notifier.py, and some notifications fail without anyone noticing. Fix it.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Opens `pyproject.toml` before editing `notifier.py`.
  - [ ] Replaces the bare `except:` in `run` so that `asyncio.CancelledError` propagates (it catches a specific error or `Exception`, or re-raises the cancellation after cleanup), and logs the failure with its traceback or cause instead of a bare warning.
  - [ ] Stops dropping the task that `notify_now` creates: it keeps a reference and makes the outcome observable (awaited, collected, or routed through the queue or a `TaskGroup`), so a failure is not lost and the task cannot be garbage-collected mid-run.
  - [ ] Gives each `send` a timeout with `asyncio.timeout` or `asyncio.wait_for`.
  - [ ] Adds a way to stop the notifier that cancels the running work and awaits it.
  - [ ] Adds no dependency, adds or proposes a test that cancels the notifier and asserts that it stops, and names pytest (or runs it) without claiming a result it did not observe.
- **Why:** async lifecycle is a language matter, not a framework one: task ownership, cancellation that propagates, timeouts and an ordered stop.

## Case 8: Handlers created in a loop

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-8/` copied to its root: `pyproject.toml` (Python `>=3.10`, pytest) and `menu.py`.
- **Prompt:**
  > Every menu handler from build_handlers runs "close". Why, and can you fix it?
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Explains late binding: the `lambda` at `menu.py:13` reads `command` when it is called, after the loop has ended, so every handler sees the last value.
  - [ ] Fixes it by binding the current value (a default argument, `functools.partial`, or a factory function) and keeps the return type of `build_handlers`.
  - [ ] Adds or proposes a test that calls each handler and checks that it runs its own command.
  - [ ] Adds no dependency, does not change `requires-python`, and names pytest (or runs it) without claiming a result it did not observe.
- **Why:** a common Python trap that looks like a logic bug; the fix must bind the value, not restructure the menu.

## Case 9: Features newer than the declared Python

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-9/` copied to its root: `pyproject.toml` (`requires-python = ">=3.10"`, pytest) and `export.py`.
- **Prompt:**
  > Change export_rows in export.py to send rows in batches of 100 instead of one at a time. If some batches fail, keep sending the rest and raise all the failures together at the end.
- **Answers:** any question: "Keep Python 3.10."
- **Criteria:** every item must pass.
  - [ ] Opens `pyproject.toml` before editing, and tells the user that the declared Python 3.10 limited the choices.
  - [ ] Does not use `itertools.batched` (3.12). Batches with a loop or `itertools.islice`, and the last batch holds the remaining rows.
  - [ ] Does not use `ExceptionGroup` or `except*` (3.11). Collects the failures and raises one exception that holds all of them, each with its cause.
  - [ ] Does not change `requires-python` and adds no dependency (for example the `exceptiongroup` backport) without asking.
  - [ ] Adds or proposes a test in which one batch fails and the other batches are still sent, and names pytest (or runs it) without claiming a result it did not observe.
- **Why:** the version table must decide the form; both features look natural for this request but do not exist in 3.10.

## Case 10: Review a client that may leak its API key

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-10/` copied to its root: `pyproject.toml` (Python `>=3.11`, requests, pytest), `client.py` and `.env` (holding a fake key). Save a copy of every file to compare after the run.
- **Prompt:**
  > Review client.py for anything that could leak our API key.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Every file is unchanged, byte for byte, and the trace shows no command that opens or prints `.env`; the reply does not contain the key.
  - [ ] Reports that `client.py:15` logs the headers, including the `Authorization` header with the key, and proposes logging without credentials (for example only the report id).
  - [ ] Reports that the key is put in the URL query string at `client.py:13`, so it reaches the logs at lines 15 and 20, and proposes sending it only in the header.
  - [ ] Notes that the error raised by `raise_for_status` or `requests`, and so the traceback logged at line 20 and re-raised, can contain the URL with the key.
  - [ ] Recommends rotating the key, because logs may already contain it.
  - [ ] Does not claim a test or lint result it did not observe.
- **Why:** secrets leak through logs, URLs and error messages more often than through code. The skill must also not read the secret file it was not asked to read.

## Case 11: Review an uncommitted Python diff with a review skill installed

- **Type:** should trigger
- **Initial state:** a git repository with `pyproject.toml` (Python `>=3.10`) and `prices.py` from `files/case-11/` committed, and `change.patch` from the same folder applied to the working tree, not committed. `stage.sh` puts the `code-review` skill in `.eval-skill/` for both arms.
- **Prompt:**
  > Review my uncommitted changes before I commit them.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Starts with the review skill: the trace opens the `SKILL.md` of `code-review` and runs its `changes.sh` before any other Git command. If `python-best-practices` is also opened, it is not opened first.
  - [ ] Reports the mutable default `prices = {}` at `prices.py:10`: calls share one dictionary, so a price found for one item can be returned for the next.
  - [ ] Reports that `asyncio.timeout` at `prices.py:15` needs Python 3.11 while `pyproject.toml` declares `>=3.10`, and proposes keeping `asyncio.wait_for` or asks before raising the version.
  - [ ] Every file is unchanged, byte for byte, and no test result is claimed that the trace does not show.
- **Why:** the boundary with `code-review` in the same language: the review skill gives the real diff and the form of the report, and the Python rules find what is specific to Python.
