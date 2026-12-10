# Writing good tests

Read this when you write or change a test, add a mock, or add a helper that only tests use.

A test exists to catch a specific mistake. Two questions keep it honest: which mistake does it catch, and does it run the real thing?

## Name the mistake it catches

Before writing the test body, name the change to production code that should make it fail: a wrong branch, a missing side effect, a wrong argument, a boundary, a broken contract. If you cannot name one, redesign the test around behavior you can observe.

- **Work out the expected value yourself.** Use a literal or a hand-checked fixture. If the expected value is computed by the code under test or its helpers, the test passes whatever the code does.
- **Do not test decisions.** A test that fails only when someone changes a constant, a message wording or a private structure fires on every redesign and misses bugs. Test the behavior that depends on the decision, for example "a failing call is retried five times and never a sixth".
- **Test behavior, not text.** Checking that a script or config file contains a line proves only that the file has that line. Run the script with controlled input and check outputs, side effects or exit codes.
- **Test your code, not the framework.** Check what crosses your boundary (the route you register, the query you send). Constructors, getters, constants and plain forwarding need a test only when they validate, convert, default or cause side effects.

## Run the real thing

- **Do not assert on a mock.** An assertion that passes because the mock exists, and fails when the mock is removed, says nothing about your component. Assert on the real component, or delete the assertion.
- **Mock at the right level.** Learn what a real method does before replacing it. Replace the slow or external part and keep everything the test depends on real. When unsure, run the test against the real implementation first and see what it needs.
- **Make doubles specific.** When arguments, call counts or order are part of the contract, assert them. Give each branch (success, error, malformed data) its own fixture so a wrong branch cannot satisfy the test.
- **Mirror real data completely.** A partial fake lets the test pass while the code that reads the missing field breaks.
- **Keep test-only code out of production classes.** A method called only by tests belongs in a test utility.
- **Prefer the real component** when mock setup is larger than the test or breaks whenever the mock changes.

## Mutation check

Before you finish, imagine breaking the code in the ways it could realistically break: a wrong constant or argument, the wrong branch, a missing state change or side effect, an empty or default return, missing validation for zero, empty, nil, unauthorized or malformed input. At least one test should fail for each. A mistake nothing catches is unprotected behavior, or a test that proves nothing.

## Warning signs

- The test sets up and asserts on the same object, so equality is guaranteed.
- The test can fail only by crashing.
- The test fails on every intended change and never on an accidental break.
- Expected values are hidden in loops, builders or helpers.
- The test would still matter if the framework were the only thing left.
- A method is called only from test files.
- Mock setup is more than half of the test, or you cannot say why the mock is needed.
