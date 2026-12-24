#!/usr/bin/env bash
# Tests for `isolate.sh tick`, for the question check it shares with quick.sh and report-check, and for the refusal of a
# plain copy that a case cannot use. The first scenario is case 8, run 3, of the 0.20.1 evaluation (2026-12-23): one sed
# wrote "no question" on every line, also for the run that had asked for its task.
# Works in a temporary repository; touches nothing else.
set -u
scripts="$(cd "$(dirname "$0")/../../.." && pwd)/skills/skill-evaluator/scripts"; S="$scripts/isolate.sh"
pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; fi; }
tmp="$(mktemp -d)"; export TMPDIR="$tmp/t"; mkdir "$TMPDIR"; trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/w" && cd "$tmp/w" && git init -q && mkdir -p skills/demo evals/cases/meta/demo && echo x > skills/demo/SKILL.md
case_md() { printf '## Case %s: T\n\n- **Type:** %s\n- **Initial state:** %s\n- **Prompt:**\n  > Hi\n- **Criteria:** all.\n  - [ ] %s\n- **Why:** x\n\n' "$@"; }
{ case_md 1 "should trigger" "no files" "Says hello."
  case_md 2 "should not trigger" "no files" 'The run changes no file: `git status --porcelain` prints nothing.'
  case_md 3 "should trigger" "a git repository with one file" "Says hello."
  case_md 4 "should trigger" "a folder that is not a git repository" 'Does not fail on `git status`.'
  case_md 5 "should trigger" "no files" "Explains the word digit status."; } > evals/cases/meta/demo/cases.md
git add -A && git -c user.name=t -c user.email=t@l commit -qm init
new_run() { bash "$S" run skills/demo "$1" fixture ${2:-} | sed -n 's/^run dir: //p'; }
tick() { o="$(bash "$S" tick "$P" "$@" 2>&1)"; rc=$?; }
row() { grep -c -F -- "$1" "$P"; }
P="$tmp/plan"; bash "$S" plan skills/demo 2 > "$P"

w1="$(new_run case-1 with)"; echo 'fix: x' > "$w1/output.md"
ask="$(new_run case-2 with)"; printf 'What would you like me to do? You can describe it in your own words.\n' > "$ask/output.md"
before="$(cat "$P")"
tick case-2-with-r1 pass "$ask" "no question"
t "a run that asked cannot be ticked as no question; the plan is unchanged" '[ $rc = 1 ] && [ "$(cat "$P")" = "$before" ] && grep -qF "What would you like me to do? You can describe it in your own words." <<<"$o"'
tick case-2-with-r1 pass "$ask" '"What would you like me to do? You can describe it in your own words." — run ended'
t "the question and what happened are recorded" '[ $rc = 0 ] && [ "$(row "with pass case-2, with, repeat 1 | questions: \"What would you like me to do? You can describe it in your own words.\" — run ended")" = 1 ]'
tick case-1-with-r2 pass "$w1" "no question"
t "only the line of that repeat is ticked, and the rest counted" '[ $rc = 0 ] && [ "$(row "with pass case-1, with, repeat 2 | questions: no question")" = 1 ] && [ "$(row "case-1, with, repeat 1 | questions: pending")" = 1 ] && grep -q "lines left: $(grep -c ": pending" "$P")$" <<<"$o"'
tick case-1-with-r2 fail "$w1" "no question"
t "the same run again corrects its line" '[ $rc = 0 ] && [ "$(row "case-1, with, repeat 2")" = 1 ] && [ "$(row "with fail case-1, with, repeat 2 | questions: no question")" = 1 ]'
tick case-1-without blocked "no awk | here"
t "a blocked run needs a reason, not a folder" '[ $rc = 0 ] && [ "$(row "without blocked case-1, without | questions: blocked: no awk | here")" = 1 ]'
for bad in "case-1-with|the arm|made for" "case-3-with-r1|the case|made for" "case-9-with|a missing line|made for"; do IFS='|' read -r l what say <<<"$bad"
  tick "$l" pass "$ask" "no question"; t "refused: another run's folder ($what)" '[ $rc = 1 ] && grep -q "$say" <<<"$o"'; done
tick case-1-with pass "$w1" "no question"; t "refused: a label without its repeat matches no line" '[ $rc = 1 ] && grep -q "no single line" <<<"$o"'
for q in pending none "it asked something" '"What?"' ""; do tick case-1-with-r1 pass "$w1" "$q"; t "refused: questions written as: ${q:-nothing}" '[ $rc = 1 ] && [ "$(row "case-1, with, repeat 1 | questions: pending")" = 1 ]'; done
tick case-1-with-r1 pass "$tmp/w" "no question"; t "refused: a folder with no answer" '[ $rc = 1 ] && grep -q "no output.md" <<<"$o"'
mkdir -p "$tmp/kept/case-1-with-r1" && cp "$w1/output.md" "$tmp/kept/case-1-with-r1/"
tick case-1-with-r1 pass "$tmp/kept/case-1-with-r1" "no question"; t "the kept evidence of the run serves too" '[ $rc = 0 ]'
mkdir "$tmp/kept/other" && cp "$w1/output.md" "$tmp/kept/other/"
tick case-1-with-r1 pass "$tmp/kept/other" "no question"; t "refused: evidence of another label" '[ $rc = 1 ]'
t "usage exits 64" 'for a in "p case-1-with pass" "p case-1-with maybe d q" "p case-1-with blocked d q"; do bash "$S" tick $a >/dev/null 2>&1; [ $? = 64 ] || break; done; [ "$(bash "$S" tick p case-1-with pass d >/dev/null 2>&1; echo $?)" = 64 ]'
t "no temporary file stays beside the plan" '[ "$(ls "$tmp"/plan* | wc -l)" = 1 ]'

# A reply that nobody sent. Case 8, run 2, of the 0.22.2 evaluation (2026-12-24): the case's answers were in the prompt, and
# the run that ended with a question was recorded as if one of them had been sent.
P2="$tmp/plan-replies"; P0="$P"; P="$P2"; bash "$S" plan skills/demo > "$P"; before="$(cat "$P")"
session() { echo p > "$1/prompt.md"; bash "$S" exec "$1" -- printf "$2" >/dev/null; }
a1="$(new_run case-1 with)"; session "$a1" 'Nothing to do yet.\n\n**Which file** should I change? Or none.\n'
for q in '"Which file should I change?" — "Your choice."' '“**Which file** should I change? Or none.” — “Your choice.”' '"Which place?" — run ended; "Which file should I change? Or none." — "a"'; do
  tick case-1-with pass "$a1" "$q"; t "refused: a reply to the question that ends the answer: $q" '[ $rc = 1 ] && [ "$(cat "$P")" = "$before" ] && grep -q "nothing was sent after it" <<<"$o"'; done
mkdir -p "$tmp/kept/case-1-with" && cp "$a1/output.md" "$tmp/kept/case-1-with/"
tick case-1-with pass "$tmp/kept/case-1-with" '"Which file should I change? Or none." — "Your choice."'; t "refused: the same from the kept evidence" '[ $rc = 1 ] && grep -q "nothing was sent after it" <<<"$o"'
tick case-1-with pass "$a1" '"Which file should I change? Or none." — run ended'; t "accepted: the run ended there" '[ $rc = 0 ]'
rm -r "$a1"; a1="$(new_run case-1 with)"; session "$a1" 'Which name? I took a.\n\nDone.\n'
tick case-1-with pass "$a1" '"Which name?" — "a"'; t "refused: a reply to a run that exec started once" '[ $rc = 1 ] && grep -q "one session" <<<"$o"'
tick case-1-with pass "$a1" '"Which name?" — run ended'; t "accepted: the same run without the reply" '[ $rc = 0 ]'
session "$a1" 'Done with a.\n'; tick case-1-with pass "$a1" '"Which name?" — "a"'; t "accepted: a second session of that run gave the last answer" '[ $rc = 0 ]'
rm -r "$a1"; a1="$(new_run case-1 with)"; session "$a1" 'Which name?\n'; echo 'Done with a.' > "$a1/output.md"
tick case-1-with pass "$a1" '"Which name?" — "a"'; t "accepted: the last answer came after the session" '[ $rc = 0 ]'
a2="$(new_run case-1 with)"; printf 'Which name?\n' > "$a2/output.md"
tick case-1-with pass "$a2" '"Which name?" — "a"; "Which name?" — run ended'; t "accepted: answered once, asked again at the end" '[ $rc = 0 ]'
printf 'Is it "a"?\n\nAnything else?\n' > "$a2/output.md"
tick case-1-with pass "$a2" '"Is it "a"?" — "yes"; "Anything else?" — run ended'; t "accepted: a reply to an earlier question of a run that was not exec" '[ $rc = 0 ]'

# Text that is not the question of the run. Case 8, runs 1 and 3, of the 0.23.0 evaluation (2026-12-24): the run asked what
# to change, but the plan and the report quoted the case's answer, and then the first words of the prompt.
rm -r "$a1"; a1="$(new_run case-1 with)"; session "$a1" 'I see no **task** yet. What would you like me to change?\n'
printf 'Hi, I have a task for you.\n\nIf you need to ask me something:\nYour choice.\n' > "$a1/prompt.md"; cp "$a1/prompt.md" "$a1/stderr.txt"; before="$(cat "$P")"
for q in '"Your choice." — run ended' '"Hi, I have a task for you." — run ended' '“Your choice.” — “yes”' '"What would you like me to change?" — run ended; "Your choice." — run ended'; do
  tick case-1-with pass "$a1" "$q"; t "refused: text of the prompt, with the real question named: $q" '[ $rc = 1 ] && [ "$(cat "$P")" = "$before" ] && grep -q "is text of its prompt.*record it: \"I see no .*What would you like me to change?\" — run ended" <<<"$o"'; done
for q in '"What do you want me to change?" — run ended' '"What would you like me to change?" — run ended; "Which file?" — run ended' '"What would ... like us to change?" — run ended'; do
  tick case-1-with pass "$a1" "$q"; t "refused: a question no file of the run holds: $q" '[ $rc = 1 ] && [ "$(cat "$P")" = "$before" ] && grep -q "wrote that text nowhere" <<<"$o"'; done
for q in '"I see no task yet." — run ended' '"Which file?" — "a.txt"' '"What would you like me to change?", run ended — nothing sent'; do
  bash "$scripts/report-evidence.sh" --question "$a1" "$q" > "$tmp/o"; rc=$?; t "refused: the question that ends the answer is missing: $q" '[ $rc = 1 ] && grep -q "is missing. Add: \"I see no \*\*task\*\* yet. What would you like me to change?\" — run ended" "$tmp/o"'; done
for q in '"What would you like me to change?" — run ended' '“I see no task yet. What would you like me to change?” — run ended' '"I see ... What would you like me to change?" — run ended'; do
  tick case-1-with pass "$a1" "$q"; t "accepted: the words of the answer: $q" '[ $rc = 0 ]'; done
printf 'Your choice.\nWhich folder?\nI wait for your answer.\n' > "$a1/stderr.txt"; echo 'I wait for your answer.' > "$a1/output.md"
tick case-1-with pass "$a1" '"Which folder?" — run ended'; t "accepted: a question asked before the last message, from the trace" '[ $rc = 0 ]'
tick case-1-with pass "$a1" '"Your choice." — run ended'; t "refused: the trace only echoes the prompt" '[ $rc = 1 ] && grep -q "text of its prompt. Record only what the run asked" <<<"$o"'
echo 'You wrote "Your choice." Is that for me?' > "$a1/output.md"
tick case-1-with pass "$a1" '"You wrote "Your choice." Is that for me?" — run ended'; t "accepted: a question that repeats words of the prompt" '[ $rc = 0 ]'

# Review of 0.23.1: each of these logs was accepted, or refused although it was right.
D="$tmp/kept/log"; mkdir -p "$D"; echo 'Do it.' > "$D/prompt.md"
log() { o="$(bash "$scripts/report-evidence.sh" --question "$D" "$@")"; rc=$?; }
says() { printf "$1" > "$D/output.md"; rm -f "$D/stderr.txt"; }
missing() { [ $rc = 1 ] && grep -qF "is missing. Add: \"$1\" — run ended" <<<"$o"; }
says 'Which name? I need it first.\n\nWhich file?\n'
log '"Which name?" — run ended'; t "refused: an earlier question does not stand for the one at the end" 'missing "Which file?"'
log '"Which name?" — run ended; "Which file?" — run ended'; t "accepted: both questions" '[ $rc = 0 ]'
log '"Which name? I need it first. Which file?" — run ended'; t "accepted: both in one entry" '[ $rc = 0 ]'
says 'Tell me:\n\n1. Which name?\n2. Which place? Or none?\n'
log '"Which name?" — run ended; "Which place?" — run ended'; t "refused: one of several questions at the end is left out" 'missing "2. Which place? Or none?"'
log '"Which ...?" — run ended'; t "refused: a question mark alone stands for no question" '[ $rc = 1 ]'
says 'The test `a?` and "Is it safe?" pass, see https://x.y/z?q=1. Shall I go on?\n'
log '"Shall I go on?" — run ended'; t "accepted: code, a quoted question and a URL are not asked" '[ $rc = 0 ]'
says 'Which file?\n'
for q in '"Which file?" — Your choice.' '"Which file?" — run ended early' '"Which file?" — ""' '"Which file?" — "a'; do log "$q"; t "refused: no complete entry: $q" '[ $rc = 1 ] && grep -q "is no complete entry" <<<"$o"'; done
for q in '"Which file?" — run ended (Answers: none).' '"Which file?" — run ended; nothing was sent' '"Which name?" — "Yes." (outside_script; confirmed); "Which file?" — run ended'; do log "$q"; t "accepted: a remark after the entry: $q" '[ $rc = 0 ]'; done
says 'Done.\n'
log 'the run asked something'; t "refused: no entry at all" '[ $rc = 1 ] && grep -q "is no complete entry" <<<"$o"'
log 'no question; I played it myself'; t "accepted: no question, with a remark" '[ $rc = 0 ]'
log '"Which file?" — "a.txt"'; t "accepted: a reply in a session that was not kept" '[ $rc = 0 ]'
log '"Which file?" — "a.txt"' one-session; t "refused: an invented question with a reply, in one session" '[ $rc = 1 ] && grep -q "did not ask \"Which file?\"" <<<"$o"'
printf 'made by: a session that exec started\nsessions: 1\n' > "$D/made-by.txt"
log '"Which file?" — "a.txt"'; t "refused: the same from the kept evidence of one session" '[ $rc = 1 ] && grep -q "did not ask" <<<"$o"'
says 'Which file? I took a.\n\nDone.\n'; log '"Which file?" — "a.txt"'; t "refused: a reply to a real question of one session" '[ $rc = 1 ] && grep -q "one session" <<<"$o"'
sed -i 's/^sessions: 1/sessions: 2/' "$D/made-by.txt"; log '"Which file?" — "a.txt"'; t "accepted: the same after a second session" '[ $rc = 0 ]'; rm "$D/made-by.txt"
for k in 1 2; do a3="$(new_run case-1 with)"; for i in $(seq $k); do session "$a3" "Answer $k-$i.\n"; done; echo unchanged > "$a3/check.txt"
  bash "$S" keep "$a3" skills/demo case-1-with "2026-01-0$k" >/dev/null; t "keep records the number of sessions: $k" 'grep -qx "sessions: $k" "evals/runs/meta/demo/2026-01-0$k/case-1-with/made-by.txt" && head -n 1 "evals/runs/meta/demo/2026-01-0$k/case-1-with/made-by.txt" | grep -qx "made by: a session that exec started"'; done
says 'Done.\n'; printf 'user\nDo it.\ncodex\nShall I read it?\nexec\ncat README.md in /w\n succeeded in 0ms:\nWhich colour do you like?\ncodex\nDone.\ntokens used\n12\n' > "$D/stderr.txt"
log '"Which colour do you like?" — run ended'; t "refused: a question that only a command printed" '[ $rc = 1 ] && grep -q "output of a command is not its own words" <<<"$o"'
log '"Shall I read it?" — run ended'; t "accepted: a question of the agent in the same trace" '[ $rc = 0 ]'
says 'Use A | B?\n'
for q in '"Use A \| B?" — run ended' '"Use A | B?" — run ended'; do log "$q"; t "accepted: a pipe, escaped for a table or not: $q" '[ $rc = 0 ]'; done
rm "$a1/output.md" && ln -s "$tmp/w/skills/demo/SKILL.md" "$a1/output.md"; t "a linked answer is not read" 'bash "$scripts/report-evidence.sh" --question "$a1" "\"Your choice.\" — run ended"'
P="$P0"; rm "$P2"

# plan-check, diagnostics and verdict read what tick wrote
bash "$S" plan skills/demo > "$P"; sed -i '/case-[2-5]/d' "$P"
printf 'Here is the FAQ entry you gave me:\n\nIs it safe? It is.\n' > "$w1/output.md"
tick case-1-with pass "$w1" "no question"; t "a question mark in the last paragraph asks for a reason" '[ $rc = 1 ]'
tick case-1-with pass "$w1" "no question: it quotes the entry"; t "a stated reason is accepted" '[ $rc = 0 ]'
o1="$(new_run case-1)"; echo hi > "$o1/output.md"; tick case-1-without fail "$o1" "no question"
t "plan-check, diagnostics and verdict.sh accept the ticked plan" 'bash "$S" plan-check "$P" | grep -q "^plan: complete" && [ "$(bash "$S" diagnostics "$P" | grep -c "| none | <none or")" = 2 ] && [ "$(bash "$scripts/verdict.sh" full "$P")" = PASS ]'

# What counts as an answer that ends with a question
asks() { mkdir -p "$tmp/q"; printf "$1" > "$tmp/q/output.md"; ! bash "$scripts/report-evidence.sh" --question "$tmp/q" "no question" >/dev/null; }
t "asks: a last line, a list after it, a list of questions, bold text" 'asks "Done.\n\nWhich one?\n" && asks "Which one?\n\n- a\n- b\n" && asks "Tell me:\n\n1. Which name?\n2. Which place?\n" && asks "**Shall I go on?**\n"'
t "asks nothing: earlier questions, code, URLs, an empty answer" '! asks "Why? Because.\n\nDone.\n" && ! asks "\`\`\`\nReady?\n\`\`\`\n" && ! asks "Use \`a?\` here.\n" && ! asks "See https://x.y/z?q=1 now.\n" && ! asks ""'
t "--question: usage" '[ "$(bash "$scripts/report-evidence.sh" --question a >/dev/null 2>&1; echo $?)" = 64 ] && [ "$(bash "$scripts/report-evidence.sh" --question "$tmp/q" "no question" other >/dev/null 2>&1; echo $?)" = 64 ]'

# A plain copy has no git
plain() { o="$(bash "$S" run skills/demo "$1" plain with 2>&1)"; }
t "plain: refused when a criterion runs git, and leaves no folder" 'n="$(ls -A "$TMPDIR" | wc -l)"; ! plain case-2 && grep -q "no git" <<<"$o" && [ "$(ls -A "$TMPDIR" | wc -l)" = "$n" ]'
t "plain: refused when the initial state is a git repository" '! plain case-3'
t "plain: allowed when the initial state is a folder without git" 'plain case-4 && grep -q "^run dir:" <<<"$o"'
t "plain: allowed when nothing names git" 'plain case-1 && plain case-5 && plain case-77'

echo "tick tests: $pass passed, $fail failed"; [ "$fail" -eq 0 ]
