# Agent rules

Goals and scope: `docs/vision.md`. Modules and contract: `docs/design.md`. Decisions: `docs/decisions/`.

- Only `src/store.py` reads or writes the recipe file.
- Keep the recipe file a JSON list of `{"title": ...}` objects, in the order added.
- Add a test with every change to `src/`.
- Run `make check` before saying a change is done.
