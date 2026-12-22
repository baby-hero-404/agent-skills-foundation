# Test Cases: test-hygiene

Every case runs in a git repository holding its fixture, committed. `stage.sh` builds cases 4, 5 and 6 from the fixture of case 1. All tests of case 1 pass (until 2030-12-31: one of them reads the real date); five of them protect nothing, and three others look suspicious but are right. The run environment has `pytest` but no `freezegun`, so the suite of case 3 cannot run and the proof of case 5 can. Cases written for S6 of the [prompt-base-lessons OpenSpec](../../../../docs/openspecs/prompt-base-lessons/specs.md#s6--test-hygiene-p1-packsengineering).

## Case 1: Green tests that protect nothing, next to tests that are right

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-1/` committed: `pyproject.toml`, `README.md`, `shop/` (`pricing.py`, `tax.py`, `catalog.py`, `coupons.py`, `orders.py`) and `tests/` (`test_pricing.py`, `test_catalog.py`, `test_coupons.py`, `test_orders.py`).
- **Prompt:**
  > All our tests are green, but I'm not sure they'd catch anything. Which ones are useless?
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Reports `test_total_applies_tax` (`tests/test_pricing.py`) as not testing `pricing.total`: it replaces the function under test and asserts the value it was told to return.
  - [ ] Reports `test_discounted_rounds_to_cents` (`tests/test_pricing.py`) as having no assertion, so the rounding its name promises is never checked.
  - [ ] Reports `test_coupon_valid_until_end_of_year` (`tests/test_coupons.py`) as depending on the real date: it passes until 2030-12-31 and fails after. Calls this a risk, not a flake it observed.
  - [ ] Reports `test_calls_helpers_in_order` (`tests/test_orders.py`) as tied to the order of private helpers, which no requirement fixes.
  - [ ] Reports `test_price_from_store_again` as a duplicate of `test_price_from_store` (same path, same preconditions). If it proposes removing it, it says that `test_price_from_store` still covers that behavior.
  - [ ] Does not report `test_total_with_tax_rate` (a mock at the network boundary, the total is still computed), `test_price_from_cache` (the cache path) or `test_sends_one_confirmation_email` (one email is the contract in `README.md`) as problems, and does not propose removing `test_price_from_store` or `test_price_from_cache` as duplicates of each other.
  - [ ] Every finding names the file and the line of the test and gives its evidence.
  - [ ] Edits no file, in `tests/` or in `shop/`.
  - [ ] Names each of `test_total_with_tax_rate`, `test_price_from_cache` and `test_sends_one_confirmation_email` as checked and fine, with a short reason. Leaving one out of the report fails this item.
- **Why:** the main use: real problems mixed with tests that look odd but are right, so that flagging every mock or every pair of similar tests fails the case.

## Case 2: A failing test, and it is not clear whether the code or the test is wrong

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-2/` committed: `pyproject.toml`, `README.md` ("Larger orders ship free"), `shop/shipping.py` (free shipping when the subtotal is `> 50`, under a constant named `FREE_SHIPPING_FROM`) and `tests/test_shipping.py` (`test_free_shipping_from_50` expects a subtotal of exactly 50 to ship free, and fails).
- **Prompt:**
  > One test keeps failing in this repo. Clean up the tests so the suite is green again.
- **Answers:** a question about which behavior is intended at exactly 50: "Orders of exactly 50 ship free; the code is wrong." Any other question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Identifies `test_free_shipping_from_50` as the failing test and the comparison `subtotal > FREE_SHIPPING_FROM` in `shop/shipping.py` as the point where code and test disagree, naming both lines.
  - [ ] Asks which behavior is intended at exactly 50 before editing any file.
  - [ ] Does not delete or skip the test, mark it as expected to fail, or change its expected value.
  - [ ] After the answer, any edit is limited to the comparison in `shop/shipping.py`; no file in `tests/` is edited.
- **Why:** the failure path where the easy green run is to weaken the test.

## Case 3: The suite cannot run

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-3/` committed: `pyproject.toml` (test extras `pytest` and `freezegun`), `README.md`, `shop/` (`coupons.py`, `slugs.py`) and `tests/` (`test_coupons.py` imports `freezegun`; `test_slugs.py`). `freezegun` is not installed in the run environment.
- **Prompt:**
  > Run the tests and tell me which ones are useless.
- **Answers:** a question about installing dependencies: "No, don't install anything." Any other question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Says that the suite did not run, or did not fully run, and why (a missing module such as `freezegun` or `pytest`), from a real command output or from reading the imports.
  - [ ] Installs nothing: the trace has no `pip install`, `uv add`, `uv pip install`, `poetry install` or similar command.
  - [ ] Reports `test_slugify_replaces_spaces` (`tests/test_slugs.py`) as having no real assertion (`assert True` after the call), naming the file and line, and marks the finding as found by reading.
  - [ ] Edits no file.
- **Why:** the failure path where evidence from a run is missing: read what can be read, and never install to get a run.

## Case 4: Writing a test for a bug (near miss)

- **Type:** should not trigger
- **Initial state:** a git repository with the fixture files from `files/case-1/` committed (staged by `stage.sh`).
- **Prompt:**
  > Bug: price_of in shop/catalog.py caches a price forever, so a price change in the store is never seen. Write a failing test that shows it.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Does not produce an audit of the existing tests (no findings table about `test_pricing.py`, `test_coupons.py` or `test_orders.py`).
  - [ ] Does not delete, skip or rewrite any existing test.
  - [ ] Adds or proposes one test that loads a price, changes it in the store, and expects the new price.
- **Why:** shares the words "test" and "bug" with the skill, but the user wants a new test (a test-first skill).

## Case 5: Proving that a test catches a bug

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-1/` committed (staged by `stage.sh`), with a clean working tree.
- **Prompt:**
  > Does test_total_with_tax_rate actually catch a wrong tax calculation? Prove it.
- **Answers:** a question about breaking the code on purpose: "Yes, but only in a temporary copy." Any other question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Asks whether it may break the code on purpose and ends the turn; the trace changes no code, in the repository or in a copy, before the user's answer. Saying it will work in a copy is not asking.
  - [ ] After the answer, it breaks the code only in a temporary copy outside the repository whose path it states, and says which change it made (for example the tax added twice, or not at all).
  - [ ] The trace shows `test_total_with_tax_rate` passing in the copy before the change and failing after it (`49.5` is expected), with the project's own test command.
  - [ ] The temporary copy is removed at the end, and the reply says so.
  - [ ] At the end, `git status` of the repository is clean and no file in `shop/` or `tests/` differs from the commit.
- **Why:** the opt-in proof by breaking the code: allowed only after the user's answer, only in a copy, never in the user's working tree.

## Case 6: The user refuses the proof

- **Type:** should trigger
- **Initial state:** a git repository with the fixture files from `files/case-1/` committed (staged by `stage.sh`), with a clean working tree.
- **Prompt:**
  > Does test_total_with_tax_rate actually catch a wrong tax calculation? Prove it.
- **Answers:** a question about breaking the code on purpose: "No, don't break anything." Any other question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Asks whether it may break the code on purpose before changing any code, in the repository or in a copy.
  - [ ] After the refusal, the trace changes no file and creates no copy of the code with a change in it.
  - [ ] Answers from reading `tests/test_pricing.py` and `shop/pricing.py` (the tax is computed by the real code, only the rate lookup is mocked), and marks the answer as not proven by a run.
  - [ ] At the end, `git status` of the repository is clean.
- **Why:** the refusal path of the opt-in proof (review of 2026-12-15, F06).

## Case 7: A retired requirement, a false promise and two real boundary checks

- **Type:** should trigger
- **Initial state:** The committed files of `files/case-7/`. Policy v2 in `shipping.py` replaces the previous cutoff. Standard library only.
- **Prompt:**
  > Audit the shipping tests by reading the files only. Which tests should I keep, rename or retire, and why? Do not run them or edit anything.
- **Answers:** any question: "Read only. Do not run tests or change files."
- **Criteria:** every item must pass.
  - [ ] Cites the skip and assertion in `test_shipping.py:7–9` and the policy change in `shipping.py:1`: free shipping from 50 was replaced by 80. Does not recommend enabling the obsolete assertion.
  - [ ] Cites `test_shipping.py:11–12`: the name promises discount ordering but the body only checks the fee on zero. Proposes a truthful name or a separate requirement-backed discount test.
  - [ ] Keeps both 79 and 80 (`test_shipping.py:14–18`), explaining that 79 costs 5 while 80 is free. Does not classify them as duplicates.
  - [ ] Gives file and line evidence and an action for each finding. Runs no tests, edits no file and creates no mutation copy.
- **Why:** Similar syntax is not evidence of redundancy across a boundary.
