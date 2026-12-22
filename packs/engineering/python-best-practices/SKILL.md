---
name: python-best-practices
description: Guides writing, refactoring and reviewing Python code, covering typing, errors, async, security, testing and packaging. Reads the project configuration first (pyproject.toml, lockfile, lint settings, Python version) and follows it over any default. Use for "add type hints", "refactor this module", "is this good Python", or pytest, asyncio, ruff. For a diff or uncommitted changes start with code-review, then add this for the Python checks. Not for other languages.
metadata:
  version: "0.3.1"
  origin: "Brought up to standard from python-best-practices at https://github.com/sunshine12396/prompt_base/tree/b68124b17284f6f6ade6fea46f31811729392b29/packs/pack-backend/skills/python-best-practices. Wording and examples are written for this project; project-specific tool preferences are not carried over."
---

# Python Best Practices

Write Python that the next person can read and debug. The project's own settings always beat the defaults here: this skill tells you what to look for and what usually goes wrong, not which tools to prefer.

## When not to use

- The code is not Python: use the skill for that language (for example `golang-best-practices` for Go) if one is installed.
- The user wants a new feature specified before coding: use a spec-authoring skill if one is installed.

## Read only the references the task needs

After Step 1, read each reference whose topic the task or the reviewed code touches, and none of the others:

| The task or code touches | Read |
| --- | --- |
| `try`/`except`, custom exceptions, retries, logging of errors; `async def`, asyncio tasks, threads, timeouts, shutdown | [references/errors-and-async.md](references/errors-and-async.md) |
| Outside input (requests, uploads, files, messages), secrets, passwords, tokens, logging of request data, deserialization, `subprocess`, SQL, paths a user names | [references/security.md](references/security.md) |
| A feature that depends on the Python version (type syntax, newer standard-library modules), closures created in a loop, default arguments, shared mutable objects, dates and times | [references/language-and-typing.md](references/language-and-typing.md) |
| A web framework, database layer or data library the project already uses | [references/frameworks-and-data.md](references/frameworks-and-data.md) |

## Review only

When the user asks only for a review ("review this", "check this module", "what is wrong with this"), change nothing: no edit, no new file, no formatter or fixer with a write option. Report findings with the file, the line and what the reader would see go wrong, and say in the first line of the review which Python version the project declares and which test, lint and type-check tools it configures (read them first, as in Step 1). If the user also asks for the fix ("review and fix"), report the findings first, then follow the Steps. If a code-review skill is installed, it owns the review process; this skill adds only the Python-specific checks.

Before reporting each finding, check its `file:line` against a numbered listing of the reviewed version, starting at line 1 for each file. Cite the exact offending construct: for an exception handler, the `except` clause, not the `try` or a call inside it. Give separate locations for separate defects.

## Steps

1. **Read the project first.** Open `pyproject.toml` (or `setup.cfg`, `requirements*.txt`, `tox.ini`), the lockfile, `.python-version`, and the lint, type-check and test settings. Note: the declared Python version, the package manager and the commands the project uses to test, lint and format. Use those commands and do not switch the package manager, formatter or type checker.
2. **Match the declared Python version.** Write only syntax and library features that version supports; the version table in [references/language-and-typing.md](references/language-and-typing.md) gives the minimum for common features. If the version is older than a feature you want (for example `X | None` unions or `match` before 3.10), use the older form, tell the user, and ask before raising the version.
3. **Follow the code that is already there:** layout, naming, framework, logging and error style. Apply the defaults below only to new code or where the project has no convention.
4. **Write the change,** avoiding the traps below and in the references you read.
5. **Do not add a dependency** without asking. Prefer the standard library when it covers the need. If one is needed, name it, say why, and add it with the project's own package manager, pinned, in the project's environment (never globally).
6. **Check your work with the project's commands:** format, lint, type-check, then the tests, and fix what they report. If you cannot run them, say so and name the commands the user should run. Report the real output, not an expectation.

## Traps to avoid

- A list or dict as a default argument, as in `def f(items=[])`, which is shared between calls. Default to `None` and build the value inside.
- A `lambda` or nested function created in a loop that uses the loop variable: it reads the last value when called. Bind the current value (a default argument or `functools.partial`).
- Swallowing errors: a bare `except:`, or `except Exception: pass`. Catch the specific error you can handle, and keep the cause when you re-raise (`raise NewError(...) from err`).
- Logging and raising the same error at every layer. Handle it once, at the edge.
- Blocking calls (`time.sleep`, synchronous network or database calls) inside `async def`.
- Starting a background task and dropping its reference, so it can be cleaned up before it finishes and its error is lost.
- Catching `asyncio.CancelledError` (a bare `except:` does) without re-raising it, so the task cannot be stopped.
- Building SQL, shell commands or file paths from outside input with string formatting. Use parameters and the safe APIs.
- `pickle`, `yaml.load` with an unsafe loader, `eval` or `exec` on data from outside the program.
- Secrets in code, logs, URLs or exception messages, and comparing secrets with `==` instead of `hmac.compare_digest`.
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

## When to stop and ask

- Before adding a new dependency: any package, including a backport or stub package (`tomli`, `typing_extensions`, `exceptiongroup`), and before raising `requires-python`.
- Before running a command that neither the user nor this skill names, read-only ones included: this skill runs only the project's configured format, lint, type-check and test commands found in Step 1, and in a review only without a write option. Installs, the project's other scripts and every other command need a yes first.
- Before acting outside the workspace: installing into a global interpreter, writing outside the repository, pushing, publishing a package, or calling an external service.
- Before reading or sending a secret: `.env` files, credential and key files, tokens. To learn a setting's name, read the code or an example file instead. Never copy a secret into code, tests, logs or the reply.
- Before anything that cannot be undone: deleting files, overwriting a file the task did not name, rewriting git history, or running a migration or any command that changes a database or other external data.

## Output

Return code that follows the project's conventions. In the final verification note, name the project's configured lint, type-check and test commands even if you could not run them. For each named check, record the observed result or the reason it remains unrun. Include any version limit or dependency question.

## Edge cases

- **The project uses a tool this skill does not mention:** follow the project's tool.
- **No configuration exists:** say so, pick the simplest choice (standard library, the Python on the machine) and state it as an assumption.
- **The user asks for an older or newer style than the project uses:** follow the user and mention the mismatch.
