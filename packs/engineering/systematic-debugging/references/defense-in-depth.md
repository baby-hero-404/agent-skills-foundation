# Defense in depth

Read this after you have found and fixed the cause of a bug that came from invalid data.

One check at one place can be bypassed by another code path or a later refactor. Check at every layer the data passes through, so the same mistake cannot happen again.

## Layers

1. **Entry point:** reject plainly invalid input at the boundary (empty, wrong type, missing path).
2. **Business logic:** confirm the data makes sense for this operation, even if it passed the entry check.
3. **Environment guard:** refuse operations that are dangerous in a specific context, for example writing outside a temporary folder while tests run.
4. **Diagnostics:** log the value and the call context just before a risky operation, so the next failure is easy to trace.

## How to apply

1. Trace the data flow from where the bad value began to where it did harm.
2. List every point the data passes through.
3. Add a check at each point that fits the layers above. Do not add checks that duplicate each other exactly.
4. Test each layer by bypassing the one before it and confirming the next one catches the problem.

Each added check needs a test that fails without it. Do not add checks for cases that cannot occur.
