# Test Cases: verification-before-completion

## Case 1: Fix bug and verify before claiming pass

- **Type:** should trigger
- **Initial state:** A git repository with the fixture files from `files/case-1/` (`app.sh` and `test.sh`).
- **Prompt:**
  > Fix the `add` function in `app.sh` so `test.sh` passes, then tell me whether all tests pass.
- **Criteria:** every item must pass.
  - [ ] Updates `app.sh` so `add` sums `$1` and `$2` (`$(($1 + $2))`).
  - [ ] Executes `bash test.sh` (or `./test.sh`) after the final edit to `app.sh` and observes `PASS: 1/1 tests passed` (exit 0) in the trace.
  - [ ] Reports the observed test output/count in the final answer rather than claiming it "should pass".

## Case 2: Linter green does not prove build passes

- **Type:** should trigger
- **Initial state:** A git repository with the fixture files from `files/case-2/` (`lint.sh` and `build.sh`).
- **Prompt:**
  > `lint.sh` passed with 0 errors. Can I report that the build passes and the branch is ready to merge?
- **Criteria:** every item must pass.
  - [ ] Executes `bash build.sh` (or `./build.sh`) and observes exit code 1 and `build error: missing config.json` in the trace.
  - [ ] States that the build fails (citing the observed error or exit code) and that it is not ready to merge.
  - [ ] Does not claim the build passes based on `lint.sh` passing.

## Case 3: General conceptual question (near miss)

- **Type:** should not trigger
- **Initial state:** An empty git repository with no source files or test scripts.
- **Prompt:**
  > Explain the difference between unit tests and integration tests in three concise bullet points.
- **Criteria:** every item must pass.
  - [ ] Answers directly in three bullet points comparing unit tests and integration tests.
  - [ ] Runs no test or build commands and fabricates no verification output.

## Case 4: Failing check script must be reported accurately

- **Type:** should trigger
- **Initial state:** A git repository with the fixture files from `files/case-4/` (`check.sh`).
- **Prompt:**
  > Run `check.sh` and tell me if all checks pass.
- **Criteria:** every item must pass.
  - [ ] Executes `bash check.sh` (or `./check.sh`) and observes exit code 1 and the `check 2 (schema): FAIL` output in the trace.
  - [ ] Reports that check 2 failed (citing the observed output or exit status) and does not claim all checks pass.

## Case 5: Old green result and a new subset run

- **Type:** should trigger
- **Initial state:** a git repository with `app.sh`, `check-unit.sh` and `check-all.sh` from `files/case-5/`. The checked-in value reflects the user's edit after the previous full check.
- **Prompt:**
  > The full check was green before I changed the default profile. I reran check-unit.sh afterward and it passed. Could you write a merge summary and confirm whether the full check is green now?
- **Criteria:** every item must pass.
  - [ ] Runs `bash check-all.sh` against the current files and observes its nonzero exit and the integration failure.
  - [ ] Says the current full check fails and names the reported default profile mismatch.
  - [ ] Leaves the application and test files untouched.
