---
name: test-hygiene
description: Audit or clean up existing tests. Identify useless assertions, mock echoes, duplicates, timing risks, stale tests, misleading names and implementation coupling with file and line evidence. Read-only by default. Not for writing a failing test, reviewing a diff or diagnosing the cause of a failure.
license: MIT
metadata:
  version: "0.1.5"
  origin: "Written for this project. The problem categories follow the ideas of skills/test-hygiene in https://github.com/sunshine12396/prompt_base/tree/e5c90d49ee904dcd4338fc9cab48c2fbe37f277b/skills/test-hygiene and the rule for expected values follows https://github.com/alemtuzlak/skills/blob/3a54b3ba6dc2a52f47e3e1f56d9da931879e5695/skills/test-hygiene/SKILL.md; neither states a license, so no text was copied."
---

# Test Hygiene

A green test is only worth keeping if it turns red when the behavior it names breaks. For every test you look at, ask: "If this behavior were wrong, would this test fail?" Report the tests where the answer is no, with the proof, and leave every file as it was.

## When not to use

- The user wants a test written for a bug or a new behavior: use a test-first skill (for example `test-driven-development`).
- The user wants a diff reviewed: use a review skill (for example `code-review`). It checks whether the change is tested; this skill checks whether existing tests mean anything.
- The user wants to know why a test fails: use a debugging skill (for example `systematic-debugging`).

## Steps

1. **Scope.** Audit the test files or folders the user names. If they name none, find the test folder from the project's own configuration (`pyproject.toml`, `package.json`, `go.mod`, `Makefile`, CI files) and say which one you chose. If they ask about "the tests of my change", ask which files; this skill does not read git history.
2. **Read each test next to the code it tests.** Never open a file that may hold secrets (`.env`, keys, credentials, tokens) to judge a test; if a test reads one, report its path only. For each test, write down the behavior its name promises, its input, what it asserts, and which code path it exercises. Open the code under test; a test cannot be judged from its own file.
3. **Look for these problems.** Each type needs its own evidence, named in the list below; a suspicion without that evidence is not a finding.
   - **No real assertion:** the test calls code and asserts nothing, or only that no exception was raised when that is not the behavior. Evidence: a wrong result the test would still pass.
   - **Echoes a mock:** the value asserted is the value a mock was told to return, so the code under test is never checked. The expected value must come from the requirement, not from the code or the mock. Evidence: the mock line and the assertion that repeats it.
   - **Duplicate:** two tests run the same path from the same preconditions and check the same behavior. Other literal values (another ID, another price) do not make a second path when they cross no boundary and take no other branch. Same output is not enough either: a test through a cache and one through the store cover different paths, and two inputs on either side of a boundary are two tests. Evidence: both tests, and that no path or boundary is lost. A second input on the same path can still catch a result that is hard-coded or ignores its input: `double(3) == 6` passes for a function that always returns 6, `double(7) == 14` does not. So still report the pair as a duplicate, and propose merging it into one parameterized test that keeps both inputs, not removing one.
   - **Flaky:** the result depends on the real clock, the date, sleep, order, randomness or the network, so correct code can fail. Also look inside the code under test: a default such as today's date, used because the test passes no value, counts. Evidence: the line that reads it, and when the test would fail. Say whether you observed a flake or only see the risk; a failure that is years away is still a finding.
   - **Stale:** it tests code or a requirement that no longer exists, or is skipped without a reason that still holds. Evidence: where the requirement or code was removed or changed, or the skip and why its reason no longer holds.
   - **Tied to implementation:** it asserts private helpers or the order of internal calls that no requirement fixes, so a correct refactor breaks it. Evidence: the assertion, and a correct change that would turn it red.
   - **Misleading name:** the name promises a behavior the body does not check. Evidence: the promise in the name, and what the body checks instead.
4. **Keep what looks odd but is right.** A mock at an I/O boundary that still lets the real logic run is fine. Asserting that a side effect happens exactly once is fine when "once" is the contract (one email, one charge). List these under **Checked and fine** with one line each, so the user sees they were looked at. A test that matches a type in step 3 goes in the table, not here, even when its risk is small or the proposal keeps it. Before you answer, compare your report with the list of tests from step 2: every test is in the table or under **Checked and fine**, by name.
5. **Run the suite only when it adds evidence and the user asked or agreed.** Use the project's own test command and say where it comes from (file and line). If it cannot run (missing runner, dependency or service), report what you found by reading and mark it "not run". Never install anything: if a run needs a missing package or tool, say which and ask. Run no command other than that test command and the copy steps of step 8 unless the user names it; ask first.
6. **A test that fails and you cannot tell whether the code or the test is wrong:** ask the user which behavior is intended, and end the turn before editing any file. The test may be the only place the requirement is written down, and a request to make the suite green does not say which behavior is intended. Never delete, skip, mark expected-to-fail or loosen a test to get a green run; changing its expected value to match the code is loosening it.
7. **Propose, do not apply.** Give one proposal per finding. Before proposing to remove a test, name the behavior it covers and where else that behavior is still covered; if nothing else covers it, propose a fix instead. Edit a test only after the user approves that finding. After the edit, open the file again and show the changed `file:line`; run that test with the project's command if the user agreed to runs, and report its result or "not run".
8. **Proof by breaking the code is opt-in.** To show whether a test catches a bug, you may offer to break the code on purpose. When the user asks you to prove or show it, reading the code is not proof, so make that offer. Either way, say which change, ask, and end the turn before changing any code. Saying you will work in a copy is not consent; only the user's answer is. After a yes: in a temporary copy outside the repository whose path you state, run the test green, make the change, run it again, then remove the copy. Never edit the user's working tree for this. After a no: break nothing, and report what reading shows, marked "not proven by a run".

## Output

```markdown
## Test hygiene: <what was audited>

| # | Type | File:line | Problem | Evidence | Proposal |
| --- | --- | --- | --- | --- | --- |
| 1 | Echoes a mock | <path>:<line> | <what could break unnoticed> | <the line or input that shows it> | <one change> |

**Checked and fine:** <tests that look suspicious but are right, one line each, or "none">
**Run:** <the command and its result, or "not run: <reason>">
**Not checked:** <files skipped and why, or "nothing">
```

## Examples

**Input:** "Are these tests worth anything?" `test_total` mocks `compute_total` to return 42 and asserts the result is 42; `test_send_once` asserts the mailer is called once.
**Output:** Finding 1: `test_total` echoes the mock; `compute_total` could return anything and the test still passes. Proposal: assert the total of a known cart computed from the price rules. `test_send_once` is under **Checked and fine**: one email per order is the contract. No file is edited.

## Edge cases

- **No tests found:** say where you looked and stop.
- **A large suite:** audit in passes by file and list what you did not reach under **Not checked**.
- **Every test looks fine:** say what you checked in each category. Do not invent findings.
