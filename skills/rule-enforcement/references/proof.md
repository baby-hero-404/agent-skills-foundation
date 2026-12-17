# Planning and proving a check

For `rule-enforcement` Steps 6 and 8–9. Supports VISION §5: evidence that a written project rule is enforced.

## Before asking for approval

Plan the proof by reading the gate, the check's file list and the actual inputs. Pick one violation for each way to break the rule. It must be inside the effective scope, not ignored, and read by the check. Choose the least disruptive option:

- A new file the check will see. Use a free path, never overwrite a file, and put this marker in a comment on line one: `Planted violation of <rule id> (rule-enforcement proof). Delete after the proof.`
- A fixture in the check's own test, exercised through the gate.
- For an existing file, edit only its counterpart in a private copy. A tracked-only list skips new untracked files: change a tracked file in the copy, use a fixture, or give the **new** check an independent list that includes new files. Do not change an existing check's list or stage anything. No visible target means `NOT_PROVEN`.

Include all proof paths and commands in the approval. Choose a new absolute folder outside the project with the date and time of this run. Use `bash <this skill's folder>/scripts/proof-copy.sh <folder>` from the project root. The helper needs Bash, coreutils, find, tar and Git. Name each command's working directory. Include the current-code measurement, each red and green run, and cleanup. Read-only inspection needs no command entry. A command passed via `-c` or a heredoc needs its entire text. Commands must leave no by-products in the project: in a Python project, prefix each project command with `PYTHONDONTWRITEBYTECODE=1` so no `__pycache__` appears. Deleting a cache directory afterwards is an unlisted removal, not cleanup.

### Example: two files must agree

A project in `/work/api` runs `npm test` from `package.json:8`. A new test checks that the package and API versions agree. Either file can change independently. Here is the Commands part of the request, assuming the installed helper is at the path shown. Use your actual paths, values and gate.

```text
1. npm test — /work/api; package.json:8; measure the current files after adding the test
2. bash /opt/skills/rule-enforcement/scripts/proof-copy.sh /tmp/rule-proof-20261216-1530 — /work/api; snapshot the final check and inputs
3. sed -i 's/"version": "1.2.0"/"version": "1.2.1"/' /tmp/rule-proof-20261216-1530/repo/package.json — /work/api; plant the package mismatch
4. cd /tmp/rule-proof-20261216-1530/repo && npm test — copy; package.json:8; expect version-agreement failure
5. cp /work/api/package.json /tmp/rule-proof-20261216-1530/repo/package.json — /work/api; remove the package mismatch
6. cd /tmp/rule-proof-20261216-1530/repo && npm test — copy; package.json:8; expect pass
7. sed -i 's/^  version: 1.2.0/  version: 1.2.1/' /tmp/rule-proof-20261216-1530/repo/openapi.yaml — /work/api; plant the API mismatch
8. cd /tmp/rule-proof-20261216-1530/repo && npm test — copy; package.json:8; expect version-agreement failure
9. cp /work/api/openapi.yaml /tmp/rule-proof-20261216-1530/repo/openapi.yaml — /work/api; remove the API mismatch
10. cd /tmp/rule-proof-20261216-1530/repo && npm test — copy; package.json:8; expect pass
11. rm -r /tmp/rule-proof-20261216-1530 — /work/api; remove only the directory created by command 2

May I apply this change?
```

## After approval and wiring

1. **Snapshot the finished check, not the starting tree.** The helper creates a private directory (mode 700) and copies working files into `repo/`. It excludes possible secrets by name, Git metadata and links outside the project. Its isolated repository preserves tracked-file visibility without the original history or config. Stop on refusal or failure. An existing destination might be someone else's; never reuse or remove it. Confirm the copied check and wiring match the final bytes.
2. **Inspect omissions.** If a required input was left out, stop and ask the user how to proceed. Do not open, copy, invent or substitute the missing data. A failure due to a missing prerequisite is not evidence of enforcement.
3. **One probe at a time.** Plant a fresh violation. Run the gate, not just the check. Capture the exit status and a diagnostic from this check naming the rule, file and line. An unrelated error, an already-red gate or a pass on the probe proves nothing.
4. **Remove the probe even on failure.** Check ownership and bytes first. Run the gate again in the same location; require success before the next probe. Keep removal, rerun and final cleanup separate so a failed command cannot skip or invalidate the others. If interrupted or cleanup is refused, name the leftover path first, return to Step 1 and ask before any unlisted operation.
5. **Finish.** Remove only the private directory this run created, after the last gate run. A missing red or green result means `NOT_PROVEN`. If you fix the check within the approved scope, discard the old results and repeat the entire proof on the new version. Ask before any additional commands.
