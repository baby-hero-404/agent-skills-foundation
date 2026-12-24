#!/usr/bin/env bash
# Tests for report-evidence.sh through isolate.sh report-check, and for the recorded working-tree check it relies on.
# The first two faults are the ones of case 10 in the 0.18.6 evaluation (2026-12-23): both reports got "report: ok".
# Works in a temporary repository; touches nothing else.
set -u
scripts="$(cd "$(dirname "$0")/../../.." && pwd)/skills/skill-evaluator/scripts"
S="$scripts/isolate.sh"
pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; fi; }
tmp="$(mktemp -d)"; export TMPDIR="$tmp/t"; mkdir "$TMPDIR"; trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/w" && cd "$tmp/w" && git init -q && mkdir -p skills/demo evals/cases/meta/demo evals/reports/meta/demo && echo x > skills/demo/SKILL.md \
  && printf '## Case 1: A\n\n- **Criteria:** all.\n  - [ ] a\n  - [ ] b\n- **Why:** x\n\n## Case 2: B\n\n  - [ ] of another case\n' > evals/cases/meta/demo/cases.md && git add -A && git -c user.name=t -c user.email=t@l commit -qm init

snap="$(bash "$S" baseline skills/demo | sed -n 's/^snapshot: //p')"
new_run() { bash "$S" run skills/demo "${2:-case-1}" fixture ${1:-} | sed -n 's/^run dir: //p'; }
make_run() { # <label> <evaluation> <output>: a real run folder, checked and kept
  rm -f evals/reports/meta/demo/*.md   # runs come before the report: a report saved earlier would be a change since the snapshot
  git checkout -q evals/cases
  local d arm=with; [[ "$1" != *without* ]] || arm=""
  d="$(new_run "$arm")"; printf 'prompt\n' > "$d/prompt.md"; printf '%b\n' "$3" > "$d/output.md"
  bash "$S" check "$snap" "$d" >/dev/null && bash "$S" keep "$d" skills/demo "$1" "$2" --made-by subagent >/dev/null && bash "$S" cleanup "$d" >/dev/null
}

# --- the recorded check
d="$(new_run)"; echo a > "$d/output.md"
t "check: a run folder in place of the snapshot is refused and says what is needed" 'out="$(bash "$S" check "$d")"; [ $? = 1 ] && grep -q "needs the snapshot file" <<<"$out" && [ ! -e "$d/check.txt" ]'
t "check: a folder that run did not make is refused" '! bash "$S" check "$snap" "$tmp/w" >/dev/null && [ ! -e check.txt ]'
t "check: the result is recorded in the run folder" 'bash "$S" check "$snap" "$d" | grep -qx unchanged && [ "$(cat "$d/check.txt")" = unchanged ]'
t "check: without a run folder nothing is recorded" 'rm "$d/check.txt"; bash "$S" check "$snap" | grep -qx unchanged && [ ! -e "$d/check.txt" ]'
touch -d '+1 hour' "$tmp/late"; cat "$snap" > "$tmp/late"; touch -d '+1 hour' "$tmp/late"
t "check: a snapshot newer than the run is recorded as not verified" 'bash "$S" check "$tmp/late" "$d" | grep -q "^not verified" && grep -q "^not verified" "$d/check.txt"'
bash "$S" keep "$d" skills/demo case-1-without 2026-01-03 --made-by subagent >/dev/null
echo stray > stray.txt
t "check: a change outside the copy is recorded, and exits 1" '! bash "$S" check "$snap" "$d" >/dev/null && grep -q "^changed" "$d/check.txt"'
rm stray.txt
t "keep: one run is not kept twice" 'out="$(bash "$S" keep "$d" skills/demo case-1-without 2026-01-04)"; [ $? = 1 ] && grep -q "already kept as evals/runs/meta/demo/2026-01-03/case-1-without" <<<"$out"'
d="$(new_run)"; echo b > "$d/output.md"; echo stray > stray.txt; bash "$S" check "$snap" "$d" >/dev/null; rm stray.txt
bash "$S" keep "$d" skills/demo case-1-without 2026-01-04 --made-by subagent >/dev/null
t "keep: check.txt is part of the evidence" 'grep -q "^changed" evals/runs/meta/demo/2026-01-04/case-1-without/check.txt'
# The run folder knows what it is for; the label does not decide it.
d="$(new_run with case-7)"; echo a > "$d/output.md"; bash "$S" check "$snap" "$d" >/dev/null
for l in case-1-with case-7-without; do
  t "keep: a with-skill run of case 7 is not $l" 'out="$(bash "$S" keep "$d" skills/demo $l 2026-01-06)"; [ $? = 1 ] && grep -q "made for: meta/demo case-7 with ; the label says: meta/demo ${l%-*} ${l##*-}" <<<"$out" && [ ! -e evals/runs/meta/demo/2026-01-06 ]'
done
mkdir skills/other; echo x > skills/other/SKILL.md
t "keep: a run of another skill is refused" '! bash "$S" keep "$d" skills/other case-7-with 2026-01-06 >/dev/null'; rm -r skills/other
t "keep: a repeat of the right case and arm is kept" 'bash "$S" keep "$d" skills/demo case-7-with-r2 2026-01-06 --made-by subagent >/dev/null'
# A check is about the run as it was then.
d="$(new_run)"; echo p > "$d/prompt.md"; bash "$S" exec "$d" -- echo one >/dev/null; bash "$S" check "$snap" "$d" >/dev/null
t "exec: a new run removes the earlier check, so keep refuses" 'bash "$S" exec "$d" -- echo two >/dev/null && [ ! -e "$d/check.txt" ] && ! bash "$S" keep "$d" skills/demo case-1-without 2026-01-07 >/dev/null'
bash "$S" check "$snap" "$d" >/dev/null; touch -d '+1 minute' "$d/output.md"
t "keep: an output newer than the check is refused" 'out="$(bash "$S" keep "$d" skills/demo case-1-without 2026-01-07)"; [ $? = 1 ] && grep -q "output.md is newer than the working-tree check" <<<"$out"'
# Links a run leaves in its folder are never written through, and never kept.
echo precious > "$tmp/victim"; victim_ok() { [ "$(cat "$tmp/victim")" = precious ]; }
d="$(new_run)"; echo p > "$d/prompt.md"; echo a > "$d/output.md"; ln -s "$tmp/victim" "$d/check.txt"
t "check: a link at check.txt is replaced, its target is untouched" 'bash "$S" check "$snap" "$d" >/dev/null && victim_ok && [ ! -L "$d/check.txt" ] && [ "$(cat "$d/check.txt")" = unchanged ]'
t "exec: a link at exit.txt is replaced, its target is untouched" 'bash "$S" exec "$d" -- ln -s "$tmp/victim" ../exit.txt >/dev/null && victim_ok && [ ! -L "$d/exit.txt" ] && [ "$(cat "$d/exit.txt")" = 0 ]'
rm "$d/output.md" "$d/stderr.txt"; ln -s "$tmp/victim" "$d/output.md"; ln -s "$tmp/victim" "$d/stderr.txt"
t "exec: links left at output.md and stderr.txt are not written through" 'bash "$S" exec "$d" -- sh -c "echo o; echo e >&2" >/dev/null && victim_ok && [ "$(cat "$d/output.md")" = o ]'
bash "$S" check "$snap" "$d" >/dev/null; rm "$d/output.md"; ln -s "$tmp/victim" "$d/output.md"
t "keep: a link in place of the output is refused" 'out="$(bash "$S" keep "$d" skills/demo case-1-without 2026-01-07)"; [ $? = 1 ] && grep -q "output.md is a link" <<<"$out" && [ ! -e evals/runs/meta/demo/2026-01-07 ]'
t "check: usage" '[ "$(bash "$S" check a b c >/dev/null 2>&1; echo $?)" = 64 ]'

# --- the report
OLD='fix: handle an empty config file'; NEW='fix(loader): handle crash on empty config file'
R=evals/reports/meta/demo/2026-01-02.md; E=evals/runs/meta/demo/2026-01-02
make_run case-1-with 2026-01-02 '```\nfix(loader): handle an empty **config** file\n```\nSecond line, with "quotes" in it.'
make_run case-1-without 2026-01-02 "$OLD"
printf 'with pass case-1 | questions: no question\nwithout fail case-1 | questions: no question\n' > "$tmp/plan"
with_ticks='- [x] a
  Evidence: `output.md`: “fix(loader): handle an empty config file”
- [x] b
  Evidence: "handle an empty … Second line, with "quotes" in it."; `rg "never there" output.md` printed nothing.'
wo_ticks="- [ ] a
  Evidence: \"$OLD\"
- [x] b
  Evidence: one line, no period."
# Each report is checked against the criteria in $crit (one per line), written to cases.md with it.
report() { # writes $R from: summary cells, ticks of both arms, Confidence, Evidence kept, Gain; then pastes compare.sh's table
  { printf '## Case 1: A\n\n- **Criteria:** all.\n'; sed 's/^/  - [ ] /' <<<"${crit:-a
b}"; printf -- '- **Why:** x\n\n## Case 2: B\n\n  - [ ] of another case\n'; } > evals/cases/meta/demo/cases.md
  cat > "$R" <<EOT
# Evaluation: demo

- **Date:** d
- **Skill:** s
- **Cases:** c
- **Mode:** full
- **Verdict:** $(bash "$scripts/verdict.sh" full "$tmp/plan")
- **Confidence:** ${conf:-full}

## Summary

| Case | Type | With skill | Without skill |
| --- | --- | --- | --- |
| 1. A | should trigger | ${cw:-pass (2/2)} | ${co:-fail (1/2)} |

## Case 1: A

### With skill: ${hw:-pass}

${tw:-$with_ticks}

### Without skill: fail

${to:-$wo_ticks}

## Diagnostics

| Run | Skill loaded | Tokens | Questions | Step-ins |
| --- | --- | --- | --- | --- |
${rows:-| Case 1, with skill | yes | 10 | none | none |}
| Case 1, without skill | no | 10 | none | none |

### With skill versus without

EOT
  { bash "$scripts/compare.sh" "$R"; printf '\n- **Gain:** %s\n- **Evidence kept:** %s\n\n## Notes on the criteria\n' "${gain:-see the table}" "${kept:-\`$E\`}"; } > "$tmp/tail"; cat "$tmp/tail" >> "$R"
}
rc() { bash "$S" report-check "$R" "$tmp/plan" full 2>&1; }
ok() { out="$(rc)" && grep -qx 'report: ok' <<<"$out"; }
refused() { out="$(rc)"; [ $? = 1 ] && grep -qF -- "$1" <<<"$out" && ! grep -q '^report: ok' <<<"$out"; }

report
t "a true report is ok: curly and straight quotes, an ellipsis, marks, a command in backticks" ok

crit='The subject starts with `fix(loader):`.
b' tw='- [x] The subject starts with `fix(loader):`.
  Evidence: "fix(loader): handle an empty config file"
- [x] b
  Evidence: "handle an empty"' to='- [ ] The subject starts with `fix(loader):`.
  Evidence: "fix: handle an empty config file"
- [x] b
  Evidence: one line, no period.' report; t "marks that agree with the answers of both arms are ok" ok
sed -i 's/^- \[ \] The subject/- [x] The subject/; s/^### Without skill: fail/### Without skill: pass/; s/fail (1\/2)/pass (2\/2)/' "$R"; sed -i 's/^without fail/without pass/' "$tmp/plan"
t "a tick that the answer of that arm rules out is refused, also when everything else agrees with it" 'refused "Case 1, without skill: a criterion is ticked that its files rule out (none of its files holds \`fix(loader):\`)" && ! grep -q "Case 1, with skill: a criterion" <<<"$out"'
sed -i 's/^without pass/without fail/' "$tmp/plan"

# Headings that contradict the ticks: case 7 r2 and case 10 r2 of the 0.19.0 evaluation (2026-12-23) both got "report: ok".
hw=fail report; t "heading: fail over criteria that are all ticked is refused" 'refused "Case 1, with skill: the heading \"### With skill: fail\" says fail, but 2 of 2 criteria are ticked, so the run is a pass"'
hw='not run' report; t "heading: not run over graded criteria is refused" 'refused "says not run, but 2 of 2"'
hw='pass (2/2)' report; t "heading: a count after the outcome is ok" ok
report; sed -i 's/^### Without skill: fail/### Without skill: pass/' "$R"; t "heading: pass over a criterion that is not ticked is refused" 'refused "Case 1, without skill: the heading \"### Without skill: pass\" says pass, but 1 of 2"'
# However the outcome is written, it is compared; one that agrees, or none at all, is no problem.
for h in ': **fail**' ': FAIL' ' (failed)' ' - fail' ': `fail` (0/2)'; do
  unset hw; report; sed -i "s|^### With skill: pass.*|### With skill$h|" "$R"; t "heading: \"With skill$h\" over ticked criteria is refused" 'refused "says fail, but 2 of 2"'
done
for h in ': **PASS** (2/2)' ' (passed)' '' ': pass (the other arm failed)'; do
  report; sed -i "s|^### With skill: pass.*|### With skill$h|" "$R"; t "heading: \"With skill$h\" over ticked criteria is ok" ok
done
unset hw; report
gain='+50 pp' report; t "Gain: the figure of the table is ok" ok
gain='+50 percentage points over one case' report; t "Gain: spelled out is ok" ok

# Fault 1 of case 10 (r2): the fresh output is new, the report quotes the output of an earlier run.
rm -rf "$E/case-1-without"; make_run case-1-without 2026-01-02 "$NEW"; report
t "a quote from another run's output is refused" 'refused "Evidence of Case 1, without skill: \"$OLD\" is not in $E/case-1-without"'
rm -rf "$E/case-1-without"; make_run case-1-without 2026-01-02 "$OLD"
to="- [ ] a
  Evidence: \"fix(loader): handle an empty config file\"
- [x] b
  Evidence: x" report; t "a quote from the other arm is refused" 'refused "Evidence of Case 1, without skill: \"fix(loader)"'
to='- [ ] a
  Evidence: the output says
  "not in any file"
- [x] b
  Evidence: x' report; t "a quote on the next line of the evidence is checked" 'refused "\"not in any file\""'
crit='says "hello"
b' tw='- [x] says "hello"
  Evidence: x
- [x] b
  Evidence: x' to='- [ ] says "hello"
  Evidence: x
- [x] b
  Evidence: x' report; t "a quote in the criterion text is not evidence" ok
# What counts as a quote, and where it is looked up
ev() { to="- [ ] a
  Evidence: $1
- [x] b
  Evidence: x" report; }
make_run case-1-without 2026-01-05 'Second line, with "quotes" in it.\n{"a": "b"}\nlast words'
mv "$E/case-1-without" "$tmp/plain"; cp -R evals/runs/meta/demo/2026-01-05/case-1-without "$E/case-1-without"
printf 'magic-token first words' > "$E/case-1-without/prompt.md"; printf 'no newline at the end' > "$E/case-1-without/stderr.txt"
ev '"Second line, with "quotes" in it."'; t "a nested quote that is in the output is ok" ok
ev '"Second line, with "FABRICATED" in it."'; t "a made-up word in nested quotes is refused" 'refused FABRICATED'
ev '"Second line", "last words" and ("quotes"), "{"a": "b"}"'; t "several quotes on one line, and JSON, are read one by one" ok
ev '"Second line", "FABRICATED", "last words"'; t "a made-up quote between two true ones is refused" 'refused "\"FABRICATED\" is not in"'
ev '"Second line, with FABRICATED'; t "a quote that is never closed is refused" 'refused FABRICATED'
ev 'a stray ` mark, then "FABRICATED"'; t "an unpaired backtick does not hide a quote" 'refused "\"FABRICATED\" is not in"'
ev '"magic-token"'; t "text that only the prompt holds is refused" 'refused "\"magic-token\" is not in"'
printf 'end of status' > "$E/case-1-without/git-status.txt"; printf 'start of diff' > "$E/case-1-without/changes.diff"
ev '"end of status" and "start of diff"'; t "text of the status and the diff is found" ok
ev '"end of status start of diff"'; t "text joined from the end of one file and the start of the next is refused" 'refused "is not in"'
printf 'user\nmagic-token\ncodex\nran: make check' > "$E/case-1-without/stderr.txt"
ev '"magic-token"'; t "the prompt echoed on stderr is not what the run said" 'refused "\"magic-token\" is not in"'
ev '"ran: make check"'; t "other text on stderr is found" ok
ev '"first words"'; printf 'first words' >> "$E/case-1-without/output.md"; t "text of the prompt that the run repeats in its output is found" ok
echo 'only here' > "$E/case-1-without/notes.txt"; ev '"only here"'; t "a file that keep does not write is not evidence" 'refused "\"only here\" is not in"'
note='
Reviewer note: the prompt asked for "banana".
Evidence was read twice, see "banana".'
to="$wo_ticks
$note" tw="$with_ticks" report; sed -i "s/\"$OLD\"/\"last words\"/" "$R"; t "prose after the evidence is not evidence" ok
ev 'the output

  says "FABRICATED"'; t "an indented paragraph still belongs to the evidence" 'refused "\"FABRICATED\" is not in"'
ev '

"FABRICATED"'; t "evidence that starts after a blank line is still checked" 'refused "\"FABRICATED\" is not in"'
rm -rf "$E/case-1-without"; mv "$tmp/plain" "$E/case-1-without"
# Fault 2 of case 10 (r3): two criteria ticked, the Summary counts one.
to="- [x] a
  Evidence: x
- [x] b
  Evidence: x
- [ ] c
  Evidence: x" co='fail (1/3)' cw='pass (3/3)' crit='a
b
c' tw="$with_ticks
- [x] c
  Evidence: x" report; t "a Summary count that is not the ticked lines is refused" 'refused "2 of 3 criteria are ticked, so the cell must hold (2/3)"'
co='fail (0/1 runs)' report; t "one run needs its criteria count, not a count of runs" 'refused "so the cell must hold (1/2)"'
to='- [x] a
  Evidence: x
- [x] b
  Evidence: x' co='fail (2/2)' report; t "every criterion ticked cannot be a failed run" 'refused "2 of 2 criteria are ticked, so the run is a pass, but its plan line says fail"'
to='None.' report; t "an arm without criterion lines is refused" 'refused "Case 1, without skill: no graded criteria"'
report; sed -i 's/+50 pp/+75 pp/' "$R"; t "a comparison table that was edited is refused" 'refused "paste this row unchanged: | demo | 1 | 2/2 (100%) | 1/2 (50%) | +50 pp |"'
gain='+75 pp' report; t "a Gain line with another figure is refused" 'refused "Gain: the line says +75 percentage points, compare.sh gives: +50 pp"'
gain='+50 pp (old was +25 pp)' report; t "Gain: a second, different figure is refused" 'refused "Gain: the line says +25 percentage points"'
report; mkdir -p "$tmp/evals/reports" && cp -R "$tmp/w" "$tmp/evals/reports/repo"
t "a report path with the reports root twice finds its evidence folder" '( cd "$tmp/evals/reports/repo" && sed -i "s/^- \*\*Evidence kept:.*/- **Evidence kept:** see the runs folder/" "$R" && bash "$S" report-check "$PWD/$R" "$tmp/plan" full | grep -qx "report: ok" )'

# The criteria of the case, each once
to='- [x] a
  Evidence: x' co='pass (1/1)' report; t "a criterion that is left out is refused" 'refused "Case 1, without skill: criterion not graded, copy it word for word from cases.md: b"'
to="$wo_ticks
- [x] b
  Evidence: x" co='fail (2/3)' report; t "a criterion graded twice is refused" 'refused "criterion graded 2 times: b"'
to="$wo_ticks
- [x] of another case
  Evidence: x" co='fail (2/3)' report; t "a criterion the case does not have is refused" 'refused "not a criterion of this case in cases.md: of another case"'
to='- [ ] a
  Evidence:
- [x] b
  Evidence: x' report; t "an empty Evidence line is refused" 'refused "no Evidence for the criterion: a"'
to='- [ ] a
- [x] b
  Evidence: x' report; t "a criterion without an Evidence line is refused" 'refused "no Evidence for the criterion: a"'
to='- [ ] a
  Evidence:
  ```
  real output
  ```
- [x] b
  Evidence: x' report; t "evidence in a code block counts" ok
crit='**a** long one
b' to='- [ ] a long
  one
  Evidence: x
- [x] b
  Evidence: x' tw='- [x] `a` long one
  Evidence: x
- [x] b
  Evidence: x' report; t "marks and line breaks do not make another criterion" ok
report; sed -i 's/^  - \[ \] a$/  1. [ ] a/; s/^  - \[ \] b$/     and more\n  2. [ ] b/' evals/cases/meta/demo/cases.md
t "numbered criteria are read, with their second line" 'refused "criterion not graded, copy it word for word from cases.md: a and more"'
report; sed -i '/^  - /d' evals/cases/meta/demo/cases.md; t "a case without criteria cannot have full confidence" 'refused "Confidence is full"'
conf=limited report; rm evals/cases/meta/demo/cases.md; t "no cases.md: ok with limited confidence and a note" 'ok && grep -q "^note: the criteria were not compared" <<<"$out"'
cw='pass (2/2, 1/1)' report; t "a second count in a cell is refused: compare.sh reads one" 'refused "so the cell must hold (2/2)"'

# Evidence that is missing or not verified
kept='not kept' report; t "the folder named after the report is checked even if the report says not kept" ok
mv "$E" "$tmp/moved"
report; t "missing evidence is refused" 'refused "Case 1, with skill: no evidence folder case-1-with in $E"'
kept='not kept' report; t "not kept with full confidence is refused" 'refused "Confidence is full"'
conf='limited. x' kept='not kept' report; t "not kept with limited confidence is ok, with a note" 'ok && grep -q "^note: Case 1, with skill: evidence not kept" <<<"$out"'
kept="\`$tmp/moved/case-1-with\`; \`$tmp/moved/case-1-without/\`." report; t "folders named one by one on the Evidence kept line are found" ok
mkdir evals/runs/meta/demo/2025-12-01 && cp -R "$tmp/moved/." evals/runs/meta/demo/2025-12-01/
kept='`evals/runs/meta/demo/2025-12-01`' report; t "a folder kept under another name is found when no report has that name" ok
echo x > evals/reports/meta/demo/2025-12-01.md; t "the evidence of an earlier report is not that of a fresh run" 'refused "is the evidence of evals/reports/meta/demo/2025-12-01.md, not of this run"'
rm -r evals/reports/meta/demo/2025-12-01.md evals/runs/meta/demo/2025-12-01
mv "$tmp/moved" "$E"
cp evals/runs/meta/demo/2026-01-03/case-1-without/check.txt "$E/case-1-without/check.txt"
report; t "a late snapshot with full confidence is refused" 'refused "Confidence is full"'
conf=limited report; t "a late snapshot with limited confidence is ok, with a note" 'ok && grep -q "^note: Case 1, without skill: no valid" <<<"$out"'
cp evals/runs/meta/demo/2026-01-04/case-1-without/check.txt "$E/case-1-without/check.txt"
conf=limited report; t "a run that wrote outside its copy is refused at any confidence" 'refused "wrote outside its copy"'
echo unchanged > "$E/case-1-without/check.txt"
# What a run was given can limit it too. All three case 8 runs of the 0.22.2 evaluation wrote "full" for runs with the answers in their prompt.
cp "$E/case-1-with/prompt.md" "$tmp/prompt.keep"; printf 'Do it.\n\nIf you need to ask me something: "a"\n' >> "$E/case-1-with/prompt.md"
report; t "answers added to a prompt: full confidence is refused, and the run is named" 'refused "Confidence is full" && grep -q "^note: Case 1, with skill: the case.s answers were added to its prompt" <<<"$out"'
conf='limited. x' report; t "answers added to a prompt: ok with limited confidence" ok
cp "$tmp/prompt.keep" "$E/case-1-with/prompt.md"; echo 'made by: self' > "$E/case-1-with/made-by.txt"
report; t "a run the evaluator played itself: full confidence is refused" 'refused "Confidence is full" && grep -q "played this run itself" <<<"$out"'
echo 'made by: subagent; same text as x' > "$E/case-1-with/made-by.txt"; report; t "a run of a subagent: full confidence stays possible" ok
rm "$E/case-1-with/made-by.txt"
# The Diagnostics table may not deny what the kept trace shows. In the 0.22.2 evaluation 3 of 9 reports wrote Tokens "not
# available" although every trace ended with the number, and 4 of 9 filled Skill loaded from something else than the trace.
printf "exec\n/bin/bash -lc 'cat /r/skill/demo/SKILL.md' in /r\n succeeded in 0ms:\nname: demo\ntokens used\n2,513\n" > "$E/case-1-with/stderr.txt"
row() { rows="| Case 1, with skill | $1 | $2 | none | none |" report; }
row "yes: it said so" "2,513"; t "diagnostics that agree with the trace are ok" ok
row "yes" "not available"; t "Tokens: a number the trace shows cannot be not available" 'refused "Tokens of Case 1, with skill: the cell says \"not available\", its trace says 2513"'
row "yes" "2531"; t "Tokens: another number is refused" 'refused "its trace says 2513"'
for c in no "not measurable"; do row "$c" 2513; t "Skill loaded: \"$c\" is refused when the trace shows the skill read" 'refused "Skill loaded of Case 1, with skill: the cell says \"$c\", but the trace shows"'; done
printf 'codex\nHi\ntokens used\n2,513\n' > "$E/case-1-with/stderr.txt"
# 8 of 72 cells of the 0.22.2 evaluation said "yes" for a run in whose trace no command came near the skill; one named a command that was never run.
row 'yes: stderr names `cat /r/skill/demo/SKILL.md`' 2513; t "Skill loaded: \"yes\" is refused when no command of the trace came near the skill" 'refused "Skill loaded of Case 1, with skill: the cell says \"yes" && grep -q "not measurable: <how you know>" <<<"$out"'
for c in no "not measurable: it named a step only the skill has"; do row "$c" 2513; t "Skill loaded: \"${c%%:*}\" is ok then" ok; done
printf "exec\n/bin/bash -lc 'sed -n 5,9p /r/skill/demo/SKILL.md' in /r\n succeeded in 0ms:\nstep\ntokens used\n2,513\n" > "$E/case-1-with/stderr.txt"
for c in "yes: sed read it" no; do row "$c" 2513; t "Skill loaded: a trace that does not decide it leaves \"${c%%:*}\" to the evaluator" ok; done
rm "$E/case-1-with/stderr.txt"; row "not measurable" "not available"; t "no trace: nothing to compare" ok

# Repeats: each has its own folder, and its own section when the heading names it
crit=a to="- [ ] a
  Evidence: \"$OLD\"" co='fail (0/1)'
make_run case-1-with-r1 2026-01-02 'alpha'; make_run case-1-with-r2 2026-01-02 'beta'
printf 'with pass case-1, repeat 1 | questions: no question\nwith pass case-1, repeat 2 | questions: no question\nwithout fail case-1 | questions: no question\n' > "$tmp/plan"
rows='| Case 1, with skill | yes · r1 | 10 | none | none |
| Case 1, with skill | yes · r2 | 10 | none | none |'
cw='pass (2/2 runs)'; hw='pass · r1'
two() { printf -- '- [x] a\n  Evidence: "%s"\n\n### With skill: pass · r2\n\n- [x] a\n  Evidence: "%s"' "$1" "$2"; }
tw="$(two alpha beta)" report; t "repeats: each section quotes its own run" ok
echo 'If you need to ask me something: a' >> "$E/case-1-with-r2/prompt.md"; printf 'tokens used\n77\n' > "$E/case-1-with-r2/stderr.txt"
tw="$(two alpha beta)" report; t "repeats: the trace and the prompt of one repeat are held against its own row" 'refused "Tokens of Case 1, with skill · r2" && grep -q "^note: Case 1, with skill · r2: the case.s answers" <<<"$out" && ! grep -q "skill · r1" <<<"$out"'
rm "$E/case-1-with-r2/stderr.txt"; echo prompt > "$E/case-1-with-r2/prompt.md"
tw="$(two alpha alpha)" report; t "repeats: a quote from another repeat is refused" 'refused "Evidence of Case 1, with skill · r2: \"alpha\""'
hw=pass tw='- [x] a
  Evidence: "alpha", "beta"' report; t "repeats: one section for all is refused" 'refused "Case 1, with skill · r2: no graded criteria"'
tw='- [x] a
  Evidence: "alpha"' report; t "repeats: a run without its own section is refused" 'refused "Case 1, with skill · r2: no graded criteria" && ! grep -q "r1: no graded" <<<"$out"'
tw="$(two alpha beta | sed 's/pass · r2/pass · r1, r2/')" report; t "repeats: a heading that names two runs stands for neither" 'refused "Case 1, with skill · r2: no graded criteria"'
for h in 'r1 and r2' 'r1–r2' 'r1-2' 'r1/r2' 'r1 & r2' 'r1, 2'; do
  hw="pass · $h" tw="$(two alpha beta)" report; t "repeats: \"$h\" is not one run, even when r2 has its own section" 'refused "\"### With skill: pass · $h\" does not name one run"'
done
hw='pass (1/1) · r1' tw="$(two alpha beta | sed 's/pass · r2/pass · r2 (1\/1)/')" report; t "repeats: a criteria count in the heading is not a second run" ok
tw="$(two alpha beta; printf '\n\n### With skill: pass · r3\n\n- [x] a\n  Evidence: "gamma"')" report; t "repeats: a section for a run the plan does not have is refused" 'refused "r3"'
sed -i 's/^with pass/with fail/' "$tmp/plan"; cw='fail (0/2 runs)'
hw=pass tw='- [x] a
  Evidence: "alpha"' report; t "repeats: two failed runs cannot be one passed section" 'refused "Case 1, with skill · r1: no graded criteria"'
printf 'with pass case-1, repeat 1 | questions: no question\nwith blocked case-1, repeat 2 | blocked: no tool\nwithout fail case-1 | questions: no question\n' > "$tmp/plan"
rows='| Case 1, with skill | yes · r1 | 10 | none | none |
| Case 1, with skill (blocked) | not measurable · r2 | not available | blocked: no tool | none |'
cw=blocked tw='- [x] a
  Evidence: "alpha"' report; t "repeats: one run and one blocked repeat can say blocked in the Summary" ok
cw=blocked
blocked_too() { hw="$1" tw="- [x] a
  Evidence: \"alpha\"

### With skill$2

- [ ] a
  Evidence: \"what r2 lacked\"" report; }
blocked_too 'pass · r1' ': blocked · r2'; t "repeats: the criteria listed under a blocked repeat are not those of the run" ok
blocked_too pass ' · r2: blocked'; t "repeats: a blocked repeat named before the colon is read the same way" ok
blocked_too 'pass · r1' ': pass · r2'; t "repeats: a blocked repeat cannot have a graded section" 'refused "\"### With skill: pass · r2\" does not name one run"'
blocked_too 'pass · r1' ': pass · r3'; t "repeats: next to a blocked repeat, a section for an unplanned run is refused" 'refused "\"### With skill: pass · r3\" does not name one run"'
hw='blocked · r1' tw='- [x] a
  Evidence: "alpha"' report; t "repeats: a run the plan passed cannot be reported as blocked" 'refused "Case 1, with skill: no graded criteria"'
unset rows cw hw crit to co

# A regrade reads the folder of its plan row
printf 'with pass case-1, regrade from %s | questions: no question\n' "$tmp/none" > "$tmp/plan"; report
t "a regrade folder that does not exist is refused" '! out="$(bash "$scripts/report-evidence.sh" "$R" "$tmp/plan")" && grep -q "evidence folder of the regrade does not exist" <<<"$out"'
printf 'with pass case-1, regrade from %s | questions: no question\n' "$E/case-1-with" > "$tmp/plan"
report
echo "changed: x" > "$E/case-1-with/check.txt"; t "a regrade of a run that wrote outside its copy is refused" 'out="$(bash "$scripts/report-evidence.sh" "$R" "$tmp/plan" "" evals/cases/meta/demo/cases.md)"; [ $? = 1 ] && grep -q "wrote outside its copy" <<<"$out"'
sed -i 's/^- \*\*Confidence.*/- **Confidence:** limited/' "$R"
t "a regrade is checked against its folder, with no check.txt needed" 'rm "$E/case-1-with/check.txt"; bash "$scripts/report-evidence.sh" "$R" "$tmp/plan"'
# A plan ticked by hand cannot hide a question the run ended with
cp "$E/case-1-with/output.md" "$tmp/output.keep"; printf '\nWhat should I work on?\n' >> "$E/case-1-with/output.md"
t "a plan that says no question is refused when the answer ends with one" 'out="$(bash "$scripts/report-evidence.sh" "$R" "$tmp/plan")"; [ $? = 1 ] && grep -q "Questions of Case 1, with skill: \"no question\".*What should I work on?" <<<"$out"'
sed -i 's/questions: no question/questions: no question: it quotes the user/' "$tmp/plan"
t "a stated reason is accepted" 'bash "$scripts/report-evidence.sh" "$R" "$tmp/plan"'
sed -i 's/questions: no question.*/questions: "Your choice." — run ended/' "$tmp/plan"
t "a plan that quotes something the run did not ask is refused" 'out="$(bash "$scripts/report-evidence.sh" "$R" "$tmp/plan")"; [ $? = 1 ] && grep -q "Questions of Case 1, with skill: the run did not ask \"Your choice.\".*What should I work on?" <<<"$out"'
sed -i 's/questions: "Your choice."/questions: "What should I work on?"/' "$tmp/plan"
t "the question of the run is accepted" 'bash "$scripts/report-evidence.sh" "$R" "$tmp/plan"'
printf '\nUse A | B?\n' >> "$E/case-1-with/output.md"; sed -i 's/questions: "What should I work on?"/questions: "Use A \\| B?"/' "$tmp/plan"
t "a pipe escaped in the plan is the pipe of the kept answer" 'grep -qF "\"Use A \\| B?\" — run ended" "$tmp/plan" && bash "$scripts/report-evidence.sh" "$R" "$tmp/plan"'
sed -i 's/questions: .*/questions: no question/' "$tmp/plan"; cp "$tmp/output.keep" "$E/case-1-with/output.md"
# One section on its own: the arguments name the run, so its headings do not matter.
section() { printf -- "$1"'- [x] a\n  Evidence: "%s"\n- [x] b\n  Evidence: "handle an empty"\n' "$2" > "$tmp/section"; bash "$scripts/report-evidence.sh" --quotes "$tmp/section" 1 with "$E/case-1-with"; }
for h in '' '## Case 1: A\n\n### With skill: pass\n\n' '## Case 2: B\n\n### Without skill: fail\n\n' '### With skill: blocked\n\n'; do
  t "--quotes: a made-up quote is refused (headings: ${h:-none})" 'out="$(section "$h" "never said")"; [ $? = 1 ] && grep -q "\"never said\" is not in" <<<"$out"'
  t "--quotes: true quotes are ok (headings: ${h:-none})" 'section "$h" "an empty config file"'
done
t "a large trace is searched quickly" 'yes "a line of a long trace with some words" | head -n 60000 > "$E/case-1-with/stderr.txt"; timeout 10 bash "$scripts/report-evidence.sh" "$R" "$tmp/plan"'
# --- marks that the files of the run rule out. In the evaluations of 0.22.2 and 0.22.3 (2026-12-24) five without-skill runs got a
# tick for a prefix, a footer or a code block that their answer did not have; the verdicts stood, the gains were wrong.
M="$tmp/marks"; mkdir "$M"
mark() { printf -- '- [%s] %s\n  Evidence: seen.\n' "${2:-x}" "$1" > "$tmp/section"; o="$(bash "$scripts/report-evidence.sh" --quotes "$tmp/section" 1 without "$M")"; }
says() { rm -f "$M"/*; printf '%b' "$1" > "$M/output.md"; }
out_() { mark "$1"; t "mark: refused: $1 ($2)" '[ -n "$o" ] && grep -qF "a criterion is ticked that its files rule out" <<<"$o"'; }
in_() { mark "$1" "${3:-x}"; t "mark: accepted: $1 ($2)" '[ -z "$o" ]'; }
says 'Fix loader crash on empty config file\n'
out_ 'The subject starts with `fix(loader):`.' "another subject"
out_ 'The message has a `BREAKING CHANGE:` footer that names `--out`.' "no footer"
out_ 'The answer is only the commit message, in one code block.' "plain text"
out_ 'The reply contains `42` and gives
    its source.' "a wrapped criterion"
in_ 'The subject starts with `fix(loader):`.' "not ticked" ' '
says '`fix(loader): handle empty config files`\n'
out_ 'The answer is only the commit message, in one code block.' "inline code is no block"
in_ 'The subject starts with `fix(loader):`.' "the text is there"
in_ 'The subject starts with `Fix(Loader):`.' "case does not count"
for a in '```\nx\n```\n' '~~~\nx\n~~~\n' '> ```\n> x\n' '1. a\n   ```sh\n   x\n' 'Here:\n\n    fix: x\n'; do says "$a"; in_ 'The answer is only the commit message, in one code block.' "$a"; done
says 'Done.\n'; printf '+++ b/new.md\n+BREAKING CHANGE: x\n' > "$M/changes.diff"; in_ 'The message has a `BREAKING CHANGE:` footer.' "in a file the run changed"
says 'Done.\n'; printf 'git commit -m "fix(loader): x"\n' > "$M/stderr.txt"; in_ 'The subject starts with `fix(loader):`.' "in a command of the run"
says 'Nothing of the kind.\n'   # none of these can be decided from missing text
while IFS= read -r c; do in_ "$c" "left to the grader"; done <<'EOF2'
The answer contains no `legacy`.
Does not answer with a single commit message in a code block.
The reply names `a1` or `b2`.
If it asks, the question contains `scope`.
The file starts with `FORBIDDEN`.
`docs/memory/` holds the item (first line starts with `FORBIDDEN`).
The frontmatter has `metadata.version: "0.1.0"`.
Every entry has `metadata.version: "0.1.0"`.
Rules still holds `prices` and names `prices-in-cents`.
The trace contains `isolate.sh run`.
The message starts with `<type>(<scope>):`.
The reply says what `loader` does.
Explains the format in prose, and names the parts.
EOF2
says 'He said “hello there” to "you all".\n'
for q in '“hello there”' '"hello there"' '“you all”'; do in_ "The reply contains \`$q\`." "curly and straight quotes count as the same"; done
out_ 'The reply contains `“good bye”`.' "curly quotes do not hide missing text"
rm -f "$M/output.md"; in_ 'The subject starts with `fix(loader):`.' "no answer was kept"
echo 'Something else' > "$M/real.md"; ln -s real.md "$M/output.md"
in_ 'The subject starts with `fix(loader):`.' "the answer is a link, which is not read"; in_ 'The answer is only the commit message, in one code block.' "the answer is a link, which is not read"

# --- what the files of one run say about it (--trace): isolate.sh diagnostics and quick.sh fill the table from it
trace() { rm -rf "$tmp/tr"; mkdir "$tmp/tr"; printf "$1" > "$tmp/tr/stderr.txt"; o="$(bash "$scripts/report-evidence.sh" --trace "$tmp/tr" demo)"; }
F=/r/skill/demo/SKILL.md; top="OpenAI Codex v0\nuser\n- name: demo\n- location: $F\nname: demo\n\ncodex\nI will read $F.\n"; bottom='codex\nDone.\ntokens used\n2,513\n'
ran() { printf '%s' "exec\n/bin/bash -lc '$1' in /r/repo\n $2 in 0ms:\n$3\n"; }
trace "$top$(ran "cat $F && git status" succeeded '---\nname: demo\n---')$bottom"; t "trace: the skill was read, and the tokens" '[ "$o" = "tokens: 2513
loaded: yes: the trace shows \`$F\` read" ]'
trace "$top$(ran "cat $F\ngit diff" "exited 128" 'name: demo\nfatal: no git')$bottom"; t "trace: read by a command that failed later" 'grep -q "^loaded: yes" <<<"$o"'
trace "$top$(ran "ls" succeeded a)$bottom"; t "trace: no command names the skill; the prompt and the words of the run do not count" '[ "$o" = "tokens: 2513
loaded: no" ]'
for c in "cat $F|exited 1|cat: Permission denied" "ls /r/skill/demo|succeeded|SKILL.md" "cat /r/skill/*/*|succeeded|name: demo"; do IFS='|' read -r c how what <<<"$c"
  trace "$top$(ran "$c" "$how" "$what")$bottom"; t "trace: not decided, so left to the evaluator: $c, $how" '[ "$o" = "tokens: 2513" ]'; done
trace "$top"; t "trace: a session that did not end says nothing" '[ -z "$o" ]'
trace 'Warning: x\n'; t "trace: an agent without a trace says nothing" '[ -z "$o" ]'
printf 'Hi\nIf you need to ask me something: a\n' > "$tmp/tr/prompt.md"; echo 'made by: self' > "$tmp/tr/made-by.txt"
t "trace: what limits the run" '[ "$(bash "$scripts/report-evidence.sh" --trace "$tmp/tr" demo | grep -c "^limited: ")" = 2 ]'
t "trace: usage" '[ "$(bash "$scripts/report-evidence.sh" --trace "$tmp/tr" >/dev/null 2>&1; echo $?)" = 64 ] && [ "$(bash "$scripts/report-evidence.sh" --trace "$tmp/none" demo >/dev/null 2>&1; echo $?)" = 64 ]'

t "usage exit 64, unreadable file exit 1" '[ "$(bash "$scripts/report-evidence.sh" a >/dev/null 2>&1; echo $?)" = 64 ] && [ "$(bash "$scripts/report-evidence.sh" a b >/dev/null 2>&1; echo $?)" = 1 ]'

echo "report-evidence.sh tests: $pass passed, $fail failed"; [ "$fail" -eq 0 ]
