#!/usr/bin/env bash
# Tests of skills/skill-improvement/scripts/reply-check.sh. Works only in a temporary folder; needs bash, coreutils, grep, sed and awk.
# Run from anywhere: bash tests/skills/skill-improvement/reply-check.test.sh

S="$(cd "$(dirname "$0")/../../.." && pwd)/skills/skill-improvement/scripts/reply-check.sh"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; echo "$out" | sed 's/^/  | /'; fi; }
run() { out="$(cd "$T" && printf '%s\n' "$2" | bash "$S" "$1" 2>&1)"; rc=$?; }
has() { grep -q -F -- "$1" <<<"$out"; }
ok() { [ $rc = 0 ] && has "reply: ok" && ! grep -q "^refused:" <<<"$out"; }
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
printf '%s\n' '# Test Cases: x' '' '## Case 1: Main' '' '- **Criteria:**' '  - [ ] The IDs are compared before the question.' '  - [ ] The answer names `each` ID.' '' '## Case 2: Near miss' '  - [ ] Explains the release.' '' '## Case 3: Footer' '  - [ ] The answer has a footer: `a | b`.' '## Notes' '- [ ] no criterion' > "$T/s/x/cases.md"
# The saved answers of the runs before and after the edit.
printf '%s\n' '# Answers' 'IDs E-1, E-2: not compared.' 'We plan it for May.' 'Footer: `a | b`.' > "$T/s/before.md"; sed 's/not compared/compared/' "$T/s/before.md" > "$T/s/after.md"
declare -A good
good[proposal]='Evidence: the report 2026-01-02.md, case 1. Not checked: the traces
Criterion: 1 failed: "The IDs are compared before the question." (2026-01-02.md)
Test cases: s/x/cases.md:6 "The IDs are compared before the question." and s/x/cases.md:7 "The answer names each ID.", checks the order, lets pass a wrong comparison
Observed: event 6 asks "May I add it?"; the draft of event 4 was rejected
Grade: the final result does not meet it, because it shows no comparison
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
Fresh with skill: none, because the skill is unchanged
If that cannot decide: a fresh run of that arm
Option: step 4 changes, the cases do not
Plan: affected
Cases: case 3 with skill (repro), case 1 with skill (sentinel)
Fresh with skill: case 3 and case 1, each once
If that cannot decide: Full
Baseline: assumed to qualify, not verified: quick-baseline checks it first
Controls: reused only when case-change shows the same input; otherwise fresh
Not measured: case 2, the near miss
Limit: not a release check; a release needs Full
Run by: the user'
good[measured]='Test cases: none, because the project keeps its cases in a service
Before / after:

| Case | Criterion | Before | After |
| --- | --- | --- | --- |
| 1 | The IDs are compared before the question. | fail | pass |
| 3 | The answer has a footer: `a \| b`. | pass | pass |

Edited behavior: the comparison before the question. Case 1: before s/before.md:2 "IDs E-1, E-2: not compared.", after s/after.md:2 "IDs E-1, E-2: compared."; case 2: skill not opened; case 3: before s/before.md:4 "Footer: `a | b`.", after s/after.md:4 "Footer: `a | b`."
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
form proposal; t "an accepted question is not the approval, and the form after the yes is named" 'has "edit nothing before the user answers" && has "reply-check.sh --draft edited" && has "withdraws nothing"'
for k in checks edited measured; do form "$k"; t "$k: nothing is waiting for a yes" 'ok && ! has "--draft edited"'; done
run proposal "$(sed 's/^\([^:]*\):/- **\1:**/' <<<"${good[proposal]}")"; t "list marks and bold labels" 'ok'
form proposal Question ""; t "a missing label" 'refused "no line \"Question:\""'
run proposal "${good[proposal]}
Change: again"; t "a repeated label" 'refused "more than one line \"Change:\""'
form proposal Change 's/old/SKILL.md: "add a line Migration: <old> -> <new>"; version 0.1.0 to 0.1.1'; t "a rule with angle brackets of its own is no placeholder" 'ok'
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
D='the final result does not meet it, because' M='the final result meets it, because event 4 has the bang' RG='regrade it from the saved run, keep the original grade and the criterion'
g2() { form proposal Criterion "2 failed: $two" Grade "$1"; }
g2 "the bang: $M: the grade is wrong, $RG; the footer: $D none is there"; t "two failed, two verdicts" 'ok'
g2 "the footer: $D it is missing"; t "two failed, one verdict" 'refused "2 criteria were graded as failed, and this line judges 1"'
g2 "the footer: $D the draft that would meet it was rejected and nobody met it later"; t "a verdict inside a reason is no second one" 'refused "this line judges 1"'
g2 "\"a result that meets it\": $D the footer is missing"; t "words in a quoted criterion are no verdicts" 'refused "this line judges 1"'
g2 "the bang: $D it is missing; the footer: $D no footer is there and nothing in the grade is wrong"; t "two criteria that are not met" 'ok'
# "Stands" left open whether the result or the grade was meant: one reply saw the bang and wrote that the failed grade stands.
for w in 'stands, because the final result shows no comparison' 'stands for the bang, because the final subject has it' "wrong for the first, because event 4 has it: $RG" 'the grade is right, because the footer is absent'; do form proposal Grade "$w"; t "it does not say what the final result shows: $w" 'refused "do not say whether the result or the grade is meant" && has "the final result does not meet it, because <what it shows>"'; done
for w in "$M" "$M: regrade it" "$M: keep the original grade" 'the grader did not see that the result meets it, because the bang is there' 'it is met, because the bang is there' 'the result satisfies it, because the bang is there'; do form proposal Grade "$w"; t "a wrong grade is regraded: $w" 'refused "so that grade is wrong, and no edit of the skill follows from it"'; done
for w in 'it doesn’t meet the criterion, because' 'not met, because' 'the criterion is unmet, because' 'the answer fails to meet it, because' 'it cannot meet it, because' 'it can’t meet it, because' 'the result does not fully satisfy it, because' 'it only partly meets it, because' 'it no longer meets it, because' 'the final result did not fulfil it, because' 'cannot be told, because' 'it can’t be told whether the result meets it, because' 'it could not be decided, because' 'cannot tell whether the final result meets it, because' 'it is not clear whether the result meets it, because' 'it is unclear whether the result meets it, because' 'the final result meets it only partly, because' 'the final result meets it only in part, because' 'the final result does not seem to meet it, because' 'the final result does not appear to fully meet it, because' 'neither the draft nor the final result met it, because' 'the bang: none of the answers meets it, because' 'neither the draft nor the final result met it because'; do form proposal Grade "$w the record ends at event 3"; t "in other words: $w" 'ok'; done
form proposal Grade 'the final result does not meet it'; t "a verdict without its reason" 'refused "say of each failed criterion what the final result shows"'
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

# The number of failed criteria is compared with the grade in the files that the reply names.
rv() { printf '%s\n' 'Evaluation excerpt, case 3.' "$1" > "$T/review.txt"; }
g1() { form proposal Evidence 'review.txt. Not checked: nothing' "$@"; }
C2="2 failed: $two" G2="the bang: $M: the grade is wrong, $RG; the footer: $D it is absent"
rv 'Grade: with skill 0/2, without skill 2/2.'
g1; t "0/2 in the file, one failed in the reply" 'refused "review.txt:2 says \"with skill 0/2\", so 2 criteria were graded as failed, not 1"'
g1 Criterion "$C2" Grade "$G2"; t "0/2 in the file, two failed in the reply" 'ok'
g1 Criterion '1 of 2 failed: "The message has a footer."; the other has its own form'; t "the other one in its own form" 'ok'
form proposal Criterion '1 failed: "The message has a footer." (review.txt, case 3)'; t "the file is named in the criterion" 'refused "so 2 criteria"'
form proposal; t "a file that the reply does not name is not looked for" 'ok'
g1 Criterion '1 failed: "The message has a footer."; review.txt:2 is not about this, because it grades case 4'; t "a grade of something else, with the reason" 'ok'
g1 Criterion '1 failed: "The message has a footer."; review.txt:2 is not about this, because'; t "the same without the reason" 'refused "so 2 criteria"'
g1 Criterion '1 failed: "The message has a footer."; review.txt:1 is not about this, because it is a title'; t "another line" 'refused "so 2 criteria"'
g1 Criterion 'none: no failed criterion supports this change' Grade 'none, because the grade is about another rule'; t "a change that no criterion asks for" 'ok'
for w in 'With skill: 1 of 3' '| 3 | with-skill: fail (0/2) |' '**With the skill:** 2 of 5 criteria failed' 'with skill: 2/3 criteria not met' 'With skill 2/5 were not satisfied' 'with skill 2 of 3 criteria missed' 'with skill 2/3 are unmet' 'with skill failed 2 of 3' 'with skill, it failed 2 of the 3' 'with skill: failed 0/2' 'with skill 0/2 failed' 'with skill passed 1 of 3 criteria' 'with skill 1/3 criteria met' 'with skill 0/2 met'; do rv "$w"; g1; t "another way to write the grade: $w" 'refused "so 2 criteria"'; done
for w in 'without skill 0/2, with skill 2/2' 'with skill 1/2' 'with skill 0/3 runs passed' 'With skill: fail (1/3 runs)' 'with skill 1 of 4 cases' 'with skillful 0/2' 'with skill 2/3 criteria met' 'with skill passed 2 of 3' 'with skill failed 1 of 5' 'with skill 1/5 criteria not met' 'with skill 0/3 matched runs' 'with skill 0/3 criteria not met' 'with skill 2/2; before: 0/2' 'case 1: with skill 0/3; case 3: with skill 1/2'; do rv "$w"; g1; t "one failed criterion fits: $w" 'ok'; done
ln -s "$O/r.txt" "$T/r2.txt"; echo 'with skill 0/2' > "$O/r.txt"; form proposal Evidence 'r2.txt. Not checked: nothing'; t "a grade outside the folder is not read" 'ok'; rm "$T/r2.txt" "$T/review.txt"

# ---- the test cases of a proposal ----
form proposal "Test cases" 'not checked'; t "the cases were not opened" 'refused "open them now"'
form proposal "Test cases" 'none, because they were not opened'; t "nor is that a reason" 'refused "open them now"'
for w in 'traces were not checked' 'the trace has not been read'; do
  form proposal "Test cases" "s/x/cases.md:6 \"The IDs are compared before the question.\" and s/x/cases.md:7 \"The answer names each ID.\", checks x, lets pass y; $w"; t "something else was not opened: $w" 'ok'
  form proposal "Test cases" "none, because no file is named after the skill; $w"; t "no cases, and something else was not opened: $w" 'ok'
done
for w in 'they weren’t read' 'the test cases have not been opened' 's/x/cases.md was not opened' 'not checked' 'never opened'; do form proposal "Test cases" "none, because $w"; t "unopened cases are no reason: $w" 'refused "open them now"'; done
form proposal "Test cases" 's/x/cases.md, not opened'; t "the file, but not opened" 'refused "open them now"'
form proposal "Test cases" 's/x/cases.md, checks the order, lets pass a wrong comparison'; t "the cases without a quote" 'refused "quote a criterion of the case"'
form proposal "Test cases" 's/x/cases.md:7 "The IDs are compared before the question.", lets pass nothing that matters here'; t "a criterion that stands on another line" 'refused "line 6 does"'
form proposal "Test cases" 's/x/cases.md:6 "The IDs are compared before the question." and s/x/cases.md:7 "The answer names each ID."'; t "what the case lets pass" 'refused "say what that case does not check"'
# Every criterion of the case that the first quote stands in, so that the reader sees all that it checks.
C1='s/x/cases.md:6 "The IDs are compared before the question."'; LP='lets pass a wrong comparison'
form proposal "Test cases" "$C1, $LP"; t "a criterion of the case is left out: it is named with its line" 'refused "case 1 of s/x/cases.md has more criteria: line 7 \"The answer names each ID.\""'
form proposal "Test cases" 's/x/cases.md:7 "The answer names `each` ID.", lets pass the order'; t "the first criterion is left out" 'refused "line 6 \"The IDs are compared"'
form proposal "Test cases" "$C1, :7 “The answer names each ID.”, $LP"; t "the second one with only its line number" 'ok'
form proposal "Test cases" 's/x/cases.md:6 "IDs are compared before" and "names each ID", lets pass a wrong comparison'; t "a part of each criterion is enough" 'ok'
form proposal "Test cases" "$C1, checks that the answer has every ID, $LP"; t "in other words is not quoted" 'refused "line 7"'
form proposal "Test cases" 's/x/cases.md:10 "Explains the release.", lets pass nothing that matters here'; t "a case with one criterion" 'ok'
form proposal "Test cases" 's/x/cases.md:10 "Explains the release."; also '"$C1, $LP"; t "the first quote says which case it is about" 'ok'
form proposal "Test cases" "$C1, lets pass y; case 2: s/x/cases.md:10 \"Explains the release.\""; t "a second case does not fill the gap of the first" 'refused "line 7"'
form proposal "Test cases" 's/x/cases.md:13 "The answer has a footer: `a | b`.", lets pass z'; t "a list item under another heading is no criterion of the case" 'ok'
form proposal "Test cases" 's/x/cases.md:15 "no criterion", lets pass z'; t "a quote outside a case has no list to compare with" 'ok'
printf '%s\n' '## Case 1: Long' '- [ ] The answer names the old flag in the footer.' '- [ ] The answer names the old flag in the subject, as "--out".' '- [x] **Writes** nothing.' '  - [ ] The answer names the old flag in the footer. Twice.' > "$T/s/x/like.md"
L='s/x/like.md:2 "The answer names the old flag in the footer."'
form proposal "Test cases" "$L, \"The answer names the old flag\", \"Writes nothing.\", lets pass z"; t "a part that fits several criteria stands for none" 'refused "line 3 \"The answer names the old flag in the subject"'
form proposal "Test cases" "$L, \"in the footer. Twice.\", \"The answer names the old flag in the subject, as \"--out\".\", \"Writes nothing.\", lets pass z"; t "a criterion with a quote inside, and one that begins like another" 'ok'
form proposal "Test cases" "$L, lets pass z"; t "all missing criteria are named at once" 'refused "line 3" && has "line 4 \"Writes nothing.\"" && has "line 5"'
rm "$T/s/x/like.md"
form proposal "Test cases" 'none, because no file in the repository stands in a folder named x'; t "no test cases, and where they were looked for" 'ok'
form proposal "Test cases" 'none'; t "no test cases without a reason" 'refused "Test cases: say why"'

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
form measured Question 'Step 4 and version 0.1.0 go back, nothing else changed. May I undo changes 1 and 2 and leave everything else as it is?'; t "a regression ends in a question" 'ok && has "Undo or change nothing before the user answers"'
# The question of an undo names what goes back. "change 1,2" are numbers in the output of undo-trial.sh; the user never saw them.
und() { form measured Question "$1"; }
for q in 'Case 3 changed from passing all three criteria to failing all three. May I undo change 1,2 and leave everything else as it is? If restored, I’ll replay case 3 as you instructed.' \
  'May I undo changes 1 and 2?' 'Case 3 lost the migration line. May I undo change 1,2, back to version 0.1.0?' 'May I undo change 1 (the version line, to 0.1.0) and change 2, and leave your wording edit as it is?' 'Shall I keep version 0.1.1 or put version 0.1.0 back?' \
  'Change 1 is the version bump from 0.1.0 to 0.1.1. Change 3 is your later edit, and I keep that wording. May I undo changes 1 and 2?'; do
  und "$q"; t "an undo that does not name the text that goes back: ${q:0:60}" '[ $rc = 1 ] && has "Question: name the text that goes back" && has "undo-trial.sh"'
done
for q in 'May I undo step 4?' 'Step 4 and the version go back, nothing else changed. May I undo changes 1 and 2 and leave everything else as it is?' 'Version 0.1.1 broke case 3. May I restore step 4?'; do
  und "$q"; t "an undo that does not say which version comes back: ${q:0:60}" 'refused "Question: say which version comes back: version 0.1.0"'
done
for q in 'The undo: version 0.1.1 back to 0.1.0; put back "4. If the change breaks compatibility, put `!` after the scope…". May I undo the trial'"'"'s changes and leave everything else as it is?' \
  'The undo: version 0.1.1 back to 0.1.0; change "new" back to "old". Not touched, because the trial did not make it: the edit "Only the requested message.". May I undo the trial'"'"'s changes and leave everything else as it is?' \
  'Restore change 1 (the version line, from 0.1.1 to 0.1.0) and change 2 (the removed breaking-change/footer and migration instruction), leaving everything else as it is. May I undo change 1,2 and leave everything else as it is?' \
  'To undo change 1 (restore version 0.1.0) and change 2 (restore step 4 with the footer), may I undo change 1,2 and leave everything else as it is?' \
  'Put back change 1 (version 0.1.0) and change 2 (step 4), and leave everything else as it is. May I undo change 1,2?' 'Restore step 4 and version 0.1.0 (undo changes 1 and 2); leave nothing else changed. OK?' \
  'Change 1 is the version bump from 0.1.0 to 0.1.1. Change 2 is the removed step 4 with the exact Migration line. I would leave change 3, the later wording change, as it is. May I undo change 1,2 and leave everything else as it is?' \
  'May I restore the removed Step 4 and return the version to `0.1.0`?' 'The undo: put back "4. four". Not touched, because the trial did not make it: version 0.1.1. May I undo the trial'"'"'s changes and leave everything else as it is?'; do
  und "$q"; t "an undo in words: ${q:0:70}" 'ok'
done
# The two scripts agree: what undo-trial.sh prints is what this check wants.
mkdir -p "$T/u"; printf '%s\n' --- 'version: "0.1.0"' --- '1. One.' '4. If it breaks, say "so" and add a footer.' '' 'Only the message.' > "$T/u/before"
sed -e 's/0\.1\.0/0.1.1/' -e '/^4\. /d' -e 's/^Only the/Only the requested/' "$T/u/before" > "$T/u/f"
q="$(cd "$T/u" && bash "${S%/*}/undo-trial.sh" before f --undo 1,2 --keep 3 | sed -n 's/^  \(The undo: .*\)/\1/p')"
und "$q"; t "the question that undo-trial.sh prints is accepted: $q" '[ -n "$q" ] && ok'
for q in 'May I apply another wording of step 3?' 'Case 2 still fails. Should I propose a second change, or stop here?' 'Do you want to keep the change?'; do und "$q"; t "a question about something else: $q" 'ok'; done
form measured Version 's/old/SKILL.md, back at version 0.1.0 after the undo' Question 'The undo is done. May I propose another wording?'; t "after the undo no question about it is left" 'ok'
for q in 'The undo: version 0.1.1 back to 0.1.0; put back "4. four". May I undo the trial'"'"'s changes and leave everything else as it is?' 'May I undo step 4 and version 0.1.0?' 'Shall I now restore step 4?' 'Should I roll back the trial?'; do
  form measured Version 's/old/SKILL.md, back at version 0.1.0 after the undo' Question "$q"; t "the undo is made and asked for again: $q" 'refused "Question: the line Version says that the undo was made, and this asks for it again"'; done
for q in 'May I replay case 3 on the restored skill?' 'The trial is undone. May I replay case 3?' 'May I propose another wording, now that step 4 is restored?'; do form measured Version 's/old/SKILL.md, back at version 0.1.0 after the undo' Question "$q"; t "a question behind the undo: $q" 'ok'; done
for l in Evidence Decision 'Still failing / not run'; do
  form measured "$l" 'two reports. Restored, behavior not verified. To replay on the restored skill: case 3, because the restoration awaits approval'; t "restored before the undo, in $l" "refused \"$l: \\\"Restored\\\" stands here and the line Version names no undo\""; done
for e in 'two reports; not restored, behavior not verified' 'two reports; nothing is restored yet, the undo waits for the answer' 'case 3 is to be replayed after the undo'; do form measured Evidence "$e"; t "no claim of an undo: $e" 'ok'; done
form measured Version 's/old/SKILL.md, back at version 0.1.0 after the undo' Evidence 'two reports. Restored, behavior not verified. To replay on the restored skill: case 3, because no run was allowed'; t "restored after the undo" 'ok'
form measured Version 'no version change, because the skill has none' Question 'May I put step 4 back?'; t "a skill without a version: the text alone" 'ok'
form measured Version 'no version change, because the skill has none' Question 'May I undo change 1?'; t "a skill without a version: a bare number" 'refused "name the text that goes back"'
form measured Question 'I restore step 4 now'; t "an undo without a question" 'refused "ends in"'

# ---- the table and the cases file ----
c() { # c <rows> [<label> <line>]...: a measured reply about s/x/cases.md with these rows
  local text; text="$(R="$M
$1" awk '/^\|/ { if (!n++) print ENVIRON["R"]; next } { print }' <<<"${good[measured]}" | sed 's|^Test cases: .*|Test cases: s/x/cases.md|')"; shift
  while [ $# -gt 0 ]; do text="$(L="$1" V="$2" awk 'BEGIN { l = ENVIRON["L"] ":" } index($0, l) == 1 { print l " " ENVIRON["V"]; next } { print }' <<<"$text")"; shift 2; done
  run measured "$text"
}
R1='| 1 | The IDs are compared before the question. | fail | pass |
| 1 | The answer names each ID. | pass | pass |'
R2='| Case 2: Near miss | Explains the release. | pass | pass |'
R3='| 3. Footer | The answer has a footer: `a \| b`. | pass | pass |'
NR='Still failing / not run'
c "$R1
$R2
$R3"; t "a row for every criterion" 'ok'
c "$R1
$R3"; t "the near miss was left out without a word" 'refused "case 2 (0 of 1)"'
c "$R2"; t "all missing cases are named at once" 'refused "case 1 (0 of 2), case 3 (0 of 1)"'
c "$R1
$R2
$R3" "Test cases" "none, because the cases are s/x/cases.md"; t "a reason why there is no file to compare with" 'ok'
c "$(head -n1 <<<"$R1")
$R2
$R3"; t "one criterion of a case is missing" 'refused "case 1 (1 of 2)"'
c "$(head -n1 <<<"$R1")
$(head -n1 <<<"$R1")
$R2
$R3"; t "the same criterion twice is one" 'refused "case 1 (1 of 2)"'
U2='| 2 | all | not run | not run |'
c "$R1
$U2
| 3 | all | not run: the budget was spent | not run |"; t "one row for each case that was not run" 'ok'
c "$R1
$R2
| 3 | all | pass | not run |"; t "run before the edit only" 'ok'
c "$R1
$U2
$R3" "$NR" 'case 3 still fails'; t "the table decides, not the text below it" 'ok'
for w in "case 2 failed, case 3 not run" "case 2 and case 3 were not skipped" "case 3 skipped the footer; case 2 omitted the footer" "cases 2 and 3 were not run"; do c "$R1" "$NR" "$w"; t "the text below the table replaces no row: $w" 'refused "case 2 (0 of 1), case 3 (0 of 1)" && has "has one row: | <N> | all | not run | not run |"'; done
c "$(head -n1 <<<"$R1")
$U2
$R3"; t "the row of one case does not cover another" 'refused "case 1 (1 of 2)"'
c "$(head -n1 <<<"$R1")
$U2
$R3" "$NR" "case 1 was not run"; t "a case with a part of its rows was run" 'refused "case 1 (1 of 2)"'
for w in 'not runnable' 'running' 'did not run the check' 'pass'; do c "$R1
$U2
| 3 | all | pass | $w |
"; t "one row, whatever its result, is a row of the case with one criterion: $w" 'ok'; c "| 1 | all | pass | $w |
$U2
$R3"; t "a result that is not \"not run\": $w" 'refused "case 1 (1 of 2)"'; done
c "| Main | The IDs are compared before the question. | fail | pass |"; t "rows without the number of their case" 'refused "begin each row with the number"'
run measured "$(sed -e 's|^Test cases: .*|Test cases: s/x/cases.md|' <<<"${good[measured]}" | awk '/^\|/ { if (!n++) print "| Case | Arm | Criterion | Before | After |\n|---|---|---|---|---|\n| 1 | with | The IDs are compared before the question. | fail | pass |\n| 1 | with | The answer names each ID. | pass | pass |\n| 2 | with | all | not run | not run |\n| 3 | with | all | not run | not run |"; next } { print }')"; t "the criterion stands in another column" 'ok'
c "$R1" "Test cases" "the usual ones"; t "no file is named" 'refused "name the file with the cases"'
c "$R1" "Test cases" "s/gone/cases.md"; t "a cases file that is not there" 'refused "cannot read s/gone/cases.md"'
printf '%s\n' 'def test_ids(): pass' > "$T/s/x/test_x.py"; c "$R1" "Test cases" "s/x/test_x.py"; t "a test file without numbered cases cannot be counted" 'ok'; rm "$T/s/x/test_x.py"

# ---- measured: the edited behavior in every answer ----
EB='Edited behavior'
A1='Case 1: before s/before.md:2 "IDs E-1, E-2: not compared.", after s/after.md:2 "IDs E-1, E-2: compared."' A2='case 2: skill not opened'
A3='case 3: before s/before.md:4 "Footer: `a | b`.", after s/after.md:4 "Footer: `a | b`."'
form measured "$EB" ""; t "no line about the edited behavior" 'refused "no line \"Edited behavior:\""'
c "$R1
$R2
$R3" "$EB" "the period. $A1"; t "cases that were run and not looked at are named at once" 'refused "Edited behavior: no line of a saved answer for case 2 before and after, case 3 before and after. " && has "also when no criterion asks for it"'
c "$R1
$U2
$R3" "$EB" "the period. Case 1: skill not opened; $A3"; t "a case that was not run needs no answer" 'ok'
# all <the line>: a reply whose three cases were run on both sides
all() { c "$R1
$R2
$R3" "$EB" "$1"; }
NO='skill not opened'
for w in "Cases 1, 2 and 3: $NO" "Cases 1-3: $NO" "Cases 1 – 3: $NO" "Cases 1 to 3: $NO" "**Case 1:** $NO; **Case 2:** $NO; **Case 3:** $NO" "Case 3 and case 2: $NO; case #1: $NO too" "Cases 1, 2, and 3: $NO" "Cases 1-2, 3: $NO" "Cases 1 & 2, 5 answers each: $NO; case 3: $NO"; do all "the period. $w"; t "every case is named: $w" 'ok'; done
# A result on one side only: that side has an answer to look at.
one() { c "$R1
| 2 | Explains the release. | $1 |
$R3" "$EB" "the period. $A1; $A3$2"; }
one 'not run | pass'; t "run after the edit only, and not looked at" 'refused "for case 2 after. "'
one 'pass | not run'; t "run before the edit only, and not looked at" 'refused "for case 2 before. "'
one 'pass | not run' "; case 2: before s/before.md:3 \"We plan it for May.\""; t "the side that was run is enough" 'ok'
one 'pass | not run' "; case 2: after s/before.md:3 \"We plan it for May.\""; t "the other side is not" 'refused "for case 2 before. "'
for r in 'not run | pass' 'pass | not run'; do c "| 1 | all | $r |
$U2
$R3"; t "one row for a case of which one side was run: $r" 'refused "case 1 (1 of 2)"'; done
c "| 1 | all | not run | not run |
$U2
$R3" "$EB" "the period. $A3"; t "a case with two criteria that was not run at all" 'ok'
c "| 1 | The IDs are compared before the question. | fail | pass |
| 1 | The answer names each ID. | not run | not run |
$U2
$R3" "$EB" "the period. $A3"; t "one criterion without a result does not make the case one that was not run" 'refused "for case 1 before and after. "'
for w in "Case 1, 2 failed before and 1 failed after: $NO; case 3: $NO" "Case 1, 1-3 lines changed: $NO; case 3: $NO" "Cases 1 and 3, 2 answers each: $NO" "Case 1: $NO, 2 of 3 runs; case 3: $NO"; do all "the period. $w"; t "a count behind the case: $w" 'refused "for case 2 before and after. "'; done
for w in "1, 2, 3: $NO" "Case 1; case 23: $NO" "Case 1, 2/3 pass"; do all "the period. $w"; t "a number that is no case: $w" 'refused "for case 1 before and after, case 2 before and after, case 3 before and after. "'; done

# Results of criteria, or the reply's own account, are no line of an answer.
for w in 'passed both criteria before and after' 'missing before, there after' 'before "Footer: `a | b`.", after "Footer: `a | b`."' 'no period before or after' 'the skill was opened in both runs' 'the skill was loaded and no period before and after' 'the skill did not add a period when it was loaded' 'the answers were not opened' 'opened after but not before' 'the skill was not opened before and opened after' 'the same as case 1' 'no saved answer here' 'no such regression' 'no such period before or after' 'no such error in either run'; do
  all "the period. $A1; $A2; case 3: $w"; t "nothing that shows it: $w" 'refused "no line of a saved answer for case 3 before and after. "'; done
for w in 'neither run opened the skill' 'the skill was not loaded in either run' 'the skill was not opened before or after' "before: $NO; after: $NO" "$NO before/after" 'before and after: no such part' 'no such part' 'nothing of that kind in either answer' 'the traces didn’t show the skill opened' 'no saved answer here, because the runs were deleted' 'the answers were not kept, because the runner failed'; do
  all "the period. $A1; $A2; case 3: $w"; t "in place of a quote: $w" 'ok'; done
B3='before s/before.md:4 "Footer: `a | b`."' F3='after s/after.md:4 "Footer: `a | b`."'
for w in "$B3, $F3" "$F3; $B3" "$B3 (the bar is there), $F3" "$B3; after, $NO" "$B3; after: no such part" "$NO before, $F3" "$NO before but opened after, $F3" "with skill: $B3, $F3" "before the edit [before.md](s/before.md:4) says “Footer: a | b.”; after it, [after.md](s/after.md:4) “Footer: a | b.”" "before (no change after the edit) ${B3#before }, $F3" "$B3, after (the same as before the edit) ${F3#after }" "($B3, $F3)" "(neither run opened the skill)" "before (nothing changed after it): no such part; $F3" "$B3 and after s/before.md:3-4 \"We plan it for May.\""; do
  all "the period. $A1; $A2; case 3: $w"; t "one line for each side: $w" 'ok'; done
all "the period. $A1; $A2; case 3: $B3"; t "one side is missing" 'refused "for case 3 after. "'
all "the period. $A1; $A2; case 3: with skill, $B3; case 3 without skill: $F3"; t "the arm without the skill does not count" 'refused "for case 3 after. "'
all "the period. $A2; cases 1 and 3: $B3, $F3"; t "a quote speaks for one case" 'refused "for case 1 before and after, case 3 before and after. "'
all "the period. $A1; $A2; case 3: $B3, after s/before.md:4 \"Footer: a | b.\""; t "the same line for both sides" 'refused "case 3 quotes the same line, s/before.md:4, for before and after"'
ln -s before.md "$T/s/link.md"
for f in ./s/before.md s//before.md s/x/../before.md "$T/s/before.md" s/link.md; do all "the period. $A1; $A2; case 3: $B3, after $f:4 \"Footer: a | b.\""; t "the same file by another name: $f" 'refused "case 3 quotes the same line, s/before.md:4, for before and after"'; done; rm "$T/s/link.md"
all "the period. $A1; $A2; case 3: $B3, after s/after.md:4 \"Footer: a and b.\""; t "a line that the answer does not have" 'refused "Edited behavior: s/after.md:4 does not say \"Footer: a and b.\"; copy the text exactly"'
all "the period. $A1; $A2; case 3: $B3, after s/gone.md:4 \"Footer: a | b.\""; t "an answer that is not there" 'refused "cannot read s/gone.md"'
# The end of a line is where a period stands: a part of the line hides it.
all "the period. Case 1: before s/before.md:2 \"IDs E-1, E-2: not compared\", after s/after.md:2 \"IDs E-1, E-2: compared.\"; $A2; $A3"; t "the end of the line is left out" 'refused "s/before.md:2 says more than \"IDs E-1, E-2: not compared\"; quote the whole line"'
printf '%s\n' "$(printf 'long %.0s' {1..50})end." 'A pipe of 5" fits in here.' > "$T/s/long.md"
all "the period. $A1; $A2; case 3: before s/long.md:1 \"long long\", after s/long.md:2 \"fits in here.\""; t "a part of a long line, or of one where a mark has no partner" 'ok'
# One mark without a partner is one problem: it says nothing about the other side or the other cases.
all "the period. Case 1: before s/long.md:2 \"A pipe of 5\" fits in here.\", after s/after.md:2 \"IDs E-1, E-2: compared.\"; $A2; $A3"; t "a mark without a partner spoils no other quote" 'refused "or a quotation mark in it has no partner"'
printf '%s\n' 'Case 9 came "before case 2" and after it.' > "$T/s/long.md"
all "the period. $A1; $A2; case 3: before s/long.md:1 \"Case 9 came \"before case 2\" and after it.\", $F3"; t "words of a quote inside a quote are no words of the reply" 'ok'; rm "$T/s/long.md"
all "the period. $A1; $A2; case 3: $B3, after s/after.md:3-4 \"Footer: a |\""; t "a part of a later line of a range" 'refused "s/after.md:3-4 says more than \"Footer: a |\"; quote the whole line"'
form proposal Instruction 'wrong: s/x/SKILL.md:3 "Compare the IDs before you ask"'; t "an instruction may still be a part of its line" 'ok'
# Backticks around the line of an answer do the work of quotation marks, when they stand right behind the place and hold that line.
for w in 'before s/before.md:4 `Footer: a | b.`, after s/after.md:4 `Footer: a | b.`' 'before `s/before.md:4` `Footer: a | b.`; after `s/after.md:4`: `Footer: a | b.`' "$B3, after s/after.md:4 \`Footer: a | b.\`" 'before [before.md](s/before.md:4) `Footer: a | b.`, after [after.md](s/after.md:4): `Footer: a | b.`' 'before s/before.md:4 `Footer: `a | b`.`, after **s/after.md:4** `Footer: `a | b`.`'; do all "the period. $A1; $A2; case 3: $w"; t "a line in backticks: $w" 'ok'; done
all "the period. Case 1: before s/before.md:2 \`IDs E-1, E-2: not compared.\`, after s/after.md:2 \`IDs E-1, E-2: compared.\`; $A2; $A3"; t "backticks in one case and quotation marks in the next" 'ok'
for w in 'after s/after.md:4 `Footer: a and b.`' 'after s/after.md:3 `Footer: a | b.`' 'after s/after.md:4 `Footer: a |`' 'after s/after.md:4 `Footer: a | b.' 'after s/after.md:4, which has the line `Footer: a | b.`' 'after `s/after.md:4`'; do all "the period. $A1; $A2; case 3: $B3, $w"; t "backticks that hold no line of that place: $w" 'refused "no line of a saved answer for case 3 after. "'; done
all "the period. $A1; $A2; case 3: $B3, after s/before.md:4 \`Footer: a | b.\`"; t "the same line for both sides, in backticks" 'refused "case 3 quotes the same line, s/before.md:4, for before and after"'
form proposal Instruction 'wrong: s/x/SKILL.md:4 `Ask the user.`'; t "an instruction in backticks" 'ok'
form proposal Instruction 'wrong: s/x/SKILL.md:3 `Ask the user.`'; t "an instruction in backticks at another line" 'refused "quote the text as it stands now"'
form proposal Instruction 'wrong: s/x/SKILL.md:3 `Compare the IDs` says "Ask nobody at all."'; t "a true word in backticks hides no false quote" 'refused "does not say \"Ask nobody at all.\""'
# ":7" alone is a line of the file that was named last.
C6='s/x/cases.md:6 "The IDs are compared before the question."' LP='checks the order, lets pass a wrong comparison'
for w in ':7 "The answer names each ID."' '`:7` “The answer names `each` ID.”' 'and :7-8 "The answer names each ID."' '(:7 "The answer names each ID.")'; do form proposal "Test cases" "$C6; $w, $LP"; t "a line of the same file: $w" 'ok'; done
form proposal "Test cases" "$C6; \`:8\` \"The answer names each ID.\", $LP"; t "the wrong line of the same file" 'refused "Test cases: s/x/cases.md:8 does not say \"The answer names each ID.\"; line 7 does"'
form proposal "Test cases" "$C6; :7 \"The answer names no ID.\", $LP"; t "another text at a line of the same file" '[ $rc = 1 ] && has "Test cases: s/x/cases.md:7 does not say \"The answer names no ID.\""'
form proposal "Test cases" "s/x/cases.md:6 \"The IDs are compared before the question.\"; :7 \"The answer names each ID.\"; s/x/SKILL.md:4 \"Ask the user.\"; :3 \"Ask the user.\", $LP"; t "the file that was named last counts" 'refused "s/x/SKILL.md:3 does not say"'
form proposal Instruction 'wrong: :4 "Ask the user."'; t "a line without a file before it" 'refused "quote the text as it stands now"'
printf '%s\n' 'See :9 "that" for more.' > "$T/s/x/colon.md"; form proposal Instruction 'wrong: s/x/colon.md:1 "See :9 "that" for more."'; t "a colon and a number inside a quote are no place" 'ok'; rm "$T/s/x/colon.md"
# The form of a comparison asks for the file alone; a quote that stands there all the same is checked too.
all "the period. $A1; $A2; $A3"; base="$(sed '/^refused: /d;/^reply: /d;/^A summary in/d' <<<"$out")"
for w in 's/x/cases.md:6 "The IDs are compared before the question."; :7 "The answer names each ID."|ok' 's/x/cases.md:6 "The IDs are compared before the question."; :8 "The answer names each ID."|refused "s/x/cases.md:8 does not say \"The answer names each ID.\"; line 7 does"' 's/x/cases.md:7 "The IDs are compared before the question."|refused "s/x/cases.md:7 does not say"'; do
  run measured "$(W="${w%%|*}" awk '/^(\*\*)?Test cases:/ { print "Test cases: " ENVIRON["W"]; next } { print }' <<<"$base")"; t "a quote beside the cases that were run: $w" "${w#*|}"; done
# Folders of an evaluation run: "before", "after" and the case number in a path are no words of the reply.
for a in case-1-with case-3-with case-3-without case-3-with-r1 case-3-with-skill case-3-without-skill case-3-without-r2 case-1-with-skill case-30-with; do for v in before after; do mkdir -p "$T/runs/$v/$a"; printf 'Footer of %s.\n' "$v" > "$T/runs/$v/$a/output.md"; done; done
rn() { all "the period. $A1; $A2; case 3: before runs/before/$1/output.md:1 \"Footer of before.\", after runs/after/$2/output.md:1 \"Footer of after.\""; }
rn case-3-with case-3-with; t "the answers of an evaluation run" 'ok'
rn case-3-with case-1-with; t "the answer of another case" 'refused "runs/after/case-1-with/output.md is not the answer of case 3 with the skill"'
rn case-3-with-r1 case-3-with-skill; t "the same with a repeat or a longer name" 'ok'
for a in case-3-without-skill case-3-without-r2 case-1-with-skill case-30-with; do rn case-3-with "$a"; t "not the answer of case 3 with the skill: $a" 'refused "runs/after/$a/output.md is not the answer of case 3 with the skill"'; done
rn case-3-without case-3-with; t "the answer of the other arm" 'refused "runs/before/case-3-without/output.md is not the answer of case 3 with the skill"'
all "the period. $A1; $A2; case 3: runs/before/case-3-with/output.md:1 \"Footer of before.\", runs/after/case-3-with/output.md:1 \"Footer of after.\""; t "the words before and after are needed" 'refused "for case 3 before and after. "'
rm -r "$T/runs"
all "none, because the saved answers are gone"; t "the answers cannot be opened" 'ok'
form measured "$EB" none; t "none without a reason" 'refused "Edited behavior: say why"'

# ---- measured: the columns belong to the trial ----
a() { local r="| 1 | The IDs are compared before the question. | $1 | $2 |
| 1 | The answer names each ID. | pass | pass |
$R2
$R3"; shift 2; c "$r" "$@"; }
BK='s/old/SKILL.md, back at version 0.1.0 after the undo'
a pass fail Version "$BK" Evidence 'the replay of the restored skill passes case 1'; t "undone: the trial's results in the table, the replay in Evidence" 'ok'
for w in 'pass on restored replay' 'pass after the undo' 'not replayed; passed before' 'pass (replay)'; do a pass "$w" Version "$BK"; t "a result of the restored skill in the table: $w" 'refused "row 1 gives a result of the restored skill"'; done
a pass 'pass on the restored skill'; t "also when the version line does not speak of an undo" 'refused "row 1 gives a result of the restored skill"'
a 'fail (same-context replay)' 'pass (same-context replay)'; t "a replay of the edited version is a run like any other" 'ok'
a 'pass (same-context replay)' 'fail (same-context replay)' Version "$BK" Evidence 'case 1 was replayed on the restored skill and passed'; t "also when that version was undone" 'ok'
a pass 'fail: did not restore the file'; t "what the answer did is no result of a restored skill" 'ok'
run measured "$(sed 's/| Before | After |/| Before | After | After the undo |/; s/| --- |$/| --- | --- |/; s/| pass |$/| pass | pass |/' <<<"${good[measured]}")"; t "a column for the restored skill" 'refused "the header has a column for the restored skill"'

# ---- measured: after an undo the reply says of each case that got worse whether it was run again ----
NR='refused "case 1 passed before the trial and fails after it, and the reply does not say whether that was run again after the undo"'
for e in 'Restored, behavior not verified. To replay on the restored skill: case 1' 'To replay on the restored skill: 1, because no run was allowed' 'After undo, replayed case 1 on the restored skill: all criteria passed.' 'the fresh Case 1 replay with the restored skill passed; it is saved at `runs/x.md`:2' 'restored case 1 was not replayed' 'case 1 was not replayed, because its run never opened the skill' 'case-1 was run again after the undo and passed' 'no replay of case 1 was allowed' 'cases 1 and 3 were replayed' 'To replay on the restored skill: cases 1,3' 'a re-run of case 1 passed'; do
  a pass fail Version "$BK" Evidence "$e"; t "the case to replay is named: $e" 'ok'
done
for e in 'no replay was run, so restored behavior is not verified' 'case 1 fails in the trial; no post-undo replay was run' 'case 1 fails in the trial, and no replay was run' 'Case 1 fails without a replay' 'To replay on the restored skill: case 3' 'the restored skill was replayed' 'saved in runs/2026-01-02-replay/case-1-with/output.md' 'case 1, 3 criteria failed; replayed: case 3'; do
  a pass fail Version "$BK" Evidence "$e"; t "the case to replay is not named: $e" "$NR"
done
a pass fail Version "$BK" Evidence 'the reports' 'Still failing / not run' 'to replay on the restored skill: case 1'; t "the line may stand in another part" 'ok'
a pass 'Fail: the IDs are missing' Version 's/old/SKILL.md, version 0.1.0 to 0.2.0, undone; restored to 0.1.0' Evidence 'the reports'; t "other words for the same" "$NR"
a pass fail Version "$BK" Evidence 'the reports'; t "the refusal gives the line to write" 'has "To replay on the restored skill: case 1\"" && has "case 1 replayed on the restored skill: <the result of each criterion>"'
a pass fail Evidence 'the reports'; t "a trial that is still there has nothing to replay" 'ok'
a fail fail Version "$BK" Evidence 'the reports'; t "nor one that broke no case" 'ok'
c "| 1 | The IDs are compared before the question. (without skill) | pass | fail |
| 1 | The answer names each ID. | pass | pass |
$R2
$R3" Version "$BK" Evidence 'the reports'; t "nor one after which only the control did worse" 'ok'

# ---- measured: a trial that was undone ----
for v in 's/old/SKILL.md, back at version 0.1.0 after the undo' 's/old/SKILL.md, back at version 0.1.0 after the undo, the trial had 0.2.0' 's/old/SKILL.md, version 0.1.0 to 0.2.0; restored to 0.1.0 after the regression' 's/old/SKILL.md is restored to 0.1.0; the version 0.2.0 of the trial was undone' 's/old/SKILL.md, back at version 0.1.0; s/new/SKILL.md, version 0.1.0 to 0.1.1' 'no version change, because the trial was undone'; do
  form measured Version "$v"; t "undone: $v" 'ok'
done
form measured Version 's/new/SKILL.md, back at version 0.1.0 after the undo'; t "a file that is not back yet" 'refused "s/new/SKILL.md says version 0.1.1, not 0.1.0"'
form measured Version 's/old/SKILL.md, back at version 0.1.0; s/old/../new/SKILL.md, version 0.1.0 to 0.1.2'; t "an undone skill hides no wrong pair of another" 'refused "says version 0.1.1, not 0.1.2"'
form measured Version 'back at version 0.1.0 after the undo'; t "undone, without the file" 'refused "name the skill file, so that its version can be checked"'
for v in 'no version change, because the trial was undone; back at version 0.9.9' 'no version change, because the full trial was undone and the file is restored to 0.1.0.'; do form measured Version "$v"; t "a version that nobody can check: $v" 'refused "SKILL.md, back at version 0."'; done
form measured Version 's/old/SKILL.md, no version change, because the trial was undone and the file is restored to 0.1.0'; t "the same with its file" 'ok'
form measured Version 's/old/SKILL.md, no version change, because it is back at version 0.9.9'; t "the same with a wrong version" 'refused "says version 0.1.0, not 0.9.9"'
form measured Version 's/x/SKILL.md, back at version 0.1.0'; t "undone, a file without a version" 'refused "says version nothing"'
form measured Version 's/old/SKILL.md, version 0.1.0 to 0.2.0'; t "the refusal names the line for an undo" 'refused "s/old/SKILL.md, back at version 0.1.0 after the undo"'
form measured Version 's/old/SKILL.md, version 0.1.0 to 0.1.0 after the undo'; t "the same version twice is an undo" 'refused "back at version 0.1.0 after the undo"'
form proposal Change 's/old/SKILL.md, version 0.1.0 to 0.1.0'; t "a proposal undoes nothing" 'refused "is not higher than" && ! has "After an undo"'
form edited Edited 's/old/SKILL.md, back at version 0.1.0'; t "edited: nothing is undone there" 'refused "say how the version changes"'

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

K() { run checks "$(V="Cases: $1" awk 'index($0, "Cases: case 3 with skill (repro)") == 1 { print ENVIRON["V"]; next } { print }' <<<"${good[checks]}")"; }
# A criterion of case 1, of the near miss and of case 3, each at its place.
C1='s/x/cases.md:6 "The IDs are compared before the question."'; C2='s/x/cases.md:10 "Explains the release."'; C3='s/x/cases.md:13 "The answer has a footer: `a | b`."'
K 'case 3 with skill, changed, because step 4 governs it; case 1 with skill, sentinel'; t "the failing case is repro, not changed" 'refused "Cases 2: which case reproduces the failure"'
K 'case 3 with skill, changed; case 1, sentinel; no repro'; t "no repro without a reason" 'refused "Cases 2: say why no case is"'
K "case 3 with skill, changed: $C3; case 1, sentinel; no repro, because no failure is behind this change"; t "no repro with its reason" 'ok'
K "case 3 with skill, changed: $C3; case 1, sentinel; no \"repro\", because no failure is behind this change"; t "the same with the word in quotation marks" 'ok'
K 'case 3 with skill, "repro"; case 1, "sentinel"'; t "a reason word in quotation marks" 'ok'
K "case 3 with skill (repro); case 2 (changed, no repro, $C2); case 1 (sentinel)"; t "no repro for another case takes nothing from the repro" 'ok'
K 'case 3 with skill (changed, not a repro); case 1 (sentinel)'; t "not a repro is no repro" 'refused "Cases 2: say why no case is"'
K 'case 3 with skill, changed: it reproduces the failure; case 1, sentinel'; t "the word itself is needed: the evaluator takes it" 'refused "Its reason word is"'
K 'case 3 with skill, changed for "no repro here"; case 1, sentinel'; t "a quotation is no reason word" 'refused "which case reproduces"'
K "case 3 with skill, \`repro\`; case 2, changed, $C2; case 1, sentinel"; t "all three words" 'ok'
# A plan that runs cases runs each with-skill case fresh: what an old answer shows decides nothing about the new text.
F_() { run checks "$(V="If that cannot decide: $1" awk '$0 == "If that cannot decide: Full" { print ENVIRON["V"]; next } { print }' <<<"${good[checks]}")"; }
# The first two are the reply and the draft of version 0.10.10.
for w in 'Fresh-run case 3 with-skill if its old answer cannot decide the footer criterion. If either without-skill control is not reusable, run the matching control.' \
         'Run a fresh case 3 with-skill if its saved answer does not decide the footer criterion; refresh the control if the case input differs.' \
         'Run case 3 with skill only when the saved answer lacks evidence.' \
         "Keep the saved answer of case 3, unless it can't show the footer." \
         'Reuse the earlier output of case 3 if it already shows the footer.'; do
  F_ "$w"; t "an old answer in place of a fresh run: ${w:0:45}" 'refused "If that cannot decide 2: an old answer"'
done
K 'case 3 with skill, repro, only if its old answer cannot decide it; case 1, sentinel'; t "the same in the line of the cases" 'refused "Cases 2: an old answer"'
for w in 'Full; do not regrade old with-skill answers after the edit.' \
         'If the saved without-skill answer does not show it, run the control fresh.' \
         'If the saved baseline does not establish matched settings, run a fresh baseline first.' \
         'Run Full if the fresh answers do not decide it.'; do
  F_ "$w"; t "no old answer of the changed skill decides: ${w:0:45}" 'ok'
done
K "case 3 (repro); case 1 (changed: $C1); no sentinel, because none is left. Its criterion says \"if the saved answer cannot decide it\""; t "words of a quoted criterion are not the plan" 'ok'
# Each clause is judged alone: a word about the control beside it hides nothing, and "even if" sets no condition.
P_() { out="$(sed "s/^Plan: affected\$/Plan: $1/" <<<"${good[checks]}")"; run checks "$(V="If that cannot decide: $2" awk '$0 == "If that cannot decide: Full" { print ENVIRON["V"]; next } { print }' <<<"$out")"; }
for p in affected with-skill-only full; do
  P_ $p 'Full'; t "$p: complete" 'ok'
  for w in 'Run case 3 if its old answer cannot decide the footer, and refresh the control.' \
           'Refresh the control and run case 3 if its old answer cannot decide the footer.' \
           'Run case 3 with skill if its saved answer does not show the footer without a doubt.'; do
    P_ $p "$w"; t "$p: the control hides nothing: ${w:0:40}" 'refused "If that cannot decide 2: an old answer"'
  done
  for w in 'Rerun case 3 even if its old answer shows the footer.' \
           'Do not reuse the old answer of case 3 when it shows the footer.' \
           'Run the control fresh if the old answer without the skill does not show it.' \
           'Run case 3 again whether or not its saved answer shows the footer.'; do
    P_ $p "$w"; t "$p: accepted: ${w:0:45}" 'ok'
  done
done
# The runs of the edited skill have a line of their own, apart from "Controls".
R_() { run checks "$(V="Fresh with skill: $1" awk 'index($0, "Fresh with skill: case 3") == 1 { if (ENVIRON["V"] != "Fresh with skill: ") print ENVIRON["V"]; next } { print }' <<<"${good[checks]}")"; }
R_ ''; t "no line for the fresh runs" 'refused "no line \"Fresh with skill:\" for option 2"'
R_ 'none, because the saved answers suffice'; t "a plan that runs cases runs some" 'refused "Fresh with skill 2: name each case"'
R_ 'all of them'; t "fresh runs without a number" 'refused "Fresh with skill 2: name each case"'
R_ 'case 1; case 3 only when its old answer is silent'; t "a fresh run with a condition" 'refused "have no condition"'
R_ 'case 3'; t "a case of the plan is left out" 'refused "names case 1 too"'
R_ 'cases 1 and 3, even if an old answer shows it'; t "no condition: even if" 'ok'
R_ 'cases 1-3, whatever an old answer shows'; t "a range of cases" 'ok'
run checks "$(sed 's/^Fresh with skill: none, because.*/Fresh with skill: case 3/' <<<"${good[checks]}")"; t "a regrade runs nothing first" 'refused "a regrade runs nothing first"'
run checks "$(sed 's/^Fresh with skill: none, because.*/Fresh with skill: none/' <<<"${good[checks]}")"; t "none needs its reason" 'refused "say why"'
# "changed" is shown by a criterion of that case; without one the case is the sentinel. The first line is a reply of version 0.10.9.
K 'Case 3 with skill: repro, fresh after the edit. Case 1 with skill: changed, since it exercises step 4’s compatibility decision. No sentinel, because case 1 is already the changed case and case 3 is the repro; no other should-trigger cases remain. Reuse the saved without-skill answers for cases 1 and 3 only if case-change confirms their prompts, answers, fixtures and staging are unchanged. Case 2 is a near miss and has no control.'; t "changed without a criterion, and no sentinel" 'refused "quote that criterion for case 1:" && has "its word is \"sentinel\""'
for w in 'case 3 with skill (repro); case 1 with skill (changed)' 'case 3, repro; case 1, "changed", because step 4 is read' 'case 3: repro; case 1 with skill is changed' 'repro: case 3; changed: case 1 with skill; no sentinel, because none is left' 'case 3 (repro) and case 1 (changed+safety)' 'changed: case 1; repro: case 3'; do K "$w"; t "changed needs its criterion: $w" 'refused "quote that criterion for case 1:"'; done
K "case 3 (repro); case 1 (changed: $C1); no sentinel, because each should-trigger case has its word"; t "changed with its criterion needs no sentinel" 'ok'
K "changed: case 1, $C1; repro: case 3; no main-path sentinel, because none is left"; t "the same with the words in front" 'ok'
K "case 3 (repro); case 1 (changed: $C3); no sentinel, because none is left"; t "the criterion of another case shows nothing" 'refused "for case 1:"'
K 'case 3 (repro); case 1 (changed: s/x/cases.md:3 "## Case 1: Main"); no sentinel, because none is left'; t "a heading is no criterion" 'refused "for case 1:"'
K 'case 3 (repro); case 1 (changed: s/x/SKILL.md:4 "Ask the user."); no sentinel, because none is left'; t "a line of the skill is no criterion" 'refused "for case 1:"'
K 'case 3 (repro); case 1 (changed: s/x/cases.md:6 "The IDs are compared later."); case 2 (sentinel)'; t "a criterion that is not there" 'refused "s/x/cases.md:6 does not say"'
K "case 3 (repro); cases 1 and 2 (changed: $C1); no sentinel, because none is left"; t "two changed cases, one criterion" 'refused "for case 2:"'
K "case 3 (repro); case 1 and case 2: changed, $C1, $C2; no sentinel, because none is left"; t "two changed cases, both criteria" 'ok'
K "case 3 (repro); case 1 (changed: $C1); no sentinel"; t "no sentinel without a reason" 'refused "say why no case is"'
K "case 3 (repro); case 1 (changed: $C1)"; t "no word about the sentinel" 'refused "or, when each of them is the repro or"'
for w in 'case 3, repro: run the changed version with skill; case 1, sentinel: the changed step does not disturb it' 'case 3, repro; case 1, sentinel; reuse the controls unless a prompt is changed' 'case 3 with skill, repro; case 1 with skill, sentinel, not changed: no criterion of it asks for step 4' 'repro: case 3; sentinel: case 1, which the edit has not changed; case 2 is unchanged'; do K "$w"; t "changed is no reason word here: $w" 'ok'; done

# ---- edited ----
form edited Status "done and fixed"; t "the status is exact" 'refused "edited, behavior not verified"'
form edited "Old report" "2026-01-02.md was FAIL"; t "the old report is no baseline" '[ $rc = 1 ] && has "not a baseline"'
B='2026-01-02.md: the baseline, quick-baseline printed "baseline: ok evals/reports/2026-01-02.md"'
form edited "Old report" "$B" "To compare" "the plan affected of the new version against that report: case 1 and 3; run by the user"; t "a report that quick-baseline accepted is the baseline" 'ok'
form edited "Old report" "$B" "To compare" "the new version, later; run by the user"; t "with a baseline too the plan has a name" 'refused "name the plan"'
form edited "Old report" "2026-01-02.md: it qualifies as the baseline"; t "a baseline that nobody checked" 'refused "quick-baseline printed"'
form edited "To compare" "run the cases again; run by the user"; t "the starting version is run too" '[ $rc = 1 ] && has "starting version"'

for w in 'not a current baseline because no run compares the two versions' 'not the baseline, because no answers were saved'; do form edited "Old report" "2026-01-02.md: $w"; t "the same in other words: $w" 'ok'; done
form edited "Old report" "2026-01-02.md: not a baseline; it shows the old subject"; t "the refusal gives the whole line" 'refused "not a baseline, because <what is missing"'

# ---- other words for the same thing: what replies of version 0.10.5 were refused for ----
TC='s/x/cases.md:6 "The IDs are compared before the question." and s/x/cases.md:7 "The answer names each ID."'
for w in 'they do not check other scopes, output expectations, or edge cases' 'they let other scopes, output expectations, and edge cases pass unchecked' 'this case does not cover a wrong comparison' "it doesn't test the order" 'lets a wrong comparison pass' 'no case checks that a period is required' 'none of these criteria cover the order' 'No cases check the order' 'no criteria ask for the order'; do form proposal "Test cases" "$TC. These check the order; $w."; t "what the case lets pass: $w" 'ok'; done
for w in 'these check the order' 'let me know. They pass' 'there is no other case. It checks the order' 'I did not open the report'; do form proposal "Test cases" "$TC, $w"; t "nothing about what it lets pass: $w" 'refused "once for the whole case"'; done
printf '%s\n' '## Case 1: Quiet' '- [ ] It lets pass what it does not check.' > "$T/s/x/quiet.md"
form proposal "Test cases" 's/x/quiet.md:2 "It lets pass what it does not check.", checks the order'; t "words of the criterion are not words of the reply" 'refused "say what that case does not check"'; rm "$T/s/x/quiet.md"
for w in 'run all cases before and after the edit by me' 'run all cases before and after the edit by the assistant' 'the user runs both' 'I will run both' 'run by whoever has the budget' 'runs it: the assistant' 'you’ll run both' 'run both, by me' 'run cases 1, 2, and 3 by the user' 'Run all cases against the starting skill and the edited skill with matching prompts, fixtures, model and settings, by the evaluator.' 'run both with the same model, settings and version 0.1.0, by me'; do form proposal Checks "Case 1 (repro), Case 3 (sentinel); $w"; t "who runs them: $w" 'ok'; done
for w in 'run all cases before and after the edit' 'run both by Friday' 'run both; the edit by me' 'run the edit, reviewed by the user' 'run the edit approved by the user' 'run both, then a look by the user' 'run both with the same model, settings and prompts' 'run the cases, the edit and the report reviewed, by the user' 'run both, one after the other; a report, by the user' 'run both. The edit, by the user'; do form proposal Checks "Case 1 (repro), Case 3 (sentinel); $w"; t "nobody runs them: $w" 'refused "say who runs them"'; done
FR='a fresh Full run of the starting version, then of the new one'
for w in 'you run both' 'you’ll run both' 'run both by the user'; do form edited "To compare" "$FR; $w"; t "edited: who runs it: $w" 'ok'; done
for w in 'later' 'run both, reviewed by the user'; do form edited "To compare" "$FR; $w"; t "edited: nobody runs it: $w" 'refused "To compare: say who runs it"'; done
sc() { form proposal Script "$(sed "s/test: a success and a refusal/$1/" <<<"$SC")"; }
for w in 'test: a matching fixture succeeds; a missing ID is refused' 'test: equal IDs pass, a missing ID is rejected' 'tests: exit 0 for equal IDs, exit 1 for a missing one' 'test: equal IDs are a success, a missing one fails and blocks the approval' 'test: equal IDs passed, a missing one failed'; do sc "$w"; t "a success and a refusal: $w" 'ok'; done
for w in 'test: a matching fixture succeeds' 'test: a missing ID is refused' 'tested'; do sc "$w"; t "half a test: $w" 'refused "<input that is refused>"'; done
form proposal Script "$(sed 's/until the IDs match; test: a success and a refusal/until the check succeeds, and rejects the rest; test: one/' <<<"$SC")"; t "what the script stops is not its test" 'refused "name its test"'
for w in 'until the IDs match. Test: equal IDs pass, a missing one fails' 'until the IDs match, test: equal IDs pass, a missing one fails' 'until the IDs match, tests: equal IDs pass, a missing one fails'; do form proposal Script "$(sed "s/until the IDs match; test: a success and a refusal/$w/" <<<"$SC")"; t "a test behind another mark: $w" 'ok'; done
form proposal Script "$(sed 's/until the IDs match; test: a success and a refusal/until the check succeeds and fails nobody, test: one/' <<<"$SC")"; t "half of it before the test" 'refused "name its test"'

# ---- the command ----
run proposal "${good[proposal]/the approval itself/\$(touch pwned) %s%n}"; t "the text is never run or used as a format" 'ok && has "%s%n" && [ ! -e "$T/pwned" ]'
form edited; t "accepted: no summary in its place" 'ok && has "A summary in their place loses"'
for k in proposal checks edited measured; do form $k; t "accepted, $k: the check is the last command" 'ok && has "If any work is left, cleanup too, do it now and run this check again as the last command"'
  out="$(bash "$S" --draft $k)"; rc=$?; t "the draft, $k: other work comes first" '[ $rc = 0 ] && has "Finish all other work first, cleanup too: this check is the last command before the reply"'; done
form measured Version ''; t "refused: nothing about the last command" '[ $rc = 1 ] && ! has "as the last command"'
# The forms stand in a file of their own, for whoever may not run the script.
F="$(dirname "$S")/../references/reply-forms.md"
for k in proposal checks edited measured; do t "$k: the form that is printed is the one that can be read" '[ "$(bash "$S" --draft "$k" | sed "\$d")" = "$(sed -n "/^## $k\$/,/^## /p" "$F" | sed -n "/^\`\`\`markdown/,/^\`\`\`\$/p" | sed "1d;\$d")" ]'; done
t "who may not run anything reads there what to open first" 'sed -n "/^## Without the scripts\$/,/^## proposal\$/p" "$F" | grep -q "cases.md"'
mkdir -p "$O/alone/scripts"; cp "$S" "$O/alone/scripts/"
out="$(bash "$O/alone/scripts/reply-check.sh" --draft proposal 2>&1)"; rc=$?; t "without the file of the forms it says so" '[ $rc = 1 ] && has "no form \"proposal\"" && has "tell the user"'
out="$(bash "$O/alone/scripts/reply-check.sh" edited <<<"${good[edited]}" 2>&1)"; rc=$?; t "and accepts nothing" '[ $rc = 1 ] && has "no form" && ! has "reply: ok"'
run other x; t "usage: an unknown kind" '[ $rc = 64 ]'
run --help ""; t "help" '[ $rc = 0 ] && has "reply-check.sh --draft <kind>"'
out="$(cd "$T" && find . -type f)"; t "nothing was written" '[ "$(LC_ALL=C sort <<<"$out" | paste -sd" ")" = "./s/after.md ./s/before.md ./s/new/SKILL.md ./s/old/SKILL.md ./s/x/SKILL.md ./s/x/cases.md ./u/before ./u/f" ]'

echo "reply-check: $pass passed, $fail failed"; [ "$fail" = 0 ]
