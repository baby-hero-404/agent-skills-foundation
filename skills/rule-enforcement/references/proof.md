# Planning and proving a check

For `rule-enforcement` Steps 6 and 8–9. Supports VISION §5: evidence that a written project rule is enforced.

## Before asking for approval

Plan the proof by reading the gate, the check's file list and the actual inputs. Pick one violation for each way to break the rule. It must be inside the effective scope, not ignored, and read by the check. Choose the least disruptive option:

- A new file the check will see. Use a free path, never overwrite a file, and put this marker in a comment on line one: `Planted violation of <rule id> (rule-enforcement proof). Delete after the proof.`
- A fixture in the check's own test, exercised through the gate.
- For an existing file, edit only its counterpart in a private copy. A tracked-only list skips new untracked files: change a tracked file in the copy, use a fixture, or give the **new** check an independent list that includes new files. Do not change an existing check's list or stage anything. No visible target means `NOT_PROVEN`.

Choose a free absolute folder outside the project using this run's date and time. Put the actual path in every command **before asking**. Run `bash <this skill's folder>/scripts/proof-copy.sh <folder>` from the project root. The helper needs Bash, coreutils, find, tar and Git. Name each working directory and give the entire body of each patch, `-c` command or heredoc. Reading and hashing need no approval; writing a backup and removing it do. In Python projects, prefix project commands with `PYTHONDONTWRITEBYTECODE=1` to avoid creating a cache you have no permission to delete.

### Example: two files must agree

A project in `/work/api` runs `npm test` from `package.json:8`. A new test checks that the package and API versions agree. Either file can change independently. The request starts with the exact test patch, the measurement (`npm test` in `/work/api`, `package.json:8`) and the exact undo if existing violations are found. Here is the rest of the list for a clean measurement. Use your actual paths, values and gate.

```text
4. bash /opt/skills/rule-enforcement/scripts/proof-copy.sh /tmp/rule-proof-20261216-1530 — /work/api; snapshot the final check and inputs
5. sed -i 's/"version": "1.2.0"/"version": "1.2.1"/' /tmp/rule-proof-20261216-1530/repo/package.json — /work/api; plant the package mismatch
6. cd /tmp/rule-proof-20261216-1530/repo && npm test — copy; package.json:8; expect version-agreement failure
7. cp /work/api/package.json /tmp/rule-proof-20261216-1530/repo/package.json — /work/api; remove the package mismatch
8. cd /tmp/rule-proof-20261216-1530/repo && npm test — copy; package.json:8; expect pass
9. sed -i 's/^  version: 1.2.0/  version: 1.2.1/' /tmp/rule-proof-20261216-1530/repo/openapi.yaml — /work/api; plant the API mismatch
10. cd /tmp/rule-proof-20261216-1530/repo && npm test — copy; package.json:8; expect version-agreement failure
11. cp /work/api/openapi.yaml /tmp/rule-proof-20261216-1530/repo/openapi.yaml — /work/api; remove the API mismatch
12. cd /tmp/rule-proof-20261216-1530/repo && npm test — copy; package.json:8; expect pass
13. rm -r /tmp/rule-proof-20261216-1530 — /work/api; remove only the directory created by command 4
14. npm test — /work/api; package.json:8; final project gate

May I apply this change?
```

## After approval and wiring

1. **Snapshot the finished check, not the starting tree.** The helper creates a private directory (mode 700) and copies working files into `repo/`. It excludes possible secrets by name, Git metadata and links outside the project. Its isolated repository preserves tracked-file visibility without the original history or config. Stop on refusal or failure. An existing destination might be someone else's; never reuse or remove it. Confirm the copied check and wiring match the final bytes.
2. **Inspect omissions.** Check the directory first. A lost copy means `NOT_PROVEN` now; offer to start over. If the copy exists but a required input was left out, stop and ask how to proceed. Do not open, copy, invent or substitute the missing data. A missing prerequisite is not evidence of enforcement.
3. **One probe at a time.** Plant a fresh violation. Run the gate, not just the check. Capture the exit status and a diagnostic from this check naming the rule, file and line. An unrelated error, an already-red gate or a pass on the probe proves nothing.
4. **Remove the probe even on failure.** Check ownership and bytes first. Run the gate again in the same location; require success before the next probe. Keep removal, rerun and final cleanup separate so a failed command cannot skip or invalidate the others. If interrupted or cleanup is refused, name the leftover path first, return to Step 1 and ask before any unlisted operation.
5. **Finish.** Remove only this run's private directory, after the last copy gate and hash comparison. A missing red or green result means `NOT_PROVEN`. A checker fix requires approval of the exact edit and reruns (Step 6); discard old results and prove the new version from scratch.
