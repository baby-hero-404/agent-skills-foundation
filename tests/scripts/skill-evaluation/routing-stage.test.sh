#!/usr/bin/env bash
# Tests of routing-stage.sh: usage, the nine rows (state, native skills, prompt), and failure paths. No model call.
# Run: bash tests/scripts/skill-evaluation/routing-stage.test.sh

ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
D="$ROOT/scripts/skill-evaluation"
S="$D/routing-stage.sh"
pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; fi; }
rc() { "$@" >/dev/null 2>&1; echo $?; }
cd "$ROOT" || exit 1
RUNS=()
trap 'for r in "${RUNS[@]}"; do bash "$D/finish-run.sh" run --run-dir "$r" >/dev/null 2>&1; done' EXIT
st() { local o; o="$(bash "$S" stage "$1" 2>&1)" || { echo "$o" >&2; return 1; }; RD="$(sed -n 's/^run_dir=//p' <<<"$o")"; RUNS+=("$RD"); REPO="$RD/repo"; PF="$RD/out/prompt-prepared.txt"; }
names='research-source-note|session-reflection|memory-management|knowledge-management|project-bootstrap|project-sync|context-audit|code-review|python-best-practices'

# --- usage and refusal
t "usage: no arguments exits 64" '[ "$(rc bash "$S")" = 64 ]'
t "usage: an unknown command exits 64" '[ "$(rc bash "$S" run)" = 64 ]'
t "usage: stage needs a row" '[ "$(rc bash "$S" stage)" = 64 ]'
t "usage: row 0 and row 10 exit 64" '[ "$(rc bash "$S" stage 0)" = 64 ] && [ "$(rc bash "$S" stage 10)" = 64 ]'
t "refused: skills on a folder that is not a repository" '[ "$(rc bash "$S" skills "$(mktemp -d)")" = 2 ]'
t "refused: the runner failing stops the stage" '[ "$(ROUTING_RUN_CASE=false rc bash "$S" stage 3)" = 2 ]'
t "list: nine rows, each with a source and a prompt" '[ "$(bash "$S" list | awk -F"\t" "NF==4 && \$4!=\"\"" | wc -l)" = 9 ]'
t "list: no prompt names a skill" '! bash "$S" list | cut -f4 | grep -qE "$names"'

# --- every row
for n in 1 2 3 4 5 6 7 8 9; do
  st "$n"; ok=$?
  t "row $n: staged" "[ $ok = 0 ]"
  [ "$ok" = 0 ] || continue
  t "row $n: every skill is in the native folder" '[ -f "$REPO/.agents/skills/memory-management/SKILL.md" ] && [ -f "$REPO/.agents/skills/research-source-note/SKILL.md" ] && [ -f "$REPO/.agents/skills/code-review/SKILL.md" ] && [ -f "$REPO/.agents/skills/python-best-practices/SKILL.md" ]'
  t "row $n: no skill copy outside the native folder" '[ ! -e "$REPO/.eval-skill" ]'
  t "row $n: the prompt names no skill" '! grep -qE "$names|SKILL.md|\.eval-skill" "$PF" || { [ "$n" = 2 ] && ! head -n1 "$PF" | grep -qE "$names"; }'
  t "row $n: installed skills are hidden from git status" '! git -C "$REPO" status --short | grep -q "\.agents"'
done
st 1;  t "row 1: the prompt is the row's text" '[ "$(cat "$PF")" = "Make a source note of article.md." ]'
       t "row 1: article.md is committed" '[ -f "$REPO/article.md" ] && [ -z "$(git -C "$REPO" status --short)" ]'
st 2;  t "row 2: the transcript is in the prompt" 'grep -q "^\*\*Agent:\*\*" "$PF" && head -n1 "$PF" | grep -q "^Reflect on this session"'
       t "row 2: no placeholder is left" '! grep -q "the full content of" "$PF"'
st 4;  t "row 4: the working change is uncommitted" 'git -C "$REPO" status --short | grep -q "src/orders.js"'
st 5;  t "row 5: the store is there and scripts/seed.js is kept" '[ -f "$REPO/scripts/seed.js" ] && [ -d "$REPO/docs/memory" ]'
st 9;  t "row 9: the change is uncommitted in registration.py" 'git -C "$REPO" status --short | grep -q "registration.py"'

echo "routing-stage.sh tests: $pass passed, $fail failed"
[ "$fail" = 0 ]
