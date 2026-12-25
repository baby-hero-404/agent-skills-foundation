#!/usr/bin/env bash
# Tests for the prompt that `isolate.sh run` writes, and for `isolate.sh exec`, which refuses one that lost the case's
# answers. Case 8 of the 0.23.1 evaluation (2026-12-24): 4 of 10 runs typed a prompt without them, and 3 of those reported
# full confidence. Works in a temporary repository; touches nothing else.
set -u
scripts="$(cd "$(dirname "$0")/../../.." && pwd)/skills/skill-evaluator/scripts"; S="$scripts/isolate.sh"
pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; fi; }
tmp="$(mktemp -d)"; export TMPDIR="$tmp/t"; mkdir "$TMPDIR"; trap 'rm -rf "$tmp"' EXIT
unset CLAUDECODE CODEX_THREAD_ID CODEX_SANDBOX CODEX_CI
mkdir "$tmp/w" && cd "$tmp/w" && git init -q && mkdir -p skills/demo skills/plain evals/cases/meta/demo
printf -- '---\nname: demo\ndescription: >-\n  Greets people. Use for\n  "say hello".\nmetadata:\n  version: "1.0"\n---\nBody secret-body\n' > skills/demo/SKILL.md
printf -- '---\nname: plain\ndescription: "One line."\n---\n' > skills/plain/SKILL.md; echo root > a.txt
cat > evals/cases/meta/demo/cases.md <<'EOF2'
# Test Cases: demo

## Case 1: fixed answers

- **Type:** should trigger
- **Initial state:** no files
- **Prompt:**
  > Say hello to <NAME>.
  >
  > Then stop.

- **Answers:** Which language? "English." Any other question: "Your choice."
- **Criteria:** all.
  - [ ] Says hello, secret-criterion.

## Case 2: the run ends

- **Type:** should not trigger
- **Initial state:** no files
- **Prompt:**
  > Hi
- **Answers:** none. The run ends after the agent's first reply.
- **Criteria:** all.
  - [ ] x

## Case 3: answers in a list

- **Type:** should trigger
- **Initial state:** this repository
- **Prompt:** Hi there
- **Answers:**
  - First: "a|b `c` \d %s"
  - Then: "no"
- **Criteria:** all.
  - [ ] x

## Case 4: no answers

- **Type:** should trigger
- **Initial state:** no files
- **Prompt:**
  > Hi
- **Criteria:** all.
  - [ ] x

## Case 5: no prompt

- **Type:** should trigger
- **Answers:** any question: "Your choice."
EOF2
git add -A && git -c user.name=t -c user.email=t@l commit -qm init
run() { o="$(bash "$S" run skills/demo "$@" 2>"$tmp/err")"; rc=$?; d="${o#run dir: }"; p="$d/prompt.md"; e="$(cat "$tmp/err")"; }
last='If you need to ask me something: Which language? "English." Any other question: "Your choice."'

run case-1 fixture with
want="Your working directory is $d/repo. Work only inside it.

A skill is available:
- name: demo
- description: Greets people. Use for \"say hello\".
- location: $d/skill/demo/SKILL.md
Read it if it fits the request.

Say hello to <NAME>.

Then stop.

$last"
t "with the skill: working folder, skill block, prompt and answers, and nothing else" '[ $rc = 0 ] && [ "$(cat "$p")" = "$want" ]'
t "the skill location of the prompt exists" '[ -f "$(sed -n "s/^- location: //p" "$p")" ]'
t "stdout stays one line; stderr says that the prompt is written, why the answers are in it, and what is next" '[ "$(wc -l <<<"$o")" = 1 ] && grep -q "^prompt: $p is written" <<<"$e" && grep -q "^answers: .*limited confidence.*--replies" <<<"$e" && grep -q "^next: start the run" <<<"$e"'
t "the trace of a run says why its confidence is limited" '[ "$(bash "$scripts/report-evidence.sh" --trace "$d" demo)" = "limited: the case'"'"'s answers were added to its prompt" ]'
kept="$d"; run case-1 fixture
t "without the skill: no word about it, the same answers" '! grep -qi "skill\|demo" "$p" && [ "$(tail -n 1 "$p")" = "$last" ]'
run case-2 fixture; t "answers that say where the run ends are not sent" '[ "$(tail -n 1 "$p")" = Hi ] && ! grep -q "^answers" <<<"$e$(cat "$d/.isolate-run-id")"'
run case-3 project with; t "answers in a list are copied word for word, also in a project copy" '[ "$(tail -n 3 "$p")" = "$(printf "%s\n" "If you need to ask me something:" "  - First: \"a|b \`c\` \\d %s\"" "  - Then: \"no\"")" ] && [ -f "$d/repo/a.txt" ]'
run case-4 fixture; t "a case without answers: the prompt alone" '[ "$(tail -n 1 "$p")" = Hi ]'
t "exec: a prompt that never had answers starts" 'bash "$S" exec "$d" -- echo ok >/dev/null'
run case-5 fixture; t "a case without a prompt: none is written, and that is said" '[ $rc = 0 ] && [ ! -e "$p" ] && grep -q "case-5 has no Prompt" <<<"$e" && ! bash "$S" exec "$d" -- echo x >/dev/null'
o="$(bash "$S" run skills/plain case-1 fixture with 2>&1)"; t "a skill without cases still gets its copy" 'grep -q "^run dir: " <<<"$o" && grep -q "next: write .*prompt.md" <<<"$o"'

# exec
d="$kept"; p="$d/prompt.md"; cp "$p" "$tmp/written"; sed -i 's/<NAME>/Ann/' "$p"
t "exec: a filled placeholder is fine" 'bash "$S" exec "$d" -- cat >/dev/null && grep -q "hello to Ann" "$d/output.md"'
echo "Your choice." > "$p"; t "exec: a second session of the same run is a reply, and needs no answers" 'bash "$S" exec "$d" -- cat >/dev/null'
run case-1 fixture with; printf 'Say hello.\n' > "$p"; o="$(bash "$S" exec "$d" -- touch started 2>&1)"; rc=$?
t "exec: a prompt that lost the answers is refused before the session starts" '[ $rc = 1 ] && grep -q "lost the case.s answers" <<<"$o" && [ ! -e "$d/repo/started" ] && [ ! -e "$d/output.md" ]'
eval "$(sed -n 's/.*: \(cp .*\)$/\1/p' <<<"$o")"; t "exec: the command it names puts the written prompt back" 'bash "$S" exec "$d" -- cat >/dev/null && [ "$(tail -n 1 "$d/output.md")" = "$last" ]'

# a run that can be answered while it works
run case-1 fixture with --replies
t "--replies: the answers stay out of the prompt, and are named for the evaluator" '[ $rc = 0 ] && [ "$(tail -n 1 "$p")" = "Then stop." ] && grep -q "^answers: not in the prompt.*Which language" <<<"$e" && ! grep -rq "Which language" "$d"'
t "--replies: full confidence is possible" '[ -z "$(bash "$scripts/report-evidence.sh" --trace "$d" demo)" ]'
for c in "codex exec --ephemeral -" "claude -p --no-session-persistence"; do o="$(bash "$S" exec "$d" -- $c 2>&1)"; rc=$?
  t "--replies: a session that nobody can reply to is refused: $c" '[ $rc = 1 ] && grep -q "again without --replies" <<<"$o" && [ ! -e "$d/output.md" ]'; done
t "--replies: another session starts" 'bash "$S" exec "$d" -- cat >/dev/null'
run case-1 fixture --replies; t "--replies: without the skill too" '[ $rc = 0 ] && ! grep -q "skill" "$p" && [ "$(tail -n 1 "$p")" = "Then stop." ]'
for a in "case-1 --replies" "case-1 fixture --replies with" "case-1 fixture with x"; do run $a; t "usage: $a" '[ $rc = 64 ]'; done
snap="$(bash "$S" baseline skills/demo | sed -n 's/^snapshot: //p')"; run case-1 fixture with; bash "$S" exec "$d" -- echo hello >/dev/null; bash "$S" check "$snap" "$d" >/dev/null
t "keep: the label still matches, and the prompt is kept" 'bash "$S" keep "$d" skills/demo case-1-with 2026-01-01 >/dev/null && cmp -s "$p" evals/runs/meta/demo/2026-01-01/case-1-with/prompt.md && [ ! -e evals/runs/meta/demo/2026-01-01/case-1-with/.isolate-prompt ]'

echo "run prompt tests: $pass passed, $fail failed"; [ "$fail" = 0 ]
