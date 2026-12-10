# Frameworks and data libraries

Load this only when the project already uses one of these. Follow the version and the conventions the project has; these are the points that most often go wrong.

## Web frameworks (FastAPI, Django, Flask and similar)

- Keep request handlers thin: parse input, call plain functions, shape the output. Business rules live in functions that do not import the framework, so they can be tested without a server.
- Validate input where it enters, with the framework's own mechanism, and return a clear error for each distinct failure.
- Translate internal errors to status codes in one place. Never return a traceback to a client.
- Take configuration from the environment or the project's settings module; never commit secrets.

## Database layers (SQLAlchemy, Django ORM and similar)

- Use parameters, never string formatting, for values in queries.
- Watch for one query per row inside a loop (the N+1 problem). Load related rows in one query when you will use them.
- Keep a transaction as short as the work needs, and handle failure by rolling back.
- Change the schema through the project's migration tool, not by hand.

## Async code

- Do not call blocking code from `async def`; use the async library or move the call to a thread.
- Keep references to tasks you start, wait for them, and give each outside call a timeout.

## Data libraries (NumPy, pandas, Polars)

- Prefer vectorized operations to row-by-row loops, and check data types and missing values at the start.
- Keep a data step reproducible: fixed inputs, fixed random seeds, and code in modules instead of only in a notebook.
