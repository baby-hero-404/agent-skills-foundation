# Language traps and version limits

Load this when the change depends on the Python version (type syntax, newer standard-library modules), or touches closures created in a loop, default arguments, shared mutable objects, or dates and times.

## Traps

| Trap | What goes wrong | Fix |
| --- | --- | --- |
| Mutable default: `def f(items=[])` | One list is shared by every call | Default to `None` and build the value inside |
| Late binding: a `lambda` or nested `def` created in a loop that uses the loop variable | The function reads the variable when it is called, after the loop has ended, so every function sees the last value | Bind the current value: `lambda name=name: run(name)`, `functools.partial(run, name)`, or a factory function |
| Aliasing: `b = a`, `[[0] * 3] * 3`, storing a list or dict a caller passed in | Changing one name changes the other; all rows are the same list | Copy what you will change: `list(a)`, `a.copy()`, `copy.deepcopy` for nested data, a comprehension for rows |
| Changing a list or dict while iterating over it | Items are skipped, or `RuntimeError` | Iterate over a copy, or build a new collection |
| Naive datetimes: `datetime.now()`, `datetime.utcnow()` (deprecated in 3.12) | Wrong times across time zones and daylight saving; naive and aware values cannot be compared | `datetime.now(timezone.utc)`, store UTC, convert for display with `zoneinfo` (3.9 and later) |
| `is` to compare values (`x is 1000`, `s is "a"`) | The result depends on object caching | Use `==`; keep `is` for `None` and sentinel objects |
| Floats for money | Rounding errors | `decimal.Decimal` or integer cents |
| A local file named like a standard module (`json.py`, `logging.py`) | The import loads the local file | Rename the local file |

## Version table

| Feature | Minimum | On older versions |
| --- | --- | --- |
| `typing.Protocol`, `TypedDict`, `Literal`, `Final` | 3.8 | the `typing_extensions` package (a dependency) |
| `list[str]`, `dict[str, int]` evaluated at runtime | 3.9 | `typing.List`, `typing.Dict` |
| `zoneinfo`, `str.removeprefix`, `asyncio.to_thread`, `Path.is_relative_to` | 3.9 | write the step by hand or ask about a package |
| `X \| None` evaluated at runtime | 3.10 | `Optional[X]`, `Union[X, Y]` |
| `match` statement | 3.10 | `if` / `elif` |
| `dataclass(slots=True, kw_only=True)`, `typing.TypeAlias` | 3.10 | `__slots__` by hand; a plain assignment for the alias |
| `tomllib` | 3.11 | the `tomli` package (a dependency) |
| `asyncio.TaskGroup`, `asyncio.timeout` | 3.11 | see [errors-and-async.md](errors-and-async.md) |
| `ExceptionGroup`, `except*` | 3.11 | collect the errors and raise one exception that holds them |
| `typing.Self` | 3.11 | a `TypeVar` bound to the class |
| `itertools.batched` | 3.12 | a loop with `itertools.islice` |
| `def f[T](x: T)` and the `type` statement, `typing.override` | 3.12 | `TypeVar` and `TypeAlias`; `typing_extensions` (a dependency) |

- `from __future__ import annotations` (3.7 and later) only delays the evaluation of annotations. It does not make `list[str]` or `X | None` valid in runtime expressions (type aliases, `cast`, `isinstance`), and tools that evaluate annotations at runtime may still fail on an older version.
- A backport package (`tomli`, `typing_extensions`, `exceptiongroup`) is a new dependency unless the project already has it.

## Typing at public boundaries

- `Any` in a public signature turns off checking for every caller. Prefer a concrete type, a `Protocol` for "anything with these methods", or a generic.
- Narrow a value before using it (`isinstance`, `is None`). Do not silence the type checker with `cast` or `# type: ignore` without a comment that says why.
- Keep the project's type checker and its strictness; do not switch checkers.

## Verification

- Run the project's type checker, which targets the declared version through its configuration, and the tests on the lowest supported version when CI has one.
- For a late-binding or aliasing fix, a test that creates two items and asserts that each keeps its own value.

## Sources

Python documentation: [What's New in Python](https://docs.python.org/3/whatsnew/index.html) (3.8 to 3.12), [Programming FAQ: lambdas defined in a loop](https://docs.python.org/3/faq/programming.html#why-do-lambdas-defined-in-a-loop-with-different-values-all-return-the-same-result), [datetime](https://docs.python.org/3/library/datetime.html). The version table and the deprecation of `datetime.utcnow` were checked on 2026-12-18.
