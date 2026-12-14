# Design

## Modules

- `src/store.py`: reads and writes the recipe file. No other module touches the file.
- `src/app.py`: the command line. Calls `store` only.

## Contract

- The recipe file is a JSON list of objects `{"title": <string>}`, in the order the recipes were added.
- A missing file means an empty list.

## Scope 2

- `store.find(path, word)` returns the recipes whose title contains `word` after `casefold()`, in file order.
- `app.py find <word>` prints their titles, one per line.

Decisions: [0001](decisions/0001-json-file.md).
