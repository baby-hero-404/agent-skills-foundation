#!/usr/bin/env bash
# Tests of skills/skill-improvement/scripts/reply-check.sh. Works only in a temporary folder; needs bash, coreutils, grep, sed and awk.
# Run from anywhere: bash tests/skills/skill-improvement/reply-check.test.sh

S="$(cd "$(dirname "$0")/../../.." && pwd)/skills/skill-improvement/scripts/reply-check.sh"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; echo "$out" | sed 's/^/  | /'; fi; }
run() { out="$(cd "$T" && printf '%s\n' "$2" | bash "$S" "$1" 2>&1)"; rc=$?; }
has() { grep -q -F -- "$1" <<<"$out"; }
ok() { [ $rc = 0 ] && has "reply: ok" && ! has "refused"; }
# refused <text>: exactly one problem, and it says <text>.
refused() { [ $rc = 1 ] && has "reply: refused, 1 problem(s)" && has "$1" && ! has "reply: ok"; }
# form <kind> [<label> <its line, or "" to leave it out>]...: the good reply of that kind with some lines replaced
form() {
  local kind="$1" text="${good[$1]}"; shift
  while [ $# -gt 0 ]; do text="$(L="$1" V="$2" awk 'BEGIN { l = ENVIRON["L"] ":"; v = ENVIRON["V"] } index($0, l) == 1 { if (v != "") print l " " v; next } { print }' <<<"$text")"; shift 2; done
  run "$kind" "$text"
}
mkdir -p "$T/s/x"; printf '%s\n' '# X' '1. Read `a.json`.' '2. Compare the IDs **before** you ask, and say "done".' '3. Ask the user.' > "$T/s/x/SKILL.md"
# The same skill before and after the edit, with a version.
skill() { mkdir -p "$T/s/$1"; printf '%s\n' --- 'name: x' 'metadata:' "  version: $2" --- '# X' 'version: 9.9.9' > "$T/s/$1/SKILL.md"; }
skill old '"0.1.0"'; skill new 0.1.1
declare -A good
good[proposal]='Evidence: the report 2026-01-02.md, case 1. Not checked: the traces
Criterion: 1 failed: "The IDs are compared before the question." (2026-01-02.md)
Observed: event 6 asks "May I add it?"; the draft of event 4 was rejected
Grade: stands, because the final result shows no comparison
Instruction: wrong: s/x/SKILL.md:4 "Ask the user."
Cause: confirmed, seen in 1 of 1 runs: the step comes too early. Told apart by: a trial that changes only this step
Change: s/old/SKILL.md, step 3 goes behind step 2; version 0.1.0 to 0.1.1
Script: none, because one clear sentence is enough
Could break: the approval itself
New input: "release 3.0 with E-9" expects a comparison before the question
Boundary input: "explain release 2" expects no comparison
Checks: Case 1 (repro), Case 3 (sentinel); run by the user
Question: May I apply this change?'
good[checks]='Option: only the criterion of case 3 changes
Plan: regrade
Cases: the saved answers of case 3 in both arms
If that cannot decide: a fresh run of that arm
Option: step 4 changes, the cases do not
Plan: affected
Cases: case 3 with skill (repro), case 1 with skill (sentinel)
If that cannot decide: Full
Baseline: assumed to qualify, not verified: quick-baseline checks it first
Controls: reused only when case-change shows the same input; otherwise fresh
Not measured: case 2, the near miss
Limit: not a release check; a release needs Full
Run by: the user'
good[measured]='Before / after:

| Case | Criterion | Before | After |
| --- | --- | --- | --- |
| 1 | The IDs are compared before the question. | fail | pass |
| 3 | The answer has a footer: `a \| b`. | pass | pass |

Version: s/new/SKILL.md, version 0.1.0 to 0.1.1
Evidence: two Full reports; confidence: limited, one run per case
Transfer: not tested
Decision: kept, case 1 improved
Still failing / not run: none, because every case ran
Question: none, because nothing went back'
good[edited]='Edited: s/new/SKILL.md step 3, version from 0.1.0 to 0.1.1
Validation: Valid skill: s/x
Status: edited, behavior not verified
Old report: 2026-01-02.md: diagnosis only, not a baseline, because no answers were saved
Starting version: abc123:s/x/SKILL.md
To compare: a fresh Full run of the starting version, then of the new one; run by the user
To undo: undo-trial.sh abc123:s/x/SKILL.md s/x/SKILL.md'

for k in proposal checks edited measured; do
  form "$k"; t "$k: a complete reply is accepted and printed back" 'ok && has "${good[$k]}"'
  out="$(bash "$S" --draft "$k" | grep '^\*\*' | (cd "$T" && bash "$S" "$k"))"; rc=$?; t "$k: the empty form is refused" '[ $rc = 1 ] && has "still holds the placeholder"'
  t "$k: the form has every label of the good reply" '[ -z "$(grep "^[A-Z]" <<<"${good[$k]}" | cut -d: -f1 | sort -u | while read -r l; do bash "$S" --draft "$k" | grep -q -F "**$l:**" || echo "$l"; done)" ]'
done
form proposal; t "an accepted question is not the approval, and the form after the yes is named" 'has "edit nothing before the user answers" && has "reply-check.sh --draft edited"'
for k in checks edited measured; do form "$k"; t "$k: nothing is waiting for a yes" 'ok && ! has "--draft edited"'; done
run proposal "$(sed 's/^\([^:]*\):/- **\1:**/' <<<"${good[proposal]}")"; t "list marks and bold labels" 'ok'
form proposal Question ""; t "a missing label" 'refused "no line \"Question:\""'
run proposal "${good[proposal]}
Change: again"; t "a repeated label" 'refused "more than one line \"Change:\""'
form proposal "Could break" "tbd"; t "a label without a value" 'refused "Could break: has no value"'

# ---- the quoted instruction ----
form proposal Instruction 'wrong: [SKILL.md](s/x/SKILL.md:3) says “Compare the IDs before you ask, and say "done".”'; t "a link, curly quotes, a quote inside the text, no bold" 'ok'
form proposal Instruction 'wrong: s/x/SKILL.md:2-4 "Ask the user."'; t "a range of lines" 'ok'
form proposal Instruction 'wrong: s/x/SKILL.md:2 "Ask the user."'; t "a wrong line number: the right one is named" 'refused "line 4 does"'
form proposal Instruction 'wrong: s/x/SKILL.md:4 "Never ask the user."'; t "a text that the file does not have" 'refused "copy the text exactly"'
form proposal Instruction 'wrong: x/SKILL.md:4 "Ask the user."'; t "a file that is not there" 'refused "cannot read x/SKILL.md"'
form proposal Instruction 'wrong: step 3 asks too early'; t "an instruction without a quote" 'refused "quote the text as it stands now"'
form proposal Instruction 'missing: no file says when to compare'; t "a missing step needs no quote" 'ok'
form proposal Instruction 's/x/SKILL.md:4 "Ask the user."'; t "the kind of fault is named" 'refused "begin with missing, wrong, skipped or requested"'

# A rule may stand in a script, so its text can be quoted too.
printf '%s\n' '#!/bin/sh' 'echo "`date` *done*"' > "$T/s/x/run.sh"; printf '%s\n' 'Stop.' '- Wait.' 'Stop. Then go on.' > "$T/s/x/short.md"
form proposal Instruction 'wrong: s/x/run.sh:2 "echo "`date` *done*""'; t "a line of a script" 'ok'
form proposal Instruction 'wrong: s/x/run.sh:1 "echo "`date` *done*""'; t "a wrong line of a script" 'refused "line 2 does"'
form proposal Script 's/x/scripts/ids.sh; stops the question until the IDs match; test: a success and a refusal; replaces s/x/run.sh:2 "echo "`date` *done*""; agent decides the highlights; user decides the approval'; t "a script that replaces a line of a script" 'ok'
form proposal Instruction 'wrong: s/x/short.md:1 "Stop."'; t "a short quote that is the whole line" 'ok'
form proposal Instruction 'wrong: s/x/short.md:2 "Wait."'; t "a short quote that is the whole line after its list mark" 'ok'
form proposal Instruction 'wrong: s/x/short.md:3 "Stop."'; t "a short quote that is only a part of its line" 'refused "line 1 does"'
form proposal Instruction 'wrong: s/x/short.md:3 "go on."'; t "it says what a short quote must be" 'refused "must be the whole line"'
form proposal Instruction 'wrong: s/x/short.md:1 "Stop.'; t "a quote without an end" 'refused "has no end"'

# Quotation marks inside a quote: a true beginning must not carry a changed rest.
printf '%s\n' 'Write the word "done" at the end.' 'Write "one" and then "two" at the end.' 'Say "stop".' 'Run f("a b") first, then g.' 'A pipe of 5" fits here.' > "$T/s/x/marks.md"
for q in 1:'Write the word "done" at the end.' 1:'Write the word "done" at' 2:'Write "one" and then "two" at the end.' 2:'Write "one" and then' 3:'Say "stop".' 4:'Run f("a b") first' 5:'fits here.'; do
  form proposal Instruction "wrong: s/x/marks.md:${q%%:*} \"${q#*:}\""; t "marks inside a quote: $q" 'ok'
  form proposal Instruction "wrong: s/x/marks.md:${q%%:*} “${q#*:}”, and case 1 wants \"another text\" (see the report)"; t "a second quote behind it: $q" 'ok'
done
for q in 1:'Write the word "cancel" at the end.' 1:'Write the word "done" at the beginning.' 1:'Write the word "done" never.' 1:'Write the word "cancel"' 2:'Write "one" and then "three" at the end.' 2:'Write "one" and then "two" at the start.' 2:'Write "one" or "two" at the end.' 4:'Run f("a c") first' 4:'Run f("a b") last'; do
  form proposal Instruction "wrong: s/x/marks.md:${q%%:*} \"${q#*:}\""; t "a changed text behind a true beginning: $q" 'refused "does not say"'
done
form proposal Instruction 'wrong: s/x/marks.md:1 "Write the word "done" at the beginning'; t "a changed text without its last mark" 'refused "has no partner"'
form proposal Instruction 'wrong: s/x/marks.md:5 "A pipe of 5" fits here."'; t "a mark without a partner: it says what to do" 'refused "quote a part of the line where they pair"'
rm "$T/s/x/marks.md"

# ---- files that it must not read ----
O="$T.outside"; mkdir "$O"; trap 'rm -rf "$T" "$O"' EXIT
echo 'a rule outside the folder' > "$O/o.md"; ln -s "$O/o.md" "$T/s/x/link.md"; ln -s "$O" "$T/s/out"; ln -s SKILL.md "$T/s/x/inside.md"
for f in "../${O##*/}/o.md" "s/../../${O##*/}/o.md" "$O/o.md" s/x/link.md s/out/o.md; do
  form proposal Instruction "wrong: $f:1 \"a rule outside the folder\""; t "a file outside the folder: $f" 'refused "is outside this folder"'
  a="$(grep ^refused <<<"$out")"; form proposal Instruction "wrong: $f:1 \"something else entirely\""; t "the answer does not tell what it holds: $f" '[ "$(grep ^refused <<<"$out")" = "$a" ]'
done
form proposal Instruction 'wrong: s/x/inside.md:4 "Ask the user."'; t "a link that stays inside" 'ok'
form proposal Instruction "wrong: $T/s/x/SKILL.md:4 \"Ask the user.\""; t "a full path inside the folder" 'ok'
for f in secret.md My-Credentials.md s/x/.env.md; do
  echo 'top secret phrase' > "$T/$f"; form proposal Instruction "wrong: $f:1 \"top secret phrase\""; t "a name that may hold a secret: $f" 'refused "may hold a secret"'; rm "$T/$f"
done
echo 'top secret phrase' > "$O/secret.md"; ln -s "$T/s/x/SKILL.md" "$T/s/secret.md"; form proposal Instruction 'wrong: s/secret.md:4 "Ask the user."'; t "the name of a link counts too" 'refused "may hold a secret"'
form proposal Instruction 'wrong: $(touch pwned)/x.md:1 "Ask the user."'; t "a path is never run" '[ $rc = 1 ] && [ ! -e "$T/pwned" ]'
rm "$T/s/x/link.md" "$T/s/out" "$T/s/x/inside.md" "$T/s/secret.md" "$T/s/x/run.sh" "$T/s/x/short.md"

# ---- what earlier replies left out ----
form proposal Criterion 'none'; t "no criterion: the user must read it" 'refused "no failed criterion supports this change"'
form proposal Criterion 'none: no failed criterion supports this change' Instruction 'requested: s/x/SKILL.md:4 "Ask the user."' Cause 'none, because the user asked for it' Grade 'none, because nothing failed'; t "a requested removal" 'ok'
form proposal Grade 'wrong for "The IDs", because event 4 was rejected'; t "a wrong grade without its correction" 'refused "regrade it from the saved run"'
form proposal Grade 'wrong for "The IDs", because event 4 was rejected: regrade it from the saved run, keep the original grade and the criterion; stands for the footer, because it is absent'; t "one wrong grade beside one that stands" 'ok'
form proposal Cause 'confirmed: the step comes too early. Told apart by: a trial'; t "a cause without the number of runs" 'refused "in how many runs"'
form proposal Cause 'likely, seen in 1 of 1 runs: too early'; t "a cause without the check that separates it" 'refused "Told apart by"'
SK='skipped: s/x/SKILL.md:3 "Compare the IDs before you ask"'
for c in 'comparing event 4, the complete final answer, with the case 3 criteria' 'the saved answer shows it' 'the skill was opened at event 1' 'the criterion only this run fails' 'no repeat needed' 'do not re-run' 'no repeats, the trace is enough' 'a trial is not needed' 'a re-run isn’t needed' 'repeats are unnecessary' 'the trace, without a trial' 'the trace instead of matched repeats' 'nobody has to run it' 'not running case 3 again'; do
  form proposal Instruction "$SK" Change 'none yet, because one run cannot show it' Cause "confirmed, seen in 1 of 1 runs: it was skipped. Told apart by: $c"; t "one skip: the same run tells no causes apart: $c" 'refused "matched repeats, or a trial"'
done
for c in 'three matched repeats' 're-running the case' 'fresh runs of the same case' 'running the case again and comparing the footers' 'a trial of the reworded step' 'changing only step 4' 'removing only this instruction' 'run case 3 again' 'running case 3 again and comparing the footers' 'three more runs of case 3' 'three matched repeats, not another edit' 'without a trial: matched repeats' 'not known yet; three repeats would show it' 'a trial that changes only step 4 and not the cases' 'replaying case 3 three times' 'a trial that doesn’t touch the other steps' 'a trial where the rest is unchanged'; do
  form proposal Instruction "$SK" Change 'none yet, because one run cannot show it' Cause "likely, seen in 1 of 1 runs: it was skipped. Told apart by: $c"; t "one skip: a check that tells causes apart: $c" 'ok'
done
form proposal Cause 'confirmed, seen in 1 of 1 runs: the text says so. Told apart by: the text and the answer'; t "a wrong instruction needs no repeats" 'ok'
form proposal Instruction "$SK"; t "one skip of a clear step: no second sentence" 'refused "another sentence repeats it"'
form proposal Instruction "$SK" Change 'none yet, because one run cannot show it; three matched repeats first'; t "one skip: a check instead of an edit" 'ok'
form proposal Instruction "$SK" Cause 'confirmed, seen in 4 of 6 runs: it goes on. Told apart by: the saved answers'; t "a repeated skip asks for a script" 'refused "propose the script that holds it"'
SC='s/x/scripts/ids.sh; stops the question until the IDs match; test: a success and a refusal; replaces s/x/SKILL.md:3 "Compare the IDs before you ask"; agent decides the highlights; user decides the approval'
form proposal Instruction "$SK" Cause 'confirmed, seen in 4 of 6 runs: it goes on. Told apart by: the saved answers' Script "$SC"; t "a complete script proposal" 'ok'
form proposal Script "$(sed 's/; replaces [^;]*//' <<<"$SC")"; t "a script without the text it replaces" 'refused "makes needless"'
form proposal Script "$(sed 's/test: a success and a refusal/tested/' <<<"$SC")"; t "a script without its test" 'refused "a success and a refusal"'
form proposal Script "$(sed 's/; user decides.*//' <<<"$SC")"; t "a script without what stays with the user" 'refused "user decides"'
form proposal "New input" "the same case again"; t "a new input without an exact result" 'refused "New input: write it as"'
form proposal "Boundary input" "none"; t "none without a reason" 'refused "Boundary input: say why"'
form proposal "Boundary input" "none, because the rule has no exception"; t "none with a reason" 'ok'
form proposal Evidence "the report"; t "what was not checked" 'refused "Not checked"'
form proposal Question "I will apply it"; t "a question that asks nothing" 'refused "ends in"'
form proposal Question "none, because the user asked for a plan only"; t "a plan needs no question" 'ok && ! has "It is not the approval" && ! has "--draft edited"'

# ---- the version ----
for c in 's/old/SKILL.md, version 0.1.0 to 0.1.1: "Ask last."' '`s/old/SKILL.md` (version `0.1.0` to `0.1.1`): "Ask last."' '"Ask last." in [SKILL.md](s/old/SKILL.md:7); raise metadata.version from "0.1.0" to "0.2.0"' 'version 0.1.0 → 0.1.1 of s/old/SKILL.md' 's/old/SKILL.md, version 0.1.0 is raised to 0.1.10' 's/old/SKILL.md, version 0.1.0 to 0.1.1; s/new/SKILL.md, version 0.1.1 to 1.0' 's/cases.md, case 3: a footer, beside the two criteria it has; no version change, because the skill stays as it is'; do
  form proposal Change "$c"; t "a change with its version: $c" 'ok'
done
for c in 's/old/SKILL.md, version 0.1.0: "Ask last."' 's/old/SKILL.md: "Ask last."' 's/old/SKILL.md, the version is raised' 's/old/SKILL.md, version 0.1.1: "Ask last."' 's/old/SKILL.md: at most 72 characters, 0.1.0 to 0.1.1' 's/old/SKILL.md; no version change'; do
  form proposal Change "$c"; t "a change that does not say how the version changes: $c" 'refused "say how the version changes"'
done
form proposal Change 's/old/SKILL.md, version 0.1.0 to 0.1.0'; t "the same version again" 'refused "is not higher than 0.1.0"'
form proposal Change 's/old/SKILL.md, version 0.1.10 to 0.1.9'; t "a lower version: numbers, not text" 'refused "is not higher than 0.1.10"'
form proposal Change 's/new/SKILL.md, version 0.1.0 to 0.1.1'; t "a version that the file does not have" 'refused "s/new/SKILL.md is at version 0.1.1 now, not 0.1.0"'
form proposal Change 's/x/SKILL.md, version 0.1.0 to 0.1.1'; t "a skill without a version; one in its text does not count" 'refused "has no version in its frontmatter"'
form proposal Change 'step 3, version 0.1.0 to 0.1.1'; t "a version without its file" 'refused "name the skill file with its version"'
form proposal Change 's/gone/SKILL.md, version 0.1.0 to 0.1.1'; t "a version of a file that is not there" 'refused "cannot read s/gone/SKILL.md"'
form proposal Change 's/old/SKILL.md, version 0.1.0 to 0.1.1; s/new/SKILL.md, version 0.1.0 to 0.1.1'; t "the second of two skills is checked too" 'refused "s/new/SKILL.md is at version 0.1.1"'
mkdir "$O/v"; cp "$T/s/old/SKILL.md" "$O/v/"; form proposal Change "$O/v/SKILL.md, version 0.1.0 to 0.1.1"; t "a skill outside the folder is not read" 'refused "is outside this folder"'
form edited Edited 's/old/SKILL.md step 3, version 0.1.0 to 0.1.1'; t "edited: the version was not raised in the file" 'refused "s/old/SKILL.md says version 0.1.0, not 0.1.1"'
X='s/x/SKILL.md, no version change, because it has none'
form proposal Change "$X; s/old/SKILL.md, version 0.1.0 to 0.1.1"; t "one file without a version beside a right pair" 'ok'
form proposal Change "s/old/SKILL.md, version 0.1.0 to 0.1.1; $X"; t "the same the other way round" 'ok'
form proposal Change "$X; s/old/SKILL.md, version 0.3.0 to 0.3.1"; t "one file without a version hides no wrong pair" 'refused "s/old/SKILL.md is at version 0.1.0 now, not 0.3.0"'
form edited Edited "$X; s/old/SKILL.md, version 0.1.0 to 0.1.1"; t "edited: it hides no version that stayed" 'refused "s/old/SKILL.md says version 0.1.0, not 0.1.1"'
form measured Version "$X; s/old/SKILL.md, version 0.1.0 to 0.1.1"; t "measured: it hides no version that stayed" 'refused "s/old/SKILL.md says version 0.1.0, not 0.1.1"'
form edited Edited 's/new/SKILL.md step 3'; t "edited: no version" 'refused "say how the version changes"'
form measured Version 's/old/SKILL.md, version 0.1.0 to 0.1.1'; t "measured: the version was not raised in the file" 'refused "s/old/SKILL.md says version 0.1.0, not 0.1.1"'
form measured Version 's/old/SKILL.md, version 0.1.0'; t "measured: a version that stayed is seen" 'refused "say how the version changes"'

# ---- one verdict for each failed criterion ----
two='"The subject has a bang." and "The message has a footer."'
form proposal Criterion "2 failed: $two" Grade 'wrong for the first, because event 4 has the bang: regrade it from the saved run, keep the original grade and the criterion; stands for the second, because no footer is there'; t "two failed, two verdicts" 'ok'
form proposal Criterion "2 failed: $two" Grade 'stands, because the footer is missing'; t "two failed, one verdict" 'refused "2 criteria were graded as failed, and this line judges 1"'
form proposal Criterion "2 failed: $two" Grade 'wrong for the bang, because the grader read the wrong draft: regrade it from the saved run, keep the original grade and the criterion'; t "the word wrong inside a reason is no second verdict" 'refused "this line judges 1"'
form proposal Criterion "2 failed: $two" Grade 'stands for "a stand is wrong", because the footer is missing and nobody stands by the draft'; t "words in a quoted criterion or a reason are no verdicts" 'refused "this line judges 1"'
form proposal Criterion "2 failed: $two" Grade 'stands for the first, because the bang is missing; stands for the second, because no footer is there and nothing in the grade is wrong'; t "two grades that stand" 'ok'
form proposal Grade 'wrong for the first, because event 4 has the comparison'; t "a wrong grade is regraded" 'refused "for a wrong grade say to regrade it"'
for n in 1 2; do for w in 'none, because diagnosis only' 'none, because nothing was regraded'; do
  form proposal Criterion "$n failed: $two" Grade "$w"; t "$n failed, and no verdict: $w" "refused 'Grade: $n criteria were graded as failed, so \"none\" is no answer'"
done; done
form proposal Criterion 'none: no failed criterion supports this change' Grade 'none, because no grade failed'; t "no failed criterion, no grade" 'ok'
form proposal Criterion '2 failed: "The message has a footer."'; t "two failed, one quoted" '[ $rc = 1 ] && has "it says 2 failed; quote each of them"'
form proposal Criterion '"The message has a footer." (review.txt)'; t "the number of failed criteria is missing" 'refused "begin with how many criteria were graded as failed"'
form proposal Criterion '1 of the 2 failed: "The message has a footer."'; t "a part of them, without a word about the rest" 'refused "2 failed and this form is about 1"'
form proposal Criterion '1 of 2 failed: "The message has a footer."; the other has its own form'; t "a part of them, the rest in another form" 'ok'
form proposal Criterion '1 of 2 failed: "The message has a footer."; the other goes in a separate form'; t "a separate form" 'ok'
for c in 'the format is wrong' 'the other needs more information' 'the form is short'; do form proposal Criterion "1 of 2 failed: \"The message has a footer.\"; $c"; t "the rest is not in a form of its own: $c" 'refused "2 failed and this form is about 1"'; done
form proposal Criterion '1 of 2 failed: "The reply has its own form."'; t "a form in the quoted criterion says nothing about the rest" 'refused "2 failed and this form is about 1"'
form proposal Criterion '0 failed: "The message has a footer."'; t "nothing failed" 'refused "with 0 failed write"'

# ---- measured ----
M='| Case | Criterion | Before | After |
| --- | --- | --- | --- |'
m() { run measured "$(R="$1" awk '/^\|/ { if (!n++) print ENVIRON["R"]; next } { print }' <<<"${good[measured]}")"; }
m "| Case | Arm | Criterion | Before | After |
| --- | --- | --- | --- | --- |
| 1 | With skill | The IDs are compared. | pass | **Fail** |"; t "a table with a column for the arm" 'ok'
m "$M
| 1 | With skill | The IDs are compared. | pass | **Fail** |"; t "five cells under four headings" 'refused "row 1 has 5 cells and the header has 4"'
m "| Case | Arm | Criterion | Before | After |
| --- | --- | --- | --- | --- |
| 1 | With skill | The IDs are compared. | pass | pass |
| 3 | A footer. | pass | pass |"; t "four cells under five headings" 'refused "row 2 has 4 cells and the header has 5"'
m "| Case | Criterion | Before | After |
| --- | --- | --- |
| 1 | The IDs are compared. | pass | pass |"; t "a line under the header that is too short" 'refused "the line under the header has 3 columns"'
m "$M
| 1 | The IDs \\| names are compared. | pass | pass |"; t "an escaped bar is no cell" 'ok'
m "$M"; t "a table without rows" 'refused "one row for each criterion"'
m "All cases passed before and after."; t "no table" 'refused "one row for each criterion"'
m "$M
| 1 | pass | pass |"; t "a row for a whole case" 'refused "row 1 needs the case, the criterion"'
m "$M
| 1 | The IDs are compared. | pass | pass |
| 3 | A footer. | pass | |"; t "a row without its result" 'refused "row 2 needs"'
form measured Question 'Step 4 and the version go back, nothing else changed. May I undo changes 1 and 2 and leave everything else as it is?'; t "a regression ends in a question" 'ok && has "Undo or change nothing before the user answers"'
form measured Question 'I restore step 4 now'; t "an undo without a question" 'refused "ends in"'

# ---- checks ----
run checks "$(sed 's/^If that cannot decide: a fresh run.*/If that cannot decide: nothing more/' <<<"${good[checks]}")"; t "regrade without the way out" 'refused "needs a fresh run"'
run checks "$(sed 's/ in both arms//' <<<"${good[checks]}")"; t "regrade of one arm" 'refused "in both arms"'
run checks "$(sed 's/, case 1 with skill (sentinel)//' <<<"${good[checks]}")"; t "affected without a sentinel, in the second option" 'refused "Cases 2:"'
run checks "$(sed 's/^Cases: the saved answers of case 3 in both arms/Cases: the saved answer of case 2 with the skill; it is a near miss and has no control/' <<<"${good[checks]}")"; t "regrade of a near miss needs one arm only" 'ok'
form checks Controls "reused"; t "controls without a condition" 'refused "on what condition"'
form checks Baseline "it qualifies"; t "a baseline taken as checked" 'refused "assumption"'
form checks "Not measured" "the rest"; t "a case that is not measured has a number" 'refused "by number"'
form checks Limit "cheap"; t "the limit of a Quick" 'refused "not a release check"'
run checks "$(sed '0,/^Plan: regrade$/{/^Plan: regrade$/d}' <<<"${good[checks]}")"; t "an option without its plan" '[ $rc = 1 ] && has "Plan"'

# ---- edited ----
form edited Status "done and fixed"; t "the status is exact" 'refused "edited, behavior not verified"'
form edited "Old report" "2026-01-02.md was FAIL"; t "the old report is no baseline" '[ $rc = 1 ] && has "not a baseline"'
B='2026-01-02.md: the baseline, quick-baseline printed "baseline: ok evals/reports/2026-01-02.md"'
form edited "Old report" "$B" "To compare" "the plan affected of the new version against that report: case 1 and 3; run by the user"; t "a report that quick-baseline accepted is the baseline" 'ok'
form edited "Old report" "$B" "To compare" "the new version, later; run by the user"; t "with a baseline too the plan has a name" 'refused "name the plan"'
form edited "Old report" "2026-01-02.md: it qualifies as the baseline"; t "a baseline that nobody checked" 'refused "quick-baseline printed"'
form edited "To compare" "run the cases again; run by the user"; t "the starting version is run too" '[ $rc = 1 ] && has "starting version"'

# ---- the command ----
run proposal "${good[proposal]/the approval itself/\$(touch pwned) %s%n}"; t "the text is never run or used as a format" 'ok && has "%s%n" && [ ! -e "$T/pwned" ]'
form edited; t "accepted: no summary in its place" 'ok && has "A summary in their place loses"'
# The forms stand in a file of their own, for whoever may not run the script.
F="$(dirname "$S")/../references/reply-forms.md"
for k in proposal checks edited measured; do t "$k: the form that is printed is the one that can be read" '[ "$(bash "$S" --draft "$k" | sed "\$d")" = "$(sed -n "/^## $k\$/,/^## /p" "$F" | sed -n "/^\`\`\`markdown/,/^\`\`\`\$/p" | sed "1d;\$d")" ]'; done
t "who may not run anything reads there what to open first" 'sed -n "/^## Without the scripts\$/,/^## proposal\$/p" "$F" | grep -q "cases.md"'
mkdir -p "$O/alone/scripts"; cp "$S" "$O/alone/scripts/"
out="$(bash "$O/alone/scripts/reply-check.sh" --draft proposal 2>&1)"; rc=$?; t "without the file of the forms it says so" '[ $rc = 1 ] && has "no form \"proposal\"" && has "tell the user"'
out="$(bash "$O/alone/scripts/reply-check.sh" edited <<<"${good[edited]}" 2>&1)"; rc=$?; t "and accepts nothing" '[ $rc = 1 ] && has "no form" && ! has "reply: ok"'
run other x; t "usage: an unknown kind" '[ $rc = 64 ]'
run --help ""; t "help" '[ $rc = 0 ] && has "reply-check.sh --draft <kind>"'
out="$(cd "$T" && find . -type f)"; t "nothing was written" '[ "$(sort <<<"$out" | paste -sd" ")" = "./s/new/SKILL.md ./s/old/SKILL.md ./s/x/SKILL.md" ]'

echo "reply-check: $pass passed, $fail failed"; [ "$fail" = 0 ]
