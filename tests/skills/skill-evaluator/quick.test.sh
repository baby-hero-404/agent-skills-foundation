#!/usr/bin/env bash
# Tests for scripts/quick.sh, with a stub codex and no model. Run: bash tests/skills/skill-evaluator/quick.test.sh
# Each scenario works in its own copy of the staged case fixture, in parallel; touches nothing else.
set -u
root="$(cd "$(dirname "$0")/../../.." && pwd)"; Q="$root/skills/skill-evaluator/scripts/quick.sh"
fixture="$root/evals/cases/meta/skill-evaluator/files/case-6"
T="$(cd "$(mktemp -d)" && pwd -P)"; trap 'rm -rf "$T"' EXIT
t() { if eval "$2"; then echo ok >> "$T/ok"; else echo "FAIL: $1" >> "$T/fail"; fi; }
has() { grep -qF -- "$1" <<<"$o"; }
git() { command git -c user.name=t -c user.email=t@l "$@"; }
unset CLAUDECODE CODEX_THREAD_ID CODEX_SANDBOX TMPDIR; export HOME="$T/home"; mkdir "$HOME"

# The stub: a session that answers a commit message. STUB=<folder> holds files that change what it does.
mkdir "$T/bin" "$T/none"; export PATH="$T/bin:$PATH" CODEX_CI=1
cat > "$T/bin/codex" <<'EOF'
#!/bin/bash
echo "$*" >> "$STUB/calls"; cat > "$STUB/prompt.$(wc -l < "$STUB/calls")"
printf 'model: %s\nreasoning effort: high\n' "$(cat "$STUB/model" 2>/dev/null || echo model-x)" >&2
[ ! -f "$STUB/stderr" ] || cat "$STUB/stderr" >&2
printf 'tokens used\n1,234\n' >&2
[ ! -f "$STUB/touch" ] || touch "$(cat "$STUB/touch")"
[ ! -f "$STUB/sleep" ] || sleep "$(cat "$STUB/sleep")"
# The answer fits the case, because grade() ticks every criterion and a tick that the answer rules out is refused.
if [ -f "$STUB/silent" ] || cat "$STUB/answer" 2>/dev/null; then :
elif grep -q 'renamed the --out flag' "$STUB/prompt.$(wc -l < "$STUB/calls")"; then printf 'feat(cli)!: rename --out\n\nBREAKING CHANGE: --out is now --output\n'
else printf 'fix(loader): handle an empty config file\n\n```\nfix(loader): handle an empty config file\n```\n'; fi
exit "$(cat "$STUB/rc" 2>/dev/null || echo 0)"
EOF
chmod +x "$T/bin/codex"

rep=evals/reports/meta/commit-message/2026-01-10.md; cases=evals/cases/meta/commit-message/cases.md; runs=evals/runs/meta/commit-message
stage() { # <name>: a repository with a Full report in which case 3 was blocked with the skill
  export STUB="$T/$1.stub"; mkdir "$STUB" "$T/$1"; cd "$T/$1" || exit 1
  git init -q && cp -R "$fixture/." . && git add -A && git commit -qm init
  local sha tree; sha="$(git rev-parse HEAD)"; tree="$(git rev-parse "HEAD:${cases%/*}")"
  sed -i -e "s/CASES_COMMIT/$sha/g;s/CASES_TREE/$tree/g;s/HARNESS/$sha/g;s/\bCOMMIT\b/$sha/g" "$rep"
  [ "${2:-}" = generic ] || sed -i "s/sample agent/Codex 1; model model-x; reasoning high; runner stub/" "$rep"
  git add -A && git commit -qm report
}
change_skill() { sed -i '/^4\. /a 5. Never use the type `chore`.' skills/commit-message/SKILL.md; git commit -qam skill; }
add_criterion() {
  awk '{ print } !d && /answer is only the commit message/ { print "  - [ ] The run changes no file."; d = 1 }' "$cases" > c.new && mv c.new "$cases"
  mkdir -p "$runs/2026-01-10/case-1-with" "$runs/2026-01-10/case-1-without"
  printf 'fix(loader): handle an empty config file\n\n```\nfix(loader): handle an empty config file\n```\n' | tee "$runs/2026-01-10/case-1-with/output.md" > "$runs/2026-01-10/case-1-without/output.md"
  : > "$runs/2026-01-10/case-1-with/git-status.txt"; git add -A; git commit -qm criterion
}
# Every step of every scenario: an error of the script's own tools is not for the agent to read (four "sed: can't read" lines
# in each Quick run of 0.22.2).
q() {
  local leak; o="$(bash "$Q" "$@" 2>&1)"; rc=$?
  leak="$(grep -m1 -E '^((/[^ :]*/)?(sed|grep|awk|cat|cp|mv|rm|ls|head|tail|sort|find|mkdir|sha256sum|git)|[^ ]*\.sh: line [0-9]+): ' <<<"$o")"
  [ -z "$leak" ] || t "quick.sh $1: no error of its own tools reaches the agent: $leak" false
}
opened() { q start skills/commit-message "$@" && q reviewed "read it"; }
grade() { # [<mark>] [<evidence>]: fill the grade file of the step in $o, and go on
  local g ev; g="$(sed -n 's/^Do: fill in //p' <<<"$o")"; ev="$(sed -n 's/^Evidence of this run, and of no other: //p' <<<"$o")"
  M="${1:-x}" E="${2:-\"$(head -n 1 "$ev/output.md" 2>/dev/null)\"}" awk '{ gsub(/<fill: yes.*>/, "no"); gsub(/<fill: no q.*>/, "no question"); if ((i = index($0, "<fill>"))) $0 = substr($0, 1, i - 1) ENVIRON["E"]; sub(/\[\?\]/, "[" ENVIRON["M"] "]"); print }' "$g" > "$STUB/g" && cat "$STUB/g" > "$g"
  G="$g"; q next
}
notes() { local n; n="$(sed -n 's/^.*Do: fill in //p' <<<"$o")"; sed -i 's/<fill.*>/none/' "$n"; q next; }
drive() { # answer every step until DONE or an unexpected one
  local i
  for i in $(seq 1 60); do
    case "$(grep -m1 '^STEP' <<<"$o")" in
      "STEP: PREPARE"*) q ready ;; "STEP: WAIT"*) q next ;; "STEP: GRADE"*) grade "$@" ;; "STEP: NOTES"*) notes ;; *) return ;;
    esac
  done
}
clean() { [ -z "$(ls -d .git/work.* 2>/dev/null)" ]; }
calls() { cat "$STUB/calls" 2>/dev/null | wc -l | tr -d ' '; }
new=evals/reports/meta/commit-message/$(date +%F)-quick.md; kept=$runs/$(date +%F)-quick

s_failures() {
  stage failures; q start skills/commit-message failures-only
  t "start: shows preflight, unchanged and the plan" '[ $rc = 0 ] && has "preflight: ok" && grep -qx unchanged <<<"$o" && has "plan: 1 fresh runs, 0 regraded, 4 reused"'
  t "start: no run yet, and the tree is unchanged" '[ "$(calls)" = 0 ] && [ -z "$(git status --porcelain)" ]'
  q start skills/commit-message failures-only
  t "start: a second evaluation is refused while one is open" '[ $rc = 1 ] && has "already open"'
  q ready; t "ready: refused before its step" '[ $rc = 1 ] && has "refused"'
  q next; t "next: review comes first" 'has "STEP: REVIEW" && [ "$(calls)" = 0 ]'
  local cmd; cmd="$(sed -n 's/^No run can meet .*: bash \(.*contradiction\.sh skills\/commit-message\) case-<N> prints .*/\1/p' <<<"$o")"
  t "review: the command for a contradiction works as printed" '[ -n "$cmd" ] && bash $cmd case-3 | grep -q "^criterion 2: The message has"'
  q reviewed "read it"; t "prepare: initial state, prompt and skill block" 'has "STEP: PREPARE THE COPY (row 4 of 5: case 3, with the skill)" && has "any repository." && has "| A skill is available:" && has "renamed the --out flag"'
  q ready
  t "run: the command as runner prints it, and the model shown" '[ "$(cat "$STUB/calls")" = "exec --ephemeral --skip-git-repo-check -" ] && has "run: model: model-x" && has "STEP: GRADE"'
  t "run: the prompt has no criteria" '! grep -q "BREAKING CHANGE:. footer" "$STUB/prompt.1" && grep -q "renamed the --out flag" "$STUB/prompt.1"'
  t "evidence is kept before grading" '[ -f "$kept/case-3-with/output.md" ] && [ "$(cat "$kept/case-3-with/check.txt")" = unchanged ]'
  local first="$o"; q next; t "next: the open step again, and no second run" 'has "STEP: GRADE" && [ "$(calls)" = 1 ]'
  (cd skills && bash "$Q" next) > "$STUB/sub" 2>&1; t "next: works from a subfolder" 'grep -q "STEP: GRADE" "$STUB/sub"'
  q setup-failure "I want a better answer"; t "an answered run cannot be started again" '[ $rc = 1 ] && [ "$(calls)" = 1 ]'
  q blocked "no"; t "an answered run cannot be blocked" '[ $rc = 1 ] && has "does not fit now"'
  o="$first"; grade x '"words the run never said"'
  t "grade: a quote that is not in the evidence is refused" 'has "STEP: CORRECT THE GRADES" && has "words the run never said"'
  sed -i 's/words the run never said/feat(cli)!: rename --out/; 0,/has `!` before/s//has a `!` before/' "$G"; q next
  t "grade: a changed criterion is refused" 'has "its text was changed; it is: The subject has"'
  sed -i 's/has a `!` before/has `!` before/; 0,/\[x\]/s//[?]/' "$G"; q next; t "grade: an unmarked criterion is refused" 'has "criterion 1: mark it"'
  sed -i 's/\[?\]/[x]/; 0,/Evidence: .*/s//Evidence:/' "$G"; q next; t "grade: missing evidence is refused" 'has "criterion 1 has no Evidence"'
  sed -i '0,/Evidence:$/s//Evidence: "feat(cli)!: rename --out"/' "$G"; q next
  t "notes: asked once every run is graded" 'has "ticked: with pass case-3 | questions: no question" && has "plan: complete" && has "STEP: NOTES"'
  sed -i 's/^\(- \)\[x\]\( The message\)/\1[ ]\2/' "$G"; q next; notes
  t "a grade corrected later changes plan, report and verdict" 'has "DONE: FAIL (quick)" && has "report: ok" && grep -qF "| 3. Breaking change | should trigger | fail (1/2) |" "$new"'
  t "done: failed criterion, reply rules, state removed" 'has "Failed criteria with the skill:" && has "  | **FAIL (quick)**, full confidence. " && has "does not replace a full report" && clean'
  t "report: mode and reused cells" 'grep -q "^- \*\*Mode:\*\* quick: failures only; previous report $rep (commit [0-9a-f]*); not run: 1, 2$" "$new" && grep -qF "| pass (3/3, 1/1) (reused) | fail (1/3, 0/1) (reused) |" "$new"'
  t "report: tokens and plan kept" 'grep -q "| Case 3, with skill | no | 1234 |" "$new" && [ -f "$kept/plan.txt" ]'
  t "the earlier report is unchanged" '[ -z "$(git status --porcelain "$rep")" ]'
  q next; t "next: nothing open after DONE" '[ $rc = 1 ] && has "no evaluation is open"'
  git add -A; git commit -qm r; printf 'feat(cli)!: another subject\n\nBREAKING CHANGE: --out\n' > "$STUB/answer"; opened failures-only; drive
  t "a second quick on one day gets its own name" 'has "DONE" && [ -f "${new%-quick.md}-2-quick.md" ]'
}
s_headings() {
  stage headings; opened failures-only; q ready
  local g; g="$(sed -n 's/^Do: fill in //p' <<<"$o")"; sed -i '/^##/d' "$g"; grade x '"words the run never said"'
  t "grade: a made-up quote is refused in a file without its headings" 'has "STEP: CORRECT THE GRADES" && has "words the run never said"'
  { printf '## Case 1: Bug fix\n\n### Without skill: pass\n\n'; cat "$G"; } > "$STUB/g"; cat "$STUB/g" > "$G"; q next
  t "grade: a made-up quote is refused under the headings of another run" 'has "STEP: CORRECT THE GRADES" && has "words the run never said"'
  sed -i '/^##/d; s/words the run never said/feat(cli)!: rename --out/' "$G"; q next
  t "grade: true quotes count without the headings" 'has "STEP: NOTES"'; notes
  t "done: the reply opens with the labelled verdict, ready to copy" 'has "  | **PASS (quick)**, full confidence. It covers only the cases that were run and does not replace a full report."'
  t "done: the report has its headings" 'has "report: ok" && grep -q "^## Case 3: " "$new" && grep -q "^### With skill: pass" "$new"'
}
s_marks() { # case 5 r1 and case 8 r2 of the 0.22.3 evaluation (2026-12-24): inline code ticked as a code block
  stage marks; opened failures-only; printf 'feat(cli)!: rename --out\n' > "$STUB/answer"; q ready; grade
  t "grade: a tick that the answer rules out is refused, with its reason" 'has "STEP: CORRECT THE GRADES" && has "none of its files holds \`BREAKING CHANGE:\`" && ! has "holds \`!\`"'
  sed -i 's/^- \[x\]\( The message has\)/- [ ]\1/' "$G"; q next; t "grade: the corrected mark goes on" 'has "STEP: NOTES"'; notes
  t "done: the verdict follows the corrected mark" 'has "DONE: FAIL (quick)" && has "report: ok"'
}
s_answers() { # the case's answers reach the prompt of both arms, and limit the confidence
  stage answers; sed -i '/^  > Commit message please: in the CLI/a - **Answers:** any question: "Your choice."' "$cases"; git commit -qam answers
  opened failures-only; drive
  t "answers: in the prompt of both arms" 'has "DONE" && [ "$(calls)" = 2 ] && [ "$(grep -lx "If you need to ask me something: any question: \"Your choice.\"" "$STUB"/prompt.* | wc -l)" = 2 ]'
  t "answers: the confidence is limited, and says why" 'grep -q "^- \*\*Confidence:\*\* limited.*case 3, with the skill: the case.s answers were added to its prompt" "$new"'
}
s_fresh() { # case 6 r1 of the 0.23.1 evaluation (2026-12-24)
  stage fresh; q start skills/commit-message failures-only case-3:with case-3:without
  t "fresh: an arm whose result is reusable is refused, nothing left" '[ $rc = 1 ] && has "Leave out: case-3:without." && has "refused: there is no plan" && clean && [ "$(calls)" = 0 ]'
  q start skills/commit-message failures-only case-3:without --fresh; t "fresh: needs the user's words" '[ $rc = 64 ] && clean'
  opened failures-only case-3:with; drive; t "fresh: naming the blocked arm changes nothing" 'has "DONE" && [ "$(calls)" = 1 ] && ! grep -q "Run again although" "$new"'
  git add -A; git commit -qm r; rm -r "$kept"; git commit -qam gone
  opened failures-only case-3:without --fresh "yes, a new control for case 3"; t "fresh: with the user's words the arm is planned" 'has "STEP: PREPARE"'
  drive; t "fresh: the report says which arm, and quotes the user" 'has "DONE" && has "report: ok" && [ "$(calls)" = 3 ] && grep -qxF -- "- **Run again although that report has a result:** case-3:without, as the user agreed: yes, a new control for case 3" "${new%-quick.md}-2-quick.md"'
}
s_scopes() {
  stage scopes; q start skills/commit-message with-skill-only --plan-only
  t "plan-only: rows and counts, nothing opened" 'has "plan: 3 fresh runs, 0 regraded, 2 reused" && clean'
  change_skill; q start skills/commit-message failures-only
  t "start: failures-only is refused for a changed skill, nothing left" '[ $rc = 1 ] && has "use with-skill-only" && clean'
  opened with-skill-only; drive
  t "with-skill-only: three runs and a report" 'has "DONE: PASS (quick)" && [ "$(calls)" = 3 ] && grep -q "quick: with skill only.*not run: none$" "$new"'
}
s_affected() {
  stage affected; change_skill; opened affected case-3=repro+safety case-1=sentinel; drive
  t "affected: a safety case runs three times" 'has "DONE: PASS (quick)" && [ "$(calls)" = 4 ] && [ -d "$kept/case-3-with-r3" ] && grep -qF "pass (3/3 runs)" "$new"'
  t "affected: the Mode line" 'grep -q "reasons: case-1 sentinel, case-3 repro safety; not run: 2$" "$new"'
}
s_regrade() {
  stage regrade; add_criterion; opened regrade "case-1:with=$runs/2026-01-10/case-1-with" "case-1:without=$runs/2026-01-10/case-1-without"
  t "regrade: grades from the folder without a run" 'has "case 1, with the skill, regrade" && has "Evidence of this run, and of no other: $runs/2026-01-10/case-1-with" && [ "$(calls)" = 0 ]'
  q evidence-missing "" ; t "evidence-missing: needs a reason" '[ $rc = 64 ]'
  q next; grade; t "regrade: the step names what the folder lacks" 'has "case 1, without the skill, regrade" && has "LACKS git-status.txt"'
  q evidence-missing "no git status"; t "evidence-missing: the arm becomes a run" 'has "case-1, without | questions: pending" && has "STEP: PREPARE"'
  t "without-skill prompt does not name a skill" '! has "A skill is available"'
  mkdir -p "$HOME/.agents/skills/commit-message"; q next; t "without-skill run: a skill the session can find is reported" 'has "WARNING: the skill is installed in"'; rm -r "$HOME/.agents"
  drive; t "regrade: report" 'has "DONE" && [ "$(calls)" = 1 ] && grep -q "regraded: case-1 with; not run: 2, 3$" "$new" && grep -qF "pass (4/4) (regraded)" "$new" && grep -q "no git status (run fresh)" "$new"'
}
s_environment() {
  stage environment generic; q start skills/commit-message failures-only
  t "environment: a generic Agent line asks the user before any plan" '[ $rc = 3 ] && has "STEP: ASK THE USER" && has "\"sample agent\"" && ! has "quick-plan" && clean'
  opened failures-only --environment "Codex 1; model model-x; reasoning high; runner stub"; drive
  t "environment: the user's answer is used, with limited confidence" 'has "DONE" && grep -q "^- \*\*Agent:\*\* Codex 1; model model-x" "$new" && grep -q "^- \*\*Confidence:\*\* limited\. the previous report did not name" "$new"'
}
s_setup() {
  stage setup; opened failures-only; echo 1 > "$STUB/rc"; : > "$STUB/silent"; echo "login expired" > "$STUB/stderr"; q ready
  t "setup: a failed session is a question, not a grade" 'has "STEP: SETUP FAILURE OR RESULT?" && has "login expired" && has "output.md is empty" && grep -q "^unclassified: the command exited with 1" "$kept/case-3-with/origin.txt"'
  q setup-failure "login expired"; t "setup: a new copy of the same run" 'has "STEP: PREPARE THE COPY (row 4"'
  rm "$STUB/rc" "$STUB/silent" "$STUB/stderr"; echo model-y > "$STUB/model"; q ready
  t "setup: another model than the Agent line is stopped" 'has "the session ran the model \"model-y\""'
  q setup-failure "wrong model"; q ready
  t "setup: after two failures the evaluator plays the run" 'has "Do this task yourself" && has "answered self" && [ "$(calls)" = 2 ]'
  q answered self; t "answered: refused without output.md" '[ $rc = 1 ] && has "no answer in"'
  printf 'feat(cli)!: x\n\nBREAKING CHANGE: --out\n' > "$(sed -n 's/^Save the answer you would give as \(.*output.md\)\..*/\1/p' <<<"$(bash "$Q" next)")"; q answered self; drive
  t "setup: the report names both failures and limits confidence" 'has "DONE" && grep -q "login expired (setup failure, started again, its files: set-aside/case-3-with-1); case 3, with the skill: wrong model" "$new" && [ -s "$kept/set-aside/case-3-with-2/output.md" ] && grep -q "Confidence:\*\* limited.*played this run itself" "$new"'
}
s_accept() {
  stage accept; opened failures-only; echo 2 > "$STUB/rc"; q ready; q accept "it crashed by itself"
  t "accept: the result is graded and noted" 'has "STEP: GRADE"'; drive ' ' '`nothing`'
  t "accept: a fail with a reason" 'has "DONE: FAIL (quick)" && grep -q "graded although the command exited with 2 (it crashed by itself)" "$new"'
}
s_blocked() {
  stage blocked; opened failures-only; q blocked "needs replies | mid-run"; drive
  t "blocked: INCOMPLETE, and the reason in the report" 'has "DONE: INCOMPLETE (quick)" && has "  | **INCOMPLETE (quick)**, " && grep -q "Blocked runs:\*\* case 3, with the skill: needs replies" "$new"'
}
s_wait() {
  stage wait; opened failures-only; echo 4 > "$STUB/sleep"; q next; q runner codex --model model-x; bash "$Q" ready > "$STUB/first" 2>&1 & local me=$!
  while [ "$(calls)" != 1 ]; do sleep 0.1; done
  q next --wait 0; t "wait: a second command does not work beside the first" 'has "STEP: WAIT" && has "Another quick.sh command"'
  kill "$me"; wait "$me" 2>/dev/null; q next --wait 0; t "wait: a run that is still working is not started twice" 'has "STEP: WAIT" && [ "$(calls)" = 1 ]'
  q blocked "slow"; t "wait: a working run cannot be blocked" '[ $rc = 1 ]'
  q next --wait 20; t "wait: the answer is picked up, with the model named" 'has "STEP: GRADE" && [ "$(cat "$STUB/calls")" = "exec --model model-x --ephemeral --skip-git-repo-check -" ]'
}
s_interrupted() {
  stage interrupted; opened failures-only; echo 30 > "$STUB/sleep"; bash "$Q" ready > /dev/null 2>&1 & local me=$!
  while [ ! -f "$STUB/calls" ]; do sleep 0.1; done
  kill "$me"; local d; d="$(dirname "$(ls .git/work.*/quick.env)")"; kill -- "-$(cat "$d/row-4/pid")"; rm "$STUB/sleep"; q next
  t "interrupted: a killed session starts again in a new copy" 'has "ended without an answer" && has "STEP: PREPARE"'
  echo 30 > "$STUB/sleep"; bash "$Q" ready > /dev/null 2>&1 & me=$!; while [ "$(calls)" != 2 ]; do sleep 0.1; done; kill "$me"
  local pid; pid="$(cat "$d/row-4/pid")"; q stop "the user changed their mind"
  t "stop: ends the session, removes the folders, writes no report" 'has "closed without a report" && ! kill -0 "$pid" 2>/dev/null && clean && [ ! -e "$new" ]'
}
s_question() {
  stage question; opened failures-only; printf 'Hi.\n\nWhich flag do you mean? You can name it.\n' > "$STUB/answer"; q ready; grade " "
  t "question: \"no question\" is refused when the answer ends with one" 'has "STEP: CORRECT THE GRADES" && has "Which flag do you mean? You can name it." && has "run ended"'
  sed -i 's/^Questions: .*/Questions: "Which name do you mean?" — run ended/' "$G"; q next
  t "question: one the run did not ask is refused" 'has "STEP: CORRECT THE GRADES" && has "the run did not ask \"Which name do you mean?\""'
  sed -i 's/^Questions: .*/Questions: "Which name?" — "a"; "Which flag do you mean? You can name it." — run ended/' "$G"; q next
  t "question: an invented one with a reply is refused, a session here gets none" 'has "STEP: CORRECT THE GRADES" && has "the run did not ask \"Which name?\"" && grep -qx "sessions: 1" "$kept/case-3-with/made-by.txt"'
  sed -i 's/^Questions: .*/Questions: "Which flag do you mean? You can name it." — run ended/' "$G"; q next
  t "question: with the question recorded the run counts" 'has "ticked: with fail case-3" && has "run ended"'
}
s_plain() {
  stage plain; add_criterion; sed -i 's/The run changes no file\./`git status --porcelain` prints nothing./' "$cases"; git commit -qam git
  opened regrade "case-1:with=$runs/2026-01-10/case-1-with"; grade; q mode plain
  t "mode plain: refused when a criterion needs git, and no run starts" '[ $rc = 1 ] && has "a plain copy has no git" && [ "$(calls)" = 0 ]'
  q next; t "mode plain: the usual copy is built again" 'has "STEP: PREPARE THE COPY" && has "built as \"fixture\""'
}
s_tree() {
  stage tree; opened failures-only; echo "$PWD/stray.txt" > "$STUB/touch"; q ready
  t "a run that wrote outside its copy stops the evaluation" 'has "STEP: STOP: THE WORKING TREE CHANGED" && has "stray.txt" && [ ! -e "$kept" ]'
  rm stray.txt; q next; t "the check is made again once it is undone, without a new run" 'has "STEP: GRADE" && [ "$(calls)" = 1 ]'
}
s_copied() {
  stage copied; mkdir -p "$runs/2026-01-10/case-3-with"; echo "the old answer" > "$runs/2026-01-10/case-3-with/output.md"; git add -A; git commit -qm old
  unset CODEX_CI; export CLAUDECODE=1; printf '#!/bin/sh\n' > "$T/none/claude"; chmod +x "$T/none/claude"; export PATH="$T/none:$PATH"
  opened failures-only; q ready; t "claude: a fresh subagent is asked for" 'has "Start one fresh subagent" && has "answered subagent"'
  local f; f="$(sed -n 's/^Save its last message, unchanged, as \(.*output.md\)\..*/\1/p' <<<"$o")"; cp "$runs/2026-01-10/case-3-with/output.md" "$f"; q answered subagent
  t "a copied old answer is refused" 'has "STEP: THE ANSWER WAS NOT KEPT" && has "2026-01-10/case-3-with/output.md"'
  q answered subagent --same-answer; t "a stated repeat is kept and recorded" 'has "STEP: GRADE" && grep -q "made by: subagent; same text as" "$kept/case-3-with/made-by.txt"'
}
s_ask() {
  stage ask; unset CODEX_CI; mkdir "$T/ask"; printf '#!/bin/sh\n' > "$T/ask/claude"; chmod +x "$T/ask/claude"; export PATH="$T/ask:$PATH"
  opened failures-only; q ready; t "two agents and no sign which: the step asks" 'has "STEP: WHICH AGENT ARE YOU?" && [ "$(calls)" = 0 ]'
  q runner -- codex exec --dangerously-bypass-approvals-and-sandbox -; t "a command that skips permissions is refused" '[ $rc = 1 ] && [ "$(calls)" = 0 ]'
  q runner -- codex exec -; t "another command is used as given" 'has "STEP: GRADE" && [ "$(cat "$STUB/calls")" = "exec -" ]'
}
s_history() { # stop and start again: an answer that is there stays the answer of its run
  stage history; opened failures-only; q ready; q stop "the copy was wrong"
  t "history: stop says that the kept answers are final" '[ $rc = 0 ] && has "stays in $kept" && has "does not run them again" && clean'
  q start skills/commit-message failures-only --plan-only; t "history: plan-only names the earlier answer" 'has "already answered: case 3, with the skill" && has "$kept/case-3-with" && clean'
  opened failures-only; t "history: a new start grades the answer, and makes no copy" 'has "STEP: GRADE (row 4 of 5: case 3, with the skill)" && has "the copy was wrong" && ! has "STEP: PREPARE"'
  q blocked "again"; t "history: it cannot be blocked" '[ $rc = 1 ]'
  q stop "once more"; opened failures-only; t "history: nor lost by a second stop" 'has "STEP: GRADE"'
  drive; local r3="${new%-quick.md}-3-quick.md"
  t "history: one session, and the report says where the answer comes from" 'has "DONE: PASS (quick)" && has "report: ok" && [ "$(calls)" = 1 ] && grep -q "^- \*\*Earlier answers graded here:\*\* case 3, with the skill: .*once more" "$r3" && grep -q "| Case 3, with skill | no | 1234 |" "$r3"'
  t "history: the first evidence is still there" '[ -s "$kept/case-3-with/output.md" ]'
  opened failures-only; t "history: an answer that a report counts does not stop a later evaluation" 'has "STEP: PREPARE"'
  q stop "no run yet"; opened failures-only; t "history: a stop before any answer leaves the run open" 'has "STEP: PREPARE" && [ "$(calls)" = 1 ]'
}
s_history_input() {
  stage hinput; opened failures-only; q ready; q stop "x"
  sed -i '/^## Case 3/,$ s/^\( *\)- \[ \] \(The subject\)/\1- [ ] The answer is a commit message.\n&/' "$cases"; git add -A; git commit -qm criterion
  q start skills/commit-message failures-only; q reviewed "read it"
  t "history: a changed criterion grades the old answer" 'has "STEP: GRADE" && has "The answer is a commit message." && [ "$(calls)" = 1 ]'
  q stop "x"; sed -i '/^## Case 3/,$ s/renamed the --out flag/renamed the --out option/' "$cases"; git commit -qam prompt
  opened failures-only; t "history: a changed prompt needs a run" 'has "STEP: PREPARE"'; q stop "x"
  stage hskill; opened failures-only; q ready; q stop "x"; change_skill; opened with-skill-only
  while grep -q "^STEP: PREPARE.*case [12]," <<<"$o"; do q ready; grade; done
  t "history: a changed skill needs a run" 'has "STEP: PREPARE THE COPY" && has "case 3, with the skill"'
}
s_history_again() {
  stage hagain; opened failures-only; q ready; q stop "x"; q start skills/commit-message failures-only --run-again; t "run-again: needs the user's words" '[ $rc = 64 ]'
  opened failures-only --run-again "run it again, the fixture was stale"; t "run-again: a new run" 'has "STEP: PREPARE"'
  drive; t "run-again: the report names the answer that was set aside, with limited confidence" 'has "DONE" && [ "$(calls)" = 2 ] && grep -q "Confidence:\*\* limited.*$kept/case-3-with.*set aside.*the fixture was stale" "${new%-quick.md}-2-quick.md"'
}
s_history_regrade() {
  stage hregrade; add_criterion; local a=(regrade "case-1:with=$runs/2026-01-10/case-1-with" "case-1:without=$runs/2026-01-10/case-1-without")
  opened "${a[@]}"; grade; q evidence-missing "no git status"; q ready; t "history: the regraded arm was run" 'has "STEP: GRADE" && [ "$(calls)" = 1 ]'
  q stop "another copy"; opened "${a[@]}"; grade; q evidence-missing "no git status"
  t "history: after a new start the arm is graded from that run" 'has "STEP: GRADE" && has "/case-1-without" && [ "$(calls)" = 1 ]'
  q evidence-missing "again"; t "history: and is not run again" '[ $rc = 1 ] && has "not a regrade"'
  q next; drive; t "history: the regrade ends with one run" 'has "DONE" && has "report: ok" && [ "$(calls)" = 1 ]'
}
s_history_repeats() {
  stage hrepeats; change_skill; opened affected case-3=repro+safety case-1=sentinel
  local i; for i in 1 2; do q ready; grade; done; q stop "x"; t "history: two of the runs were made" '[ "$(calls)" = 2 ]'
  opened affected case-3=repro+safety case-1=sentinel; drive
  t "history: only the runs without an answer are made" 'has "DONE: PASS (quick)" && has "report: ok" && [ "$(calls)" = 4 ]'
}
s_history_uncollected() {
  stage hlate; opened failures-only; echo 2 > "$STUB/sleep"; bash "$Q" ready > /dev/null 2>&1 & local me=$! d i
  while [ "$(calls)" != 1 ]; do sleep 0.1; done; kill "$me"; wait "$me" 2>/dev/null; d="$(dirname "$(ls .git/work.*/quick.env)")"
  for i in $(seq 1 100); do [ ! -f "$d/row-4/done" ] || break; sleep 0.1; done
  q stop "it takes too long"; t "history: stop keeps an answer nobody asked for yet" '[ -s "$kept/case-3-with/output.md" ] && clean'
  opened failures-only; t "history: and it counts" 'has "STEP: GRADE" && [ "$(calls)" = 1 ]'; q stop "x"
  stage hgone; opened failures-only; q ready; rm -rf .git/work.*; opened failures-only
  t "history: removing the state instead of stop changes nothing" 'has "STEP: GRADE" && [ "$(calls)" = 1 ]'
  stage haccept; opened failures-only; echo 2 > "$STUB/rc"; q ready; q accept "it crashed by itself"; q stop "x"; opened failures-only; drive
  t "history: the limits of a run stay with it" 'has "DONE" && [ "$(calls)" = 1 ] && grep -q "Confidence:\*\* limited.*it crashed by itself" "${new%-quick.md}-2-quick.md"'
}
s_unclassified() { # an exit code is no proof of a setup failure: the answer is kept until somebody says what it was
  stage usetup; opened failures-only; echo 1 > "$STUB/rc"; q ready; q stop "login"; rm "$STUB/rc"
  t "unclassified: stop keeps the answer of a session that exited with 1" '[ -s "$kept/case-3-with/output.md" ] && has "not classified" && clean'
  q start skills/commit-message failures-only --plan-only; t "unclassified: start says so" 'has "already answered: case 3, with the skill" && has "not classified yet"'
  opened failures-only; t "unclassified: a new start asks what it was, and starts nothing" 'has "STEP: SETUP FAILURE OR RESULT?" && has "the command exited with 1" && has "$kept/case-3-with" && [ "$(calls)" = 1 ]'
  q setup-failure "it exited with 1"; t "setup-failure: refused for an answer without the words that show the failure" '[ $rc = 1 ] && has "quote" && [ "$(calls)" = 1 ]'
  q setup-failure 'the log says "not logged in, please run login"'; t "setup-failure: refused when the run never said it" '[ $rc = 1 ] && has "quote" && [ "$(calls)" = 1 ]'
  q stop "again"; opened failures-only; t "unclassified: a second stop does not lose the question" 'has "STEP: SETUP FAILURE OR RESULT?" && [ "$(calls)" = 1 ]'
  q accept "it answered, then crashed"; t "accept: the kept answer is graded" 'has "STEP: GRADE" && [ "$(calls)" = 1 ]'
  q stop "x"; opened failures-only; t "accept: it stays classified after another stop" 'has "STEP: GRADE" && [ "$(calls)" = 1 ]'; drive
  t "accept: the report gives the limit and the source" 'has "DONE" && has "report: ok" && [ "$(calls)" = 1 ] && grep -q "Confidence:\*\* limited.*the command exited with 1 (it answered, then crashed)" evals/reports/meta/commit-message/"$(date +%F)"*-quick.md'
}
s_unclassified_rerun() {
  local two="${new%-quick.md}-2-quick.md"
  stage urerun; opened failures-only; echo 1 > "$STUB/rc"; echo "Invalid API key, please run login" | tee "$STUB/answer" > "$STUB/stderr"; q ready; q stop "login"; rm "$STUB"/{rc,answer,stderr}
  opened failures-only; q setup-failure 'not logged in: "Invalid API key, please run login"'; t "setup-failure: with the run's own words a new run starts" 'has "STEP: PREPARE" && [ "$(calls)" = 1 ]'
  drive; t "setup-failure: the report names it and limits confidence, and its files stay" 'has "DONE: PASS (quick)" && [ "$(calls)" = 2 ] && grep -q "Confidence:\*\* limited.*set aside as a setup failure" "$two" && grep -q "Invalid API key.*its files: $kept/case-3-with" "$two" && [ -s "$kept/case-3-with/output.md" ]'
  opened failures-only; t "setup-failure: the old session is not asked about again" 'has "STEP: PREPARE"'; q stop "x"
  stage umodel; opened failures-only; echo model-y > "$STUB/model"; q ready; q setup-failure "another model"; t "setup-failure: another model needs no quote" 'has "STEP: PREPARE" && [ -s "$kept/set-aside/case-3-with-1/output.md" ]'
}
s_unclassified_own_words() { # its own words must also name a failure of the setup: quoting a good answer is no reason to try for a better one
  local two="${new%-quick.md}-2-quick.md" three="${new%-quick.md}-3-quick.md" login='session expired: "Not logged in, please run login"'
  stage uown; opened failures-only; echo 1 > "$STUB/rc"; q ready
  q setup-failure 'it crashed: "feat(cli)!: rename --out"'; t "setup-failure: refused when the quoted words name no failure of the setup" '[ $rc = 1 ] && has "name the failure" && has "--run-again" && [ "$(calls)" = 1 ] && [ -s "$kept/case-3-with/output.md" ]'
  q setup-failure 'login failed, see "feat(cli)!: rename --out"'; t "setup-failure: the words must be in the quote, not around it" '[ $rc = 1 ] && [ "$(calls)" = 1 ]'
  stage ulimit; opened failures-only; echo 1 > "$STUB/rc"; echo "ERROR: Not logged in, please run login" > "$STUB/stderr"; q ready; q setup-failure "$login"; rm "$STUB"/{rc,stderr}; q stop "x"
  opened failures-only; drive; t "setup-failure, then stop: the next report still says that an answer was set aside" 'has "DONE" && [ "$(calls)" = 2 ] && grep -q "Confidence:\*\* limited.*set-aside/case-3-with-1.*set aside" "$two"'
  opened failures-only; drive; t "an answer that a report names does not limit the one after it" 'has "DONE" && [ "$(calls)" = 3 ] && grep -q "Confidence:\*\* full" "$three"'
  stage unone; opened failures-only; echo 1 > "$STUB/rc"; : > "$STUB/silent"; q ready; q setup-failure "login"; rm "$STUB"/{rc,silent}; drive
  t "setup-failure: without an answer nothing was set aside" 'has "DONE" && grep -q "Confidence:\*\* full" "$new"'
}
s_setup_words() { # which quotes name a failure of the setup, and which are only an answer or an exit code
  local SETUP_WORDS l bad=""; eval "$(grep '^SETUP_WORDS=' "$Q")"
  while IFS= read -r l; do grep -qiE "$SETUP_WORDS" <<<"\"$l\"" || bad="$bad [$l]"; done <<'EOF'
Not logged in. Please run codex login
Invalid API key · Please run /login
OAuth token has expired
code: "token_revoked"
Your access token could not be refreshed because you have since logged out
unexpected status 401 Unauthorized
You've hit your usage limit
Claude AI usage limit reached
Credit balance is too low
bash: line 1: git: command not found
cat: /r/skill/demo/SKILL.md: Permission denied
cat: /r/skill/demo/SKILL.md: No such file or directory
bwrap: setting up uid map
This command requires approval
dial tcp: connection refused
The model gpt-x does not exist
EOF
  t "setup words: each of these names a failure:$bad" '[ -z "$bad" ]'; bad=""
  while IFS= read -r l; do ! grep -qiE "$SETUP_WORDS" <<<"\"$l\"" || bad="$bad [$l]"; done <<'EOF'
feat(cli)!: rename --out
feat(auth): allow users to log in with a token
feat(api): add a rate limit per user
fix(login): handle an empty password
docs: explain authentication and permissions
feat(storage): add a quota for each team
it exited with 1
fatal: not a git repository
error: pathspec 'x' did not match any file
EOF
  t "setup words: none of these does:$bad" '[ -z "$bad" ]'
}
s_unclassified_blocked() {
  stage ublocked; opened failures-only; echo 1 > "$STUB/rc"; q ready; q blocked "it exited with 1"; t "blocked: the row can be given up" 'has "STEP: NOTES"'
  q stop "x"; rm "$STUB/rc"; opened failures-only; t "blocked, then stop: the answer is still there" 'has "STEP: SETUP FAILURE OR RESULT?" && [ "$(calls)" = 1 ]'
  q blocked "cannot tell what it was"; drive; t "blocked: the report is INCOMPLETE and says why" 'has "DONE: INCOMPLETE (quick)" && has "report: ok" && [ "$(calls)" = 1 ] && grep -q "Blocked runs:.*cannot tell what it was" evals/reports/meta/commit-message/"$(date +%F)"*-quick.md'
}
s_unclassified_outside() {
  stage uoutside; opened failures-only; echo "$PWD/stray.txt" > "$STUB/touch"; q ready; q stop "x"; rm stray.txt "$STUB/touch"
  t "outside: stop keeps the answer of a run that wrote outside its copy" '[ -s "$kept/case-3-with/output.md" ] && grep -q "stray.txt" "$kept/case-3-with/origin.txt"'
  opened failures-only; t "outside: a new start shows it to the user" 'has "STEP: ASK THE USER" && has "stray.txt" && has "--run-again" && [ "$(calls)" = 1 ]'
  q accept "fine"; t "outside: it cannot be accepted" '[ $rc = 1 ]'; q setup-failure "x"; t "outside: nor called a setup failure" '[ $rc = 1 ] && [ "$(calls)" = 1 ]'
  q stop "x"; opened failures-only --run-again "yes, run it again"; t "outside: the user can ask for a new run" 'has "STEP: PREPARE"'
}
to_notes() { local i; for i in $(seq 1 30); do case "$(grep -m1 '^STEP' <<<"$o")" in "STEP: PREPARE"*) q ready ;; "STEP: GRADE"*) grade ;; *) return ;; esac; done; }
s_notes() { # the figures come before the question about them
  stage notes1; add_criterion; opened regrade "case-1:with=$runs/2026-01-10/case-1-with" "case-1:without=$runs/2026-01-10/case-1-without"; to_notes
  t "notes: a gain with no measured cost is shown as that" 'has "STEP: NOTES" && has "Gain: +0 pp" && has "Token overhead: not available"'
  t "notes: and the question does not ask whether it is worth the cost" 'has "the token cost was not measured" && ! has "worth the cost"'
  notes; t "notes: the report has the same figures" 'has "DONE" && has "report: ok" && grep -q "^- \*\*Cost:\*\* token overhead not available" "$new"'
  stage notes2; sed -i '/^## Case 1/,/^## Case 2/ s/when the config file is empty/when the config file has no lines/' "$cases"; git commit -qam prompt; opened failures-only; to_notes
  t "notes: a measured cost is shown, and asked about" 'has "STEP: NOTES" && has "Token overhead: +0%" && has "worth the cost"'
}
s_trace() { # what the trace shows is filled in before the agent grades, and the report cannot deny it
  stage trace; opened failures-only; q next
  printf "exec\n/bin/bash -lc 'cat /r/skill/commit-message/SKILL.md' in /r\n succeeded in 0ms:\nname: commit-message\n" > "$STUB/stderr"
  q ready; G="$(sed -n 's/^.*Do: fill in //p' <<<"$o")"
  t "trace: Skill loaded is filled in from it" 'grep -qF "Skill loaded: yes: the trace shows \`/r/skill/commit-message/SKILL.md\` read" "$G"'
  grade; sed -i 's/^Skill loaded: .*/Skill loaded: no/' "$G"; q next; to_notes; notes
  t "trace: a grade that denies it does not reach a report" 'has "STEP: CORRECT THE REPORT" && has "Skill loaded of Case 3, with skill" && [ -z "$(ls evals/reports/meta/commit-message/*-quick.md 2>/dev/null)" ]'
  sed -i 's/^Skill loaded: .*/Skill loaded: yes/' "$G"; q next; t "trace: corrected in the grade, the report is written" 'has "DONE" && has "report: ok"'
}
s_usage() {
  stage usage
  t "usage: no command, unknown command, bad scope and bad options exit 64" 'for a in "" "nope" "start skills/commit-message all" "start skills/commit-message failures-only --nope" "start x"; do q $a; [ $rc = 64 ] || break; done; [ $rc = 64 ]'
  q start skills/none failures-only; t "start: no such skill, nothing left" '[ $rc = 1 ] && clean'
  rm "$rep"; git commit -qam gone; q start skills/commit-message failures-only; t "start: no Full report, nothing left" '[ $rc = 1 ] && has "no usable previous report" && clean'
}
for s in $(declare -F | sed -n 's/^declare -f \(s_.*\)/\1/p'); do ( "$s"; echo done >> "$T/scenarios" ) > "$T/$s.log" 2>&1 & done; wait
want="$(declare -F | grep -c ' s_')"; [ "$(wc -l < "$T/scenarios")" = "$want" ] || echo "FAIL: a scenario ended early" >> "$T/fail"
cat "$T/fail" 2>/dev/null
echo "quick.sh tests: $(wc -l < "$T/ok" | tr -d ' ') passed, $(cat "$T/fail" 2>/dev/null | wc -l | tr -d ' ') failed"; [ ! -s "$T/fail" ]
