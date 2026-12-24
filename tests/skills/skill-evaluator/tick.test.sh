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
t "--question: usage" '[ "$(bash "$scripts/report-evidence.sh" --question a >/dev/null 2>&1; echo $?)" = 64 ]'

# A plain copy has no git
plain() { o="$(bash "$S" run skills/demo "$1" plain with 2>&1)"; }
t "plain: refused when a criterion runs git, and leaves no folder" 'n="$(ls -A "$TMPDIR" | wc -l)"; ! plain case-2 && grep -q "no git" <<<"$o" && [ "$(ls -A "$TMPDIR" | wc -l)" = "$n" ]'
t "plain: refused when the initial state is a git repository" '! plain case-3'
t "plain: allowed when the initial state is a folder without git" 'plain case-4 && grep -q "^run dir:" <<<"$o"'
t "plain: allowed when nothing names git" 'plain case-1 && plain case-5 && plain case-77'

echo "tick tests: $pass passed, $fail failed"; [ "$fail" -eq 0 ]
