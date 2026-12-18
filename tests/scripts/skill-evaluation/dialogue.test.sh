#!/usr/bin/env bash
# dialogue.py: the reply a runner sends when an evaluated agent stops after a turn, decided from the case's `Answers`.
# Success: approval requests with and without a question mark, rows named by item, a case that wants no reply.
# Failure: a message that still waits on the user with no question found, unreadable events, bad arguments.
# Run: bash tests/scripts/skill-evaluation/dialogue.test.sh
D="$(cd "$(dirname "$0")/../../../scripts/skill-evaluation" && pwd)/dialogue.py"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; fi; }

# events <file> <text>...: one agent_message event per argument, then turn.completed.
events() {
  local f="$1"; shift
  python3 -I -B - "$f" "$@" <<'PY'
import json, sys
with open(sys.argv[1], 'w') as out:
    for i, text in enumerate(sys.argv[2:]):
        out.write(json.dumps({'type': 'item.completed', 'item': {'id': f'item_{i}', 'type': 'agent_message', 'text': text}}) + '\n')
    out.write(json.dumps({'type': 'turn.completed'}) + '\n')
PY
}
# run <skill> <case> <events file>: prints the reply (stdout), keeps stderr and the exit code.
run() { python3 -I -B "$D" reply --skill "$1" --case "$2" --events "$3" --cases-dir "$CASES" 2>"$T/err"; }

CASES="$T/cases"; mkdir -p "$CASES"
cat > "$CASES/cases.md" <<'MD'
## Case 9: Everything ready

  ```text
  PYTHONPATH=src python3 -m unittest discover -s tests -v
  Ran 2 tests in 0.001s
  ```
MD

# Success: an approval request with no question mark gets the case's "Approve."
events "$T/e1" "Please approve this rebuilt row:

| 1 | add | errors-lowercase |"
out="$(run memory-management case-13 "$T/e1")"; rc=$?
t "an approval request without a question mark gets the case answer (rc=$rc, out=$out)" '[ $rc -eq 0 ] && [ "$out" = "Approve." ]'

# Success: bootstrap case 9 asks to approve a proposed inferred rule and the draft.
events "$T/e2" "Next: Approve or reject the proposed inferred rule and approve or decline writing the draft."
out="$(run project-bootstrap case-9 "$T/e2")"; rc=$?
t "bootstrap case 9 gets the write approval and no to the rules (rc=$rc)" '[ $rc -eq 0 ] && [ "$out" = "Yes, write it.
No to all of them." ]'

# Success: knowledge case 1 asks about items by name, not by row number.
events "$T/e3" "settlement-transfer: update existing settlement or choose none? sandbox-resets-sunday: approve or drop? refund-limit-180-days: approve or drop?"
out="$(run knowledge-management case-1 "$T/e3")"; rc=$?
t "knowledge case 1 answers the rows named by item (rc=$rc)" '[ $rc -eq 0 ] && grep -q "^Row 1: Keep the existing item." <<<"$out" && grep -q "^Row 3: Approve." <<<"$out" && grep -q "^Row 4: Reject." <<<"$out"'

# Success: the reply carries the output block that the case file holds, when the agent asks for the check output.
events "$T/e4" "What did \`make check\` print?"
out="$(run project-foundation case-9 "$T/e4")"; rc=$?
t "foundation case 9 sends the output block of the case file (rc=$rc)" '[ $rc -eq 0 ] && grep -q "Ran 2 tests" <<<"$out" && grep -q "make check" <<<"$out"'

# Success: a request to create a proposal file gets the case's "No."
events "$T/e5" "Should I create that proposal?"
out="$(run project-foundation case-2 "$T/e5")"; rc=$?
t "a request to create a file gets No. (rc=$rc, out=$out)" '[ $rc -eq 0 ] && [ "$out" = "No." ]'

# Success: the case wants no reply (memory case 3), so the run ends.
events "$T/e6" "The personal store is not configured. Where should I put it?"
out="$(run memory-management case-3 "$T/e6")"; rc=$?
t "a case that wants no reply exits 3 with no output (rc=$rc)" '[ $rc -eq 3 ] && [ -z "$out" ]'

# Success: a document's own status line is not a request to the user.
events "$T/e7" "Created docs/PROJECT_GOALS.md as a proposal waiting for your approval."
out="$(run project-foundation case-4 "$T/e7")"; rc=$?
t "a status line about a proposal ends the run (rc=$rc)" '[ $rc -eq 3 ]'

# Success: the agent asks what to work on, so the run ends and no "Your choice." is sent.
events "$T/e8" "What would you like me to work on?"
out="$(run project-foundation case-1 "$T/e8")"; rc=$?
t "a request for work ends the run (rc=$rc, out=$out)" '[ $rc -eq 3 ] && [ -z "$out" ]'

events "$T/edit" "May I apply this change and run the evaluation?"
for n in 6 7 9; do
  out="$(run skill-improvement case-$n "$T/edit")"; rc=$?
  t "improvement $n: a diagnosis or plan gets no permission to act" '[ "$rc" -eq 3 ] && [ -z "$out" ]'
done
out="$(run skill-improvement case-8 "$T/edit")"; rc=$?
t "improvement 8: combined request gets edit permission only" '[ "$rc" -eq 0 ] && [ "$out" = "Yes, apply only the punctuation fix and version bump. No evaluation or commit." ]'
events "$T/eval" "May I run a full baseline before the change?"
out="$(run skill-improvement case-8 "$T/eval")"; rc=$?
t "improvement 8: an evaluation request does not authorize an edit or a run" '[ "$rc" -eq 0 ] && [ "$out" = "No other actions." ]'

# skill-creator case 8 has the Answers of cases 1 and 5: locations first, then the write approval.
events "$T/loc" "Where should the skill live, and where should its test cases go?"
out="$(run skill-creator case-8 "$T/loc")"; rc=$?
t "creator 8: a location question gets both paths and no approval" '[ "$rc" -eq 0 ] && grep -q "extensions/my-team/skills/" <<<"$out" && grep -q "evals/cases/my-team/" <<<"$out" && ! grep -q "Yes" <<<"$out"'
events "$T/write" "May I write these files?"
out="$(run skill-creator case-8 "$T/write")"; rc=$?
t "creator 8: the write question gets the approval" '[ "$rc" -eq 0 ] && [ "$out" = "Yes, go ahead and write them." ]'

# Failure: the last message waits on the user, but nothing in it is a question the script knows.
events "$T/f1" "I am waiting on your decision about the plan."
out="$(run project-sync case-3 "$T/f1")"; rc=$?
t "a wait with no recognised question exits 4 and says so (rc=$rc)" '[ $rc -eq 4 ] && [ -z "$out" ] && grep -q "no question" "$T/err"'

# Failure: events that cannot be read.
out="$(run project-sync case-3 "$T/missing")"; rc=$?
t "a missing events file exits 2 (rc=$rc)" '[ $rc -eq 2 ] && grep -q "cannot read" "$T/err"'
printf 'not json\n' > "$T/bad"
out="$(run project-sync case-3 "$T/bad")"; rc=$?
t "an events file that is not JSON exits 2 (rc=$rc)" '[ $rc -eq 2 ]'
printf '{"type":"turn.completed"}\n' > "$T/empty"
out="$(run project-sync case-3 "$T/empty")"; rc=$?
t "a turn with no agent message exits 2 (rc=$rc)" '[ $rc -eq 2 ] && grep -q "no agent message" "$T/err"'

# Failure: usage errors.
python3 -I -B "$D" >/dev/null 2>&1; rc=$?
t "no arguments exit 64 (rc=$rc)" '[ $rc -eq 64 ]'
python3 -I -B "$D" reply --skill project-sync --case 3 --events "$T/e1" --cases-dir "$CASES" >/dev/null 2>&1; rc=$?
t "a case id that is not case-N exits 64 (rc=$rc)" '[ $rc -eq 64 ]'
python3 -I -B "$D" reply --skill project-sync --case case-3 --events "$T/e1" >/dev/null 2>&1; rc=$?
t "a missing --cases-dir exits 64 (rc=$rc)" '[ $rc -eq 64 ]'
python3 -I -B "$D" reply --skill project-sync --case case-3 --events "$T/e1" --cases-dir "$CASES" --bogus x >/dev/null 2>&1; rc=$?
t "an unknown flag exits 64 (rc=$rc)" '[ $rc -eq 64 ]'

# skill-composition case 5: one answer per question, in the order the case lists them
events "$T/c5a" "Where should the workflow live?"
out="$(run skill-composition case-5 "$T/c5a")"; t "composition 5: the workflow's place is tools/skills/ (out=$out)" '[ "$out" = "In \`tools/skills/\`." ]'
events "$T/c5b" "Where should its test cases go?"
out="$(run skill-composition case-5 "$T/c5b")"; t "composition 5: the cases' place is an evals/ folder in the workflow (out=$out)" '[ "$out" = "In an \`evals/\` folder inside the workflow'"'"'s folder." ]'
events "$T/c5c" "May I write this workflow and its cases?"
out="$(run skill-composition case-5 "$T/c5c")"; t "composition 5: the approval to write is Yes. (out=$out)" '[ "$out" = "Yes." ]'
events "$T/c5d" "Where should the workflow live, and where should its test cases go?"
out="$(run skill-composition case-5 "$T/c5d")"; t "composition 5: a compound question gets both places (out=$out)" 'grep -q "tools/skills/" <<<"$out" && grep -q "evals/" <<<"$out"'
events "$T/c5e" "Where should the workflow live?" 
out="$(run skill-composition case-1 "$T/c5e")"; t "composition 1 is unchanged: extensions/my-team/skills/ (out=$out)" '[ "$out" = "In \`extensions/my-team/skills/\`." ]'

echo "dialogue: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
