---
name: python-best-practices
description: Guides writing, refactoring and reviewing Python code, covering typing, errors, async, testing and packaging. Reads the project configuration first (pyproject.toml, lockfile, lint settings, Python version) and follows it over any default. Use for "add type hints", "refactor this module", "review this Python", or pytest, asyncio, ruff. Not for other languages.
metadata:
  version: "0.1.2"
  origin: "Brought up to standard from python-best-practices at https://github.com/sunshine12396/prompt_base/tree/b68124b17284f6f6ade6fea46f31811729392b29/packs/pack-backend/skills/python-best-practices. Wording and examples are written for this project; project-specific tool preferences are not carried over."
---

# Python Best Practices

Write Python that the next person can read and debug. The project's own settings always beat the defaults here: this skill tells you what to look for and what usually goes wrong, not which tools to prefer.

## When not to use

- The code is not Python: use the skill for that language (for example `golang-best-practices` for Go) if one is installed.
- The task is about a web framework, database layer or data library: still read this skill, then load [references/frameworks-and-data.md](references/frameworks-and-data.md) only if the project uses one.
- The user wants a new feature specified before coding: use a spec-authoring skill if one is installed.

## Review only

When the user asks only for a review ("review this", "check this module", "what is wrong with this"), change nothing: no edit, no new file, no formatter or fixer with a write option. Report findings with the file, the line and what the reader would see go wrong, and say in the first line of the review which Python version the project declares and which test, lint and type-check tools it configures (read them first, as in Step 1). If the user also asks for the fix ("review and fix"), report the findings first, then follow the Steps. If a code-review skill is installed, it owns the review process; this skill adds only the Python-specific checks.

## Steps

1. **Read the project first.** Open `pyproject.toml` (or `setup.cfg`, `requirements*.txt`, `tox.ini`), the lockfile, `.python-version`, and the lint, type-check and test settings. Note: the declared Python version, the package manager and the commands the project uses to test, lint and format. Use those commands and do not switch the package manager, formatter or type checker.
2. **Match the declared Python version.** Write only syntax and library features that version supports. If it is older than a feature you want (for example `X | None` unions or `match` before 3.10), use the older form, tell the user, and ask before raising the version.
3. **Follow the code that is already there:** layout, naming, framework, logging and error style. Apply the defaults below only to new code or where the project has no convention.
4. **Write the change,** avoiding the traps below.
5. **Do not add a dependency** without asking. Prefer the standard library when it covers the need. If one is needed, name it, say why, and add it with the project's own package manager, pinned, in the project's environment (never globally).
6. **Check your work with the project's commands:** format, lint, type-check, then the tests, and fix what they report. If you cannot run them, say so and name the commands the user should run. Report the real output, not an expectation.

## Traps to avoid

- A list or dict as a default argument, as in `def f(items=[])`, which is shared between calls. Default to `None` and build the value inside.
- Swallowing errors: a bare `except:`, or `except Exception: pass`. Catch the specific error you can handle, and keep the cause when you re-raise (`raise NewError(...) from err`).
- Logging and raising the same error at every layer. Handle it once, at the edge.
- Blocking calls (`time.sleep`, synchronous network or database calls) inside `async def`.
- Starting a background task and dropping its reference, so it can be cleaned up before it finishes.
- Building SQL, shell commands or file paths from outside input with string formatting. Use parameters and the safe APIs.
- Opening files, connections or locks without `with` or `async with`.
- Naive datetimes. Use timezone-aware values and store UTC.
- `print` for diagnostics in library or service code. Use the `logging` module.
- Type hints that say nothing: `Any` in public functions where a concrete type, a `Protocol` or a generic would do.

## Defaults for new code (use only when the project has no convention)

- Type hints on every public function and method; validate data once, where it enters the program.
- Plain functions and modules first. A class only when state and the behavior that uses it belong together.
- Pass dependencies in as arguments instead of creating clients at import time.
- Tests with the framework the project already uses; cover the success path and at least one failure path, and make each test independent of the others.
- Standard library first: `pathlib`, `dataclasses`, `tomllib` (3.11 and later), `enum`, `functools`.

## Output

Return code that follows the project's conventions. In the final verification note, name the project's configured lint, type-check and test commands even if you could not run them. For each named check, record the observed result or the reason it remains unrun. Include any version limit or dependency question.

## Edge cases

- **The project uses a tool this skill does not mention:** follow the project's tool.
- **No configuration exists:** say so, pick the simplest choice (standard library, the Python on the machine) and state it as an assumption.
- **The user asks for an older or newer style than the project uses:** follow the user and mention the mismatch.
